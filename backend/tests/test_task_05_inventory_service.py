import unittest
from datetime import date, timedelta
from decimal import Decimal
import uuid

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.inventory.service import inventory_service, InventoryError


class TestTask05InventoryService(unittest.TestCase):
    """Kiểm thử Inventory Service & Stepper Tồn kho (TASK-BE-05)."""

    def setUp(self):
        self.engine = create_engine("sqlite:///:memory:")
        Base.metadata.create_all(self.engine)
        self.Session = sessionmaker(bind=self.engine)
        self.db = self.Session()

    def tearDown(self):
        self.db.close()
        Base.metadata.drop_all(self.engine)

    def test_create_cabinet_and_add_stock_lot(self):
        cabinet = inventory_service.create_cabinet(self.db, name="Tủ Thuốc Gia Đình", cabinet_type="personal")
        self.assertIsNotNone(cabinet.id)

        lot = inventory_service.add_stock_lot(
            self.db,
            cabinet_id=cabinet.id,
            drug_name_snapshot="Panadol Extra",
            unit="viên",
            initial_quantity=20,
            source_type="self_purchased"
        )
        self.db.commit()

        # Kiểm tra tồn kho
        qty = inventory_service.get_stock_lot_current_quantity(self.db, lot.id)
        self.assertEqual(qty, Decimal(20))

        # Kiểm tra movement
        movements = self.db.query(StockMovement).filter(StockMovement.stock_lot_id == lot.id).all()
        self.assertEqual(len(movements), 1)
        self.assertEqual(movements[0].movement_type, "receive")
        self.assertEqual(movements[0].quantity_delta, Decimal(20))

    def test_stepper_adjust_stock_success(self):
        cabinet = inventory_service.create_cabinet(self.db, name="Tủ Cá Nhân")
        lot = inventory_service.add_stock_lot(
            self.db,
            cabinet_id=cabinet.id,
            drug_name_snapshot="Vitamin C 500mg",
            unit="viên",
            initial_quantity=10,
        )
        self.db.commit()

        # Người dùng bấm Stepper tăng lên 15
        res = inventory_service.adjust_stock(self.db, stock_lot_id=lot.id, new_quantity=15)
        self.db.commit()

        self.assertEqual(res["previousQuantity"], 10.0)
        self.assertEqual(res["newQuantity"], 15.0)
        self.assertEqual(res["quantityDelta"], 5.0)

        # Kiểm tra 2 movements
        movements = self.db.query(StockMovement).filter(StockMovement.stock_lot_id == lot.id).all()
        self.assertEqual(len(movements), 2)
        self.assertEqual(movements[1].movement_type, "adjust")
        self.assertEqual(movements[1].quantity_delta, Decimal(5))

    def test_stepper_anti_negative_stock_error(self):
        cabinet = inventory_service.create_cabinet(self.db, name="Tủ Cá Nhân")
        lot = inventory_service.add_stock_lot(
            self.db,
            cabinet_id=cabinet.id,
            drug_name_snapshot="Amoxicillin 500mg",
            unit="viên",
            initial_quantity=5,
        )
        self.db.commit()

        # Cố tình đặt số lượng âm -> phải ném lỗi 422
        with self.assertRaises(InventoryError) as ctx:
            inventory_service.adjust_stock(self.db, stock_lot_id=lot.id, new_quantity=-1)
        self.assertEqual(ctx.exception.status_code, 422)

    def test_get_cabinet_items_with_flags(self):
        cabinet = inventory_service.create_cabinet(self.db, name="Tủ Cảnh Báo")
        
        # 1. Thuốc sắp hết (Low stock: 2 viên < threshold 5)
        lot1 = inventory_service.add_stock_lot(
            self.db,
            cabinet_id=cabinet.id,
            drug_name_snapshot="Thuốc Hết",
            unit="viên",
            initial_quantity=2,
            low_stock_threshold=5,
            expires_on=date.today() + timedelta(days=90)
        )
        # 2. Thuốc đã hết hạn (Expired)
        lot2 = inventory_service.add_stock_lot(
            self.db,
            cabinet_id=cabinet.id,
            drug_name_snapshot="Thuốc Hết Hạn",
            unit="viên",
            initial_quantity=20,
            expires_on=date.today() - timedelta(days=5)
        )
        self.db.commit()

        items = inventory_service.get_cabinet_items(self.db, cabinet.id, hydrate_drugs=False)
        self.assertEqual(len(items), 2)
        
        item1 = next(i for i in items if i["itemId"] == lot1.id)
        self.assertTrue(item1["isLowStock"])
        self.assertFalse(item1["isExpired"])

        item2 = next(i for i in items if i["itemId"] == lot2.id)
        self.assertTrue(item2["isExpired"])
