from __future__ import annotations

import logging
from datetime import datetime, timezone, timedelta
from decimal import Decimal
from typing import Any, Dict, Optional
from uuid import UUID

from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings
from app.modules.inventory.models import StockLot, StockMovement
from app.modules.inventory.service import inventory_service
from app.modules.medication.models import DoseOccurrence, ScheduleRule, IntakeEvent

logger = logging.getLogger(__name__)


class IntakeError(Exception):
    def __init__(self, message: str, status_code: int = 400):
        super().__init__(message)
        self.message = message
        self.status_code = status_code


class MedicationIntakeService:
    """Service xử lý Ghi nhận Uống thuốc thông qua Store Procedure medication.record_intake."""

    def auto_resolve_stock_lot_id(
        self, db: Session, occurrence: DoseOccurrence, schedule: ScheduleRule
    ) -> Optional[str]:
        """Tự động phân giải stock_lot_id tối ưu nếu Client không truyền."""
        # 1. Ưu tiên lô thuốc kê đơn nếu lịch gắn với đơn kê
        if schedule.prescription_item_id:
            lot = (
                db.query(StockLot)
                .filter(
                    StockLot.prescription_item_id == schedule.prescription_item_id,
                    StockLot.profile_id == occurrence.profile_id,
                    StockLot.source_type == "prescription",
                    StockLot.deleted_at.is_(None),
                )
                .first()
            )
            if lot:
                qty = inventory_service.get_stock_lot_current_quantity(db, lot.id)
                if qty > 0:
                    return lot.id

        # 2. Ưu tiên lô tự mua có cùng drug_id, hạn dùng gần nhất
        if schedule.drug_id:
            lots = (
                db.query(StockLot)
                .filter(
                    StockLot.drug_id == schedule.drug_id,
                    StockLot.profile_id == occurrence.profile_id,
                    StockLot.source_type == "self_purchased",
                    StockLot.deleted_at.is_(None),
                )
                .order_by(StockLot.expires_on.asc().nullslast())
                .all()
            )
            for lot in lots:
                qty = inventory_service.get_stock_lot_current_quantity(db, lot.id)
                if qty > 0:
                    return lot.id

        # 3. Fallback theo tên thuốc snapshot
        lot_by_name = (
            db.query(StockLot)
            .filter(
                StockLot.drug_name_snapshot == schedule.drug_name_snapshot,
                StockLot.profile_id == occurrence.profile_id,
                StockLot.deleted_at.is_(None),
            )
            .first()
        )
        if lot_by_name:
            return lot_by_name.id

        return None

    def confirm_intake(
        self,
        db: Session,
        occurrence_id: str,
        action: str,  # 'taken' | 'skipped'
        actual_at: Optional[datetime],
        reason: Optional[str],
        actor_user_id: str,
        device_id: str,
        mutation_id: str,
        stock_lot_id: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Xác nhận cữ thuốc nguyên tử và bảo toàn cơ chế Append-only."""
        is_sqlite = db.get_bind().dialect.name == 'sqlite'
        query = db.query(DoseOccurrence).filter(DoseOccurrence.id == occurrence_id, DoseOccurrence.deleted_at.is_(None))
        if not is_sqlite:
            query = query.with_for_update()
        occurrence = query.first()
        if not occurrence:
            raise IntakeError("Cữ thuốc không tồn tại.", status_code=404)

        schedule = (
            db.query(ScheduleRule)
            .filter(ScheduleRule.id == occurrence.schedule_id, ScheduleRule.deleted_at.is_(None))
            .first()
        )
        if not schedule:
            raise IntakeError("Lịch uống thuốc không tồn tại.", status_code=404)

        # Tự động phân giải stock_lot nếu chưa truyền
        resolved_stock_lot_id = stock_lot_id or self.auto_resolve_stock_lot_id(
            db, occurrence, schedule
        )

        event_id = None
        event_type = action

        if not is_sqlite:
            closed = schedule.status != 'active' or occurrence.status == 'cancelled'
            recorded = occurrence.status in {'taken', 'taken_late', 'skipped'}
            if closed or recorded:
                replay = db.query(IntakeEvent.id).filter_by(occurrence_id=occurrence.id, device_id=device_id,
                                                            mutation_id=mutation_id).first()
                if not replay:
                    if closed:
                        raise IntakeError('Lịch uống đã đóng.', status_code=422)
                    raise IntakeError('Cữ thuốc đã được ghi nhận.', status_code=409)
            if action == 'taken' and resolved_stock_lot_id:
                lot = db.query(StockLot.id).filter_by(id=resolved_stock_lot_id, profile_id=occurrence.profile_id,
                                                     deleted_at=None).with_for_update().first()
                if not lot:
                    raise IntakeError('Lô thuốc không khả dụng.', status_code=422)
            # Gọi trực tiếp Stored Procedure trên PostgreSQL
            try:
                proc_stmt = text("""
                    SELECT medication.record_intake(
                        :p_occurrence_id,
                        :p_action,
                        :p_actual_at,
                        :p_reason,
                        :p_actor_user_id,
                        :p_device_id,
                        :p_mutation_id,
                        :p_stock_lot_id
                    );
                """)
                result = db.execute(
                    proc_stmt,
                    {
                        "p_occurrence_id": str(occurrence_id),
                        "p_action": action,
                        "p_actual_at": actual_at or datetime.now(timezone.utc),
                        "p_reason": reason,
                        "p_actor_user_id": str(actor_user_id),
                        "p_device_id": str(device_id),
                        "p_mutation_id": str(mutation_id),
                        "p_stock_lot_id": str(resolved_stock_lot_id) if resolved_stock_lot_id else None,
                    },
                ).scalar()
                event_id = str(result)
            except Exception as exc:
                err_str = str(exc)
                if "42501" in err_str or "Profile access denied" in err_str or "Device is not active" in err_str:
                    raise IntakeError("Không có quyền truy cập hoặc thiết bị không hợp lệ", status_code=403)
                if "A skip reason is required" in err_str:
                    raise IntakeError("Lý do bỏ qua cữ thuốc là bắt buộc", status_code=422)
                if "more than 30 minutes early" in err_str:
                    raise IntakeError("Không thể xác nhận uống thuốc sớm hơn 30 phút", status_code=422)
                if "after 48 hours" in err_str:
                    raise IntakeError("Không thể thay đổi lịch sử cữ thuốc sau 48 giờ", status_code=422)
                raise IntakeError(f"Lỗi cơ sở dữ liệu: {err_str}", status_code=400)
        else:
            # Fallback thực thi nguyên tử trên SQLite/Mock
            # Idempotency check
            existing_event = (
                db.query(IntakeEvent)
                .filter(
                    IntakeEvent.device_id == device_id,
                    IntakeEvent.mutation_id == mutation_id,
                )
                .first()
            )
            if existing_event:
                event_id = existing_event.id
            else:
                now_dt = actual_at or datetime.now(timezone.utc)
                from app.modules.notification.policy import utc
                if schedule.status != 'active' or occurrence.status == 'cancelled':
                    raise IntakeError('Lịch uống đã đóng.', status_code=422)
                if occurrence.status in {'taken', 'taken_late', 'skipped'}:
                    raise IntakeError('Cữ thuốc đã được ghi nhận.', status_code=409)
                if action == 'taken' and utc(now_dt) < utc(occurrence.scheduled_for) - timedelta(minutes=30):
                    raise IntakeError('Không thể xác nhận uống thuốc sớm hơn 30 phút.', status_code=422)
                if action == 'taken' and utc(now_dt) > utc(occurrence.scheduled_for) + timedelta(hours=48):
                    raise IntakeError('Không thể thay đổi lịch sử sau 48 giờ.', status_code=422)
                # Validation rules
                if action == "skipped":
                    if not reason or not reason.strip():
                        raise IntakeError("Lý do bỏ qua cữ thuốc là bắt buộc", status_code=422)
                    event_type = "skipped"
                elif action == "taken":
                    event_type = 'taken_late' if utc(now_dt) > utc(occurrence.scheduled_for) + timedelta(minutes=30) else 'taken'
                else:
                    raise IntakeError(f"Hành động không hỗ trợ: {action}", status_code=422)

                if event_type in {'taken', 'taken_late'} and resolved_stock_lot_id:
                    avail = inventory_service.get_stock_lot_current_quantity(db, resolved_stock_lot_id)
                    if avail < Decimal(str(schedule.dose_amount)):
                        raise IntakeError('Không đủ thuốc trong tủ.', status_code=422)
                event = IntakeEvent(
                    profile_id=occurrence.profile_id,
                    occurrence_id=occurrence.id,
                    event_type=event_type,
                    actual_at=now_dt,
                    reason=reason,
                    recorded_by_user_id=actor_user_id,
                    device_id=device_id,
                    mutation_id=mutation_id,
                )
                db.add(event)
                occurrence.status = event_type
                db.flush()
                event_id = event.id

                # Trừ kho
                if event_type in ("taken", "taken_late") and resolved_stock_lot_id:
                    avail = inventory_service.get_stock_lot_current_quantity(
                        db, resolved_stock_lot_id
                    )
                    consume_qty = min(Decimal(str(schedule.dose_amount)), avail)
                    if consume_qty > 0:
                        m = StockMovement(
                            profile_id=occurrence.profile_id,
                            stock_lot_id=resolved_stock_lot_id,
                            movement_type="consume",
                            quantity_delta=-consume_qty,
                            intake_event_id=event_id,
                            recorded_by_user_id=actor_user_id,
                            device_id=device_id,
                            mutation_id=mutation_id,
                            reason="Xác nhận uống thuốc",
                        )
                        db.add(m)
                        db.flush()

        db.commit()

        # Tính toán remaining stock sau khi trừ
        remaining_stock = 0.0
        deducted = 0.0
        if resolved_stock_lot_id:
            remaining_stock = float(
                inventory_service.get_stock_lot_current_quantity(db, resolved_stock_lot_id)
            )
            deducted = float(schedule.dose_amount) if action == "taken" else 0.0

        from app.modules.medication.adherence import adherence_summary
        return {
            "logId": event_id,
            "status": action,
            "cabinetStockDeducted": deducted,
            "remainingStock": remaining_stock,
            "currentStreak": adherence_summary(db, occurrence.profile_id)["currentStreak"],
        }


intake_service = MedicationIntakeService()

class IntakeResultObj:
    def __init__(self, d: dict):
        self.id = d.get("logId")
        self.occurrence_id = d.get("occurrenceId")
        self.actual_intake_time = datetime.now(timezone.utc)
        self.dose_quantity = d.get("cabinetStockDeducted", 1.0)
        self.stock_lot_id = d.get("stockLotId")
        self.status = d.get("status", "taken")
        self.remaining_stock = d.get("remainingStock", 0)
        self.current_streak = d.get("currentStreak", 0)

def record_intake_facade(
    db: Session,
    profile_id: str,
    occurrence_id: str,
    actor_user_id: str,
    device_id: str,
    mutation_id: str,
    actual_intake_time: Optional[datetime] = None,
    stock_lot_id: Optional[str] = None,
    notes: Optional[str] = None,
) -> IntakeResultObj:
    res = intake_service.confirm_intake(
        db=db,
        occurrence_id=occurrence_id,
        action="taken",
        actual_at=actual_intake_time,
        reason=notes,
        actor_user_id=actor_user_id,
        device_id=device_id,
        mutation_id=mutation_id,
        stock_lot_id=stock_lot_id,
    )
    res["occurrenceId"] = occurrence_id
    res["stockLotId"] = stock_lot_id
    return IntakeResultObj(res)

OccurrenceNotFoundError = IntakeError
IntakePermissionDeniedError = IntakeError
IntakeWindowClosedError = IntakeError
DoseAlreadyProcessedError = IntakeError

