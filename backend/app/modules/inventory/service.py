from __future__ import annotations

import uuid
from datetime import date, datetime
from decimal import Decimal
from typing import Any, Dict, List, Optional
from uuid import UUID

from sqlalchemy import select, func, and_
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.drug_client import drug_client, DrugInfoDTO
from app.modules.inventory.models import Cabinet, StockLot, StockMovement, CurrentStock


class InventoryError(Exception):
    def __init__(self, message: str, status_code: int = 400):
        super().__init__(message)
        self.message = message
        self.status_code = status_code


class InventoryService:
    """Service xử lý Quản lý Tủ thuốc & Biến động Kho chuẩn Append-Only."""

    def create_cabinet(
        self,
        db: Session,
        name: str,
        cabinet_type: str = "personal",
        profile_id: Optional[str] = None,
        family_id: Optional[str] = None,
    ) -> Cabinet:
        cabinet = Cabinet(
            name=name,
            cabinet_type=cabinet_type,
            profile_id=profile_id,
            family_id=family_id,
        )
        db.add(cabinet)
        db.flush()
        return cabinet

    def get_cabinet_by_id(self, db: Session, cabinet_id: str) -> Optional[Cabinet]:
        return db.query(Cabinet).filter(Cabinet.id == cabinet_id, Cabinet.deleted_at.is_(None)).first()

    def add_stock_lot(
        self,
        db: Session,
        cabinet_id: str,
        drug_name_snapshot: str,
        unit: str,
        initial_quantity: float | Decimal = 0,
        profile_id: Optional[str] = None,
        drug_id: Optional[str] = None,
        prescription_item_id: Optional[str] = None,
        source_type: str = "self_purchased",
        strength_snapshot: Optional[str] = None,
        lot_number: Optional[str] = None,
        expires_on: Optional[date] = None,
        low_stock_threshold: float | Decimal = 5,
        user_id: Optional[str] = None,
        device_id: Optional[str] = None,
        mutation_id: Optional[str] = None,
    ) -> StockLot:
        # Validate source link invariant
        if source_type == "prescription" and not prescription_item_id:
            raise InventoryError("Thuốc kê đơn bắt buộc phải có prescription_item_id", status_code=422)
        if source_type == "self_purchased" and prescription_item_id:
            raise InventoryError("Thuốc tự mua không được liên kết prescription_item_id", status_code=422)

        lot = StockLot(
            cabinet_id=cabinet_id,
            profile_id=profile_id,
            drug_id=drug_id,
            prescription_item_id=prescription_item_id,
            is_custom_drug=(drug_id is None),
            drug_name_snapshot=drug_name_snapshot,
            strength_snapshot=strength_snapshot,
            unit=unit,
            lot_number=lot_number,
            expires_on=expires_on,
            low_stock_threshold=Decimal(str(low_stock_threshold)),
            source_type=source_type,
        )
        db.add(lot)
        db.flush()

        # Tạo initial stock movement nếu có số lượng ban đầu > 0
        qty = Decimal(str(initial_quantity))
        if qty > 0:
            movement = StockMovement(
                profile_id=profile_id,
                stock_lot_id=lot.id,
                movement_type="receive",
                quantity_delta=qty,
                recorded_by_user_id=user_id,
                device_id=device_id,
                mutation_id=mutation_id or str(uuid.uuid4()),
                reason="Nhập kho ban đầu",
            )
            db.add(movement)
            db.flush()

        return lot

    def get_stock_lot_current_quantity(self, db: Session, stock_lot_id: str) -> Decimal:
        """Tính tồn kho hiện tại của lô dựa trên view CurrentStock hoặc SUM movements."""
        is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
        if not is_sqlite:
            # Trên PostgreSQL có thể đọc trực tiếp từ view
            cs = db.query(CurrentStock).filter(CurrentStock.stock_lot_id == stock_lot_id).first()
            if cs:
                return Decimal(str(cs.quantity))

        # Fallback tính tổng movements
        result = db.query(func.coalesce(func.sum(StockMovement.quantity_delta), 0)).filter(
            StockMovement.stock_lot_id == stock_lot_id
        ).scalar()
        return max(Decimal(str(result)), Decimal(0))

    def adjust_stock(
        self,
        db: Session,
        stock_lot_id: str,
        new_quantity: float | Decimal,
        user_id: Optional[str] = None,
        device_id: Optional[str] = None,
        mutation_id: Optional[str] = None,
        reason: Optional[str] = "manual_adjustment",
    ) -> Dict[str, Any]:
        """Điều chỉnh tồn kho qua Stepper [-] [+] hoặc nhập nhanh (BR-MED-002 / UC14).
        
        Sử dụng khóa bi quan (with_for_update), kiểm tra chặn âm kho (AC3)
        và INSERT INTO inventory.stock_movements (Append-only).
        """
        target_qty = Decimal(str(new_quantity))
        if target_qty < 0:
            raise InventoryError("Số lượng tồn kho không thể âm.", status_code=422)

        # Khóa bi quan
        is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
        query = db.query(StockLot).filter(StockLot.id == stock_lot_id, StockLot.deleted_at.is_(None))
        if not is_sqlite:
            query = query.with_for_update()
        lot = query.first()

        if not lot:
            raise InventoryError("Lô thuốc không tồn tại.", status_code=404)

        current_qty = self.get_stock_lot_current_quantity(db, stock_lot_id)
        delta = target_qty - current_qty

        if delta != 0:
            movement_type = "adjust"
            movement = StockMovement(
                profile_id=lot.profile_id,
                stock_lot_id=lot.id,
                movement_type=movement_type,
                quantity_delta=delta,
                recorded_by_user_id=user_id,
                device_id=device_id,
                mutation_id=mutation_id or str(uuid.uuid4()),
                reason=reason,
            )
            db.add(movement)
            db.flush()

        updated_qty = self.get_stock_lot_current_quantity(db, stock_lot_id)
        return {
            "stockLotId": lot.id,
            "cabinetId": lot.cabinet_id,
            "drugName": lot.drug_name_snapshot,
            "previousQuantity": float(current_qty),
            "newQuantity": float(updated_qty),
            "quantityDelta": float(delta),
            "unit": lot.unit,
        }

    def get_cabinet_items(
        self,
        db: Session,
        cabinet_id: str,
        hydrate_drugs: bool = True,
    ) -> List[Dict[str, Any]]:
        """Lấy danh sách các loại thuốc trong tủ kèm thông tin tĩnh và trạng thái cảnh báo."""
        lots = db.query(StockLot).filter(
            StockLot.cabinet_id == cabinet_id,
            StockLot.deleted_at.is_(None)
        ).all()

        if not lots:
            return []

        # Hydrate tĩnh từ Drug DB
        hydrated_drugs: Dict[str, DrugInfoDTO] = {}
        if hydrate_drugs:
            drug_ids = [lot.drug_id for lot in lots if lot.drug_id]
            snapshots = {
                lot.drug_id: {
                    "drug_name_snapshot": lot.drug_name_snapshot,
                    "strength_snapshot": lot.strength_snapshot,
                    "unit": lot.unit,
                }
                for lot in lots if lot.drug_id
            }
            hydrated_drugs = drug_client.batch_hydrate(drug_ids, fallback_snapshots=snapshots)

        today = date.today()
        items: List[Dict[str, Any]] = []

        for lot in lots:
            qty = self.get_stock_lot_current_quantity(db, lot.id)
            info = hydrated_drugs.get(lot.drug_id) if lot.drug_id else None

            # Tính cảnh báo BR-MED-003
            threshold = float(lot.low_stock_threshold)
            is_low_stock = float(qty) <= threshold or float(qty) < settings.LOW_STOCK_MIN_QUANTITY
            is_expired = False
            days_to_expiry = None
            if lot.expires_on:
                days_to_expiry = (lot.expires_on - today).days
                is_expired = days_to_expiry < 0

            items.append({
                "itemId": lot.id,
                "cabinetId": lot.cabinet_id,
                "drugId": lot.drug_id,
                "drugName": info.brand_name if info else lot.drug_name_snapshot,
                "genericName": info.generic_name if info else None,
                "strength": info.strength if info else lot.strength_snapshot,
                "dosageForm": info.dosage_form if info else None,
                "activeElements": info.active_elements if info else None,
                "quantity": float(qty),
                "unit": lot.unit,
                "sourceType": lot.source_type,
                "prescriptionItemId": lot.prescription_item_id,
                "lowStockThreshold": threshold,
                "expiryDate": lot.expires_on.isoformat() if lot.expires_on else None,
                "isLowStock": is_low_stock,
                "isExpired": is_expired,
                "daysToExpiry": days_to_expiry,
            })

        return items


inventory_service = InventoryService()

# Export helper aliases for modular routers
adjust_stock_stepper = lambda db, stock_lot_id, target_quantity, actor_user_id=None, device_id=None, mutation_id=None, reason="manual_adjustment": inventory_service.adjust_stock(
    db=db,
    stock_lot_id=stock_lot_id,
    new_quantity=target_quantity,
    user_id=actor_user_id,
    device_id=device_id,
    mutation_id=mutation_id,
    reason=reason,
)
get_lot_current_stock = inventory_service.get_stock_lot_current_quantity
InsufficientStockError = InventoryError
StockLotNotFoundError = InventoryError

