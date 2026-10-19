import unittest
from datetime import datetime, date, timezone, timedelta
from decimal import Decimal
from unittest.mock import MagicMock
import uuid

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.medication.models import ScheduleRule, ScheduleTime, DoseOccurrence, IntakeEvent
from app.modules.medication.intake_service import intake_service, IntakeError


class TestTask06IntakeService(unittest.TestCase):
    """Kiểm thử Medication Intake Service (TASK-BE-06)."""

    def setUp(self):
        self.engine = create_engine("sqlite:///:memory:")
        Base.metadata.create_all(self.engine)
        self.Session = sessionmaker(bind=self.engine)
        self.db = self.Session()

        # Tạo dữ liệu test
        self.user_id = str(uuid.uuid4())
        self.device_id = str(uuid.uuid4())
        self.profile_id = str(uuid.uuid4())

        self.cabinet = Cabinet(id=str(uuid.uuid4()), name="Tủ Thuốc Test", profile_id=self.profile_id)
        self.db.add(self.cabinet)

        # Lô thuốc tự mua: 10 viên
        self.otc_lot = StockLot(
            id=str(uuid.uuid4()),
            cabinet_id=self.cabinet.id,
            profile_id=self.profile_id,
            drug_name_snapshot="Panadol Extra",
            unit="viên",
            source_type="self_purchased",
            expires_on=date.today() + timedelta(days=60),
        )
        self.db.add(self.otc_lot)
        self.db.add(
            StockMovement(
                profile_id=self.profile_id,
                stock_lot_id=self.otc_lot.id,
                movement_type="receive",
                quantity_delta=Decimal(10),
            )
        )

        # Lịch uống: 1 viên/ngày
        self.schedule = ScheduleRule(
            id=str(uuid.uuid4()),
            profile_id=self.profile_id,
            drug_name_snapshot="Panadol Extra",
            dose_amount=Decimal(1),
            dose_unit="viên",
            recurrence_type="daily",
            start_date=date.today(),
            status="active",
        )
        self.db.add(self.schedule)

        # Cữ thuốc
        self.occurrence = DoseOccurrence(
            id=str(uuid.uuid4()),
            profile_id=self.profile_id,
            schedule_id=self.schedule.id,
            scheduled_for=datetime.now(timezone.utc),
            status="scheduled",
        )
        self.db.add(self.occurrence)
        self.db.commit()

    def tearDown(self):
        self.db.close()
        Base.metadata.drop_all(self.engine)

    def test_auto_resolve_stock_lot_id_finds_otc_lot(self):
        resolved_id = intake_service.auto_resolve_stock_lot_id(self.db, self.occurrence, self.schedule)
        self.assertEqual(resolved_id, self.otc_lot.id)

    def test_confirm_intake_taken_success_and_deducts_stock(self):
        mutation_id = str(uuid.uuid4())
        res = intake_service.confirm_intake(
            db=self.db,
            occurrence_id=self.occurrence.id,
            action="taken",
            actual_at=datetime.now(timezone.utc),
            reason=None,
            actor_user_id=self.user_id,
            device_id=self.device_id,
            mutation_id=mutation_id,
        )
        self.db.commit()

        self.assertEqual(res["status"], "taken")
        self.assertEqual(res["cabinetStockDeducted"], 1.0)
        self.assertEqual(res["remainingStock"], 9.0)

        # Kiểm tra occurrence status
        self.db.refresh(self.occurrence)
        self.assertEqual(self.occurrence.status, "taken")

        # Kiểm tra event
        events = self.db.query(IntakeEvent).filter(IntakeEvent.occurrence_id == self.occurrence.id).all()
        self.assertEqual(len(events), 1)
        self.assertEqual(events[0].event_type, "taken")

        # Kiểm tra idempotency: gọi lại cùng mutation_id không trừ kho lần 2
        res2 = intake_service.confirm_intake(
            db=self.db,
            occurrence_id=self.occurrence.id,
            action="taken",
            actual_at=datetime.now(timezone.utc),
            reason=None,
            actor_user_id=self.user_id,
            device_id=self.device_id,
            mutation_id=mutation_id,
        )
        self.assertEqual(res2["logId"], res["logId"])
        # Kho vẫn còn 9
        movements = self.db.query(StockMovement).filter(StockMovement.stock_lot_id == self.otc_lot.id).all()
        self.assertEqual(len(movements), 2)  # 1 receive + 1 consume

    def test_confirm_intake_skipped_requires_reason(self):
        mutation_id = str(uuid.uuid4())
        # Thiếu reason -> ném lỗi 422
        with self.assertRaises(IntakeError) as ctx:
            intake_service.confirm_intake(
                db=self.db,
                occurrence_id=self.occurrence.id,
                action="skipped",
                actual_at=datetime.now(timezone.utc),
                reason="",
                actor_user_id=self.user_id,
                device_id=self.device_id,
                mutation_id=mutation_id,
            )
        self.assertEqual(ctx.exception.status_code, 422)

        # Có reason -> thành công, không trừ kho
        res = intake_service.confirm_intake(
            db=self.db,
            occurrence_id=self.occurrence.id,
            action="skipped",
            actual_at=datetime.now(timezone.utc),
            reason="Đau dạ dày cần hoãn liều",
            actor_user_id=self.user_id,
            device_id=self.device_id,
            mutation_id=mutation_id,
        )
        self.assertEqual(res["status"], "skipped")
        self.assertEqual(res["cabinetStockDeducted"], 0.0)
