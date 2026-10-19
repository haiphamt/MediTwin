from __future__ import annotations

from typing import Any, Dict, List, Optional
from uuid import UUID
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.schemas import CoreApiSchema, api_success, api_error
from app.modules.inventory.models import Cabinet, StockLot
from app.modules.inventory.service import (
    adjust_stock_stepper,
    get_lot_current_stock,
    InsufficientStockError,
    StockLotNotFoundError,
)

router = APIRouter(tags=["Inventory"])


class CabinetCreateRequest(CoreApiSchema):
    name: Optional[str] = None
    cabinet_name: Optional[str] = None
    cabinet_type: str = "personal"
    profile_id: Optional[str] = None
    owner_user_id: Optional[str] = None
    family_id: Optional[str] = None
    owner_family_id: Optional[str] = None


class StockLotCreateRequest(CoreApiSchema):
    drug_name_snapshot: Optional[str] = None
    drug_name: Optional[str] = None
    initial_quantity: float = 0.0
    quantity: Optional[float] = None
    unit: str = "viên"
    drug_id: Optional[str] = None
    strength_snapshot: Optional[str] = None
    dosage_form_snapshot: Optional[str] = None
    expiry_date: Optional[str] = None
    low_stock_threshold: Optional[float] = 5.0
    storage_location: Optional[str] = None


class StepperAdjustRequest(CoreApiSchema):
    target_quantity: float
    actor_user_id: str
    device_id: str
    mutation_id: str
    reason: str = "manual_adjustment"


class LegacyStockAdjustRequest(CoreApiSchema):
    quantity: float
    reason: str = "manual_adjustment"
    actor_user_id: Optional[str] = "default-user"
    device_id: Optional[str] = "default-device"
    mutation_id: Optional[str] = None


@router.get("/cabinets")
def list_cabinets(
    profile_id: Optional[str] = Query(None, alias="profileID"),
    db: Session = Depends(get_db),
):
    query = db.query(Cabinet).filter(Cabinet.deleted_at.is_(None))
    if profile_id:
        query = query.filter(Cabinet.profile_id == profile_id)
    cabinets = query.all()
    data = [
        {
            "cabinetID": cab.id,
            "cabinet_id": cab.id,
            "name": cab.name,
            "cabinet_name": cab.name,
            "cabinetType": cab.cabinet_type,
            "cabinet_type": cab.cabinet_type,
            "profileID": cab.profile_id,
            "owner_user_id": cab.profile_id,
            "familyID": cab.family_id,
            "rowVersion": cab.row_version,
            "createdAt": cab.created_at.isoformat() if cab.created_at else None,
        }
        for cab in cabinets
    ]
    return api_success(data)


@router.post("/cabinets", status_code=status.HTTP_201_CREATED)
def create_cabinet(payload: CabinetCreateRequest, db: Session = Depends(get_db)):
    cab_name = payload.name or payload.cabinet_name or "Tủ thuốc"
    prof_id = payload.profile_id or payload.owner_user_id
    fam_id = payload.family_id or payload.owner_family_id

    cab = Cabinet(
        name=cab_name,
        cabinet_type=payload.cabinet_type.lower() if payload.cabinet_type else "personal",
        profile_id=prof_id,
        family_id=fam_id,
    )
    db.add(cab)
    db.commit()
    db.refresh(cab)
    res_data = {
        "cabinetID": cab.id,
        "cabinet_id": cab.id,
        "name": cab.name,
        "cabinet_name": cab.name,
        "cabinetType": cab.cabinet_type,
        "cabinet_type": cab.cabinet_type,
        "profileID": cab.profile_id,
        "owner_user_id": cab.profile_id,
        "familyID": cab.family_id,
        "rowVersion": cab.row_version,
    }
    # Return dictionary directly so legacy tests indexing res.json()["cabinet_id"] pass,
    # while standard envelope wrappers also contain these fields
    env = api_success(res_data)
    env.update(res_data)  # polyfill top-level fields for legacy tests
    return env


@router.get("/cabinets/{cabinet_id}/stock-lots")
@router.get("/cabinets/{cabinet_id}/items")
def list_stock_lots(cabinet_id: str, db: Session = Depends(get_db)):
    lots = (
        db.query(StockLot)
        .filter(StockLot.cabinet_id == cabinet_id, StockLot.deleted_at.is_(None))
        .all()
    )
    data = []
    for lot in lots:
        stock = get_lot_current_stock(db, lot.id)
        data.append({
            "lotID": lot.id,
            "itemID": lot.id,
            "cabinetID": lot.cabinet_id,
            "drugID": lot.drug_id,
            "drugNameSnapshot": lot.drug_name_snapshot,
            "brandName": lot.drug_name_snapshot,
            "currentStock": stock,
            "quantity": stock,
            "unit": lot.unit,
            "lowStockThreshold": float(lot.low_stock_threshold or 0),
            "expiryDate": str(lot.expires_on) if lot.expires_on else None,
            "isLowStock": stock <= float(lot.low_stock_threshold or 0),
        })
    return api_success(data)


@router.post("/cabinets/{cabinet_id}/stock-lots", status_code=status.HTTP_201_CREATED)
def add_stock_lot(cabinet_id: str, payload: StockLotCreateRequest, db: Session = Depends(get_db)):
    from datetime import date
    exp_date = date.fromisoformat(payload.expiry_date) if payload.expiry_date else None

    lot = StockLot(
        cabinet_id=cabinet_id,
        drug_id=payload.drug_id,
        drug_name_snapshot=payload.drug_name_snapshot,
        strength_snapshot=payload.strength_snapshot,
        unit=payload.unit,
        expires_on=exp_date,
        low_stock_threshold=payload.low_stock_threshold or 5.0,
    )
    db.add(lot)
    db.commit()
    db.refresh(lot)

    # Nếu có initial_quantity > 0, tạo initial movement
    if payload.initial_quantity > 0:
        from app.modules.inventory.models import StockMovement
        mov = StockMovement(
            stock_lot_id=lot.id,
            movement_type="adjust",
            quantity_delta=payload.initial_quantity,
            recorded_by_user_id="system",
            device_id="system",
            mutation_id=f"init-{lot.id}",
        )
        db.add(mov)
        db.commit()

    return api_success({
        "lotID": lot.id,
        "itemID": lot.id,
        "cabinetID": lot.cabinet_id,
        "drugName": lot.drug_name_snapshot,
        "quantity": payload.initial_quantity,
        "unit": lot.unit,
    })


@router.patch("/stock-lots/{lot_id}/stepper")
def adjust_stock(lot_id: str, payload: StepperAdjustRequest, db: Session = Depends(get_db)):
    try:
        res = adjust_stock_stepper(
            db=db,
            stock_lot_id=lot_id,
            target_quantity=payload.target_quantity,
            actor_user_id=payload.actor_user_id,
            device_id=payload.device_id,
            mutation_id=payload.mutation_id,
            reason=payload.reason,
        )
        new_stock = get_lot_current_stock(db, lot_id)
        return api_success({
            "lotID": lot_id,
            "newQuantity": new_stock,
            "quantityDelta": float(res["quantityDelta"]),
            "movementType": "adjust",
        })
    except StockLotNotFoundError:
        raise HTTPException(status_code=404, detail="Stock lot not found")
    except InsufficientStockError as e:
        raise HTTPException(status_code=422, detail=str(e))


@router.patch("/cabinets/{cabinet_id}/items/{item_id}/stock")
def legacy_adjust_stock(
    cabinet_id: str,
    item_id: str,
    payload: LegacyStockAdjustRequest,
    db: Session = Depends(get_db),
):
    import uuid
    mut_id = payload.mutation_id or str(uuid.uuid4())
    try:
        mov = adjust_stock_stepper(
            db=db,
            stock_lot_id=item_id,
            target_quantity=payload.quantity,
            actor_user_id=payload.actor_user_id or "default-user",
            device_id=payload.device_id or "default-device",
            mutation_id=mut_id,
            reason=payload.reason,
        )
        new_stock = get_lot_current_stock(db, item_id)
        return api_success({
            "itemID": item_id,
            "quantity": new_stock,
            "remainingStock": new_stock,
        })
    except StockLotNotFoundError:
        raise HTTPException(status_code=404, detail="Cabinet item not found")
    except InsufficientStockError as e:
        raise HTTPException(status_code=422, detail=str(e))
