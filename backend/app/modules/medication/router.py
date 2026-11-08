from __future__ import annotations

import uuid
from datetime import datetime, date
from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.schemas import CoreApiSchema, api_success, api_error
from app.modules.medication.models import DoseOccurrence
from app.modules.medication.intake_service import (
    record_intake_facade,
    OccurrenceNotFoundError,
    IntakePermissionDeniedError,
    IntakeWindowClosedError,
    DoseAlreadyProcessedError,
)
from app.modules.medication.schedule_service import (
    create_schedule_service,
    get_today_schedule_service,
)

router = APIRouter(tags=["Medication & Schedules"])


class MedicationIntakeRequest(CoreApiSchema):
    profile_id: str
    occurrence_id: str
    actual_intake_time: Optional[datetime] = None
    actor_user_id: str
    device_id: str
    mutation_id: str
    stock_lot_id: Optional[str] = None
    notes: Optional[str] = None


class IntakeConfirmRequest(CoreApiSchema):
    schedule_time_id: Optional[str] = None
    occurrence_id: Optional[str] = None
    actual_intake_time: Optional[datetime] = None
    status: str = "taken"
    profile_id: Optional[str] = None
    actor_user_id: Optional[str] = "default-user"
    device_id: Optional[str] = "default-device"
    mutation_id: Optional[str] = None
    stock_lot_id: Optional[str] = None


class TimeSlotItem(CoreApiSchema):
    time: str
    label: Optional[str] = None


class CreateScheduleRequest(CoreApiSchema):
    profile_id: Optional[str] = None
    profile_i_d: Optional[str] = None
    cabinet_item_id: Optional[str] = None
    cabinet_item_i_d: Optional[str] = None
    prescription_item_id: Optional[str] = None
    prescription_item_i_d: Optional[str] = None
    drug_id: Optional[str] = None
    drug_i_d: Optional[str] = None
    drug_name: Optional[str] = None
    dosage_amount: float = 1.0
    dosage_unit: str = "viên"
    frequency_type: str = "daily"
    interval_days: Optional[int] = None
    weekdays: Optional[Any] = None
    meal_relation: str = "after_meal"
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    time_slots: List[TimeSlotItem] = []
    schedule_id: Optional[str] = None


@router.post("/schedules", status_code=status.HTTP_201_CREATED)
@router.post("/medications/schedules", status_code=status.HTTP_201_CREATED)
def create_schedule_endpoint(payload: CreateScheduleRequest, db: Session = Depends(get_db)):
    prof_id = payload.profile_id or payload.profile_i_d
    if not prof_id:
        prof_id = "default-profile"

    cab_id = payload.cabinet_item_id or payload.cabinet_item_i_d
    rx_id = payload.prescription_item_id or payload.prescription_item_i_d
    d_id = payload.drug_id or payload.drug_i_d

    slots = [{"time": s.time, "label": s.label} for s in payload.time_slots]
    if not slots:
        slots = [{"time": "08:00", "label": "Sáng"}]

    try:
        result = create_schedule_service(
            db=db,
            profile_id=prof_id,
            dosage_amount=payload.dosage_amount,
            dosage_unit=payload.dosage_unit,
            time_slots=slots,
            drug_name=payload.drug_name,
            cabinet_item_id=cab_id,
            prescription_item_id=rx_id,
            drug_id=d_id,
            frequency_type=payload.frequency_type,
            interval_days=payload.interval_days,
            weekdays=payload.weekdays,
            meal_relation=payload.meal_relation,
            start_date=payload.start_date,
            end_date=payload.end_date,
            schedule_id=payload.schedule_id,
        )
        return api_success(result)
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/schedules/today")
@router.get("/medications/schedules/today")
def get_today_schedule_endpoint(
    profile_id: Optional[str] = Query(None, alias="profileID"),
    query_date: Optional[date] = Query(None, alias="date"),
    db: Session = Depends(get_db)
):
    prof_id = profile_id or "default-profile"
    items = get_today_schedule_service(db=db, profile_id=prof_id, query_date=query_date)
    return api_success(items)


@router.post("/medications/intake")
def record_intake_endpoint(payload: MedicationIntakeRequest, db: Session = Depends(get_db)):
    try:
        event = record_intake_facade(
            db=db,
            profile_id=payload.profile_id,
            occurrence_id=payload.occurrence_id,
            actor_user_id=payload.actor_user_id,
            device_id=payload.device_id,
            mutation_id=payload.mutation_id,
            actual_intake_time=payload.actual_intake_time,
            stock_lot_id=payload.stock_lot_id,
            notes=payload.notes,
        )
        db.commit()
        return api_success({
            "intakeEventId": event.id,
            "occurrenceId": event.occurrence_id,
            "actualIntakeTime": event.actual_intake_time.isoformat() if event.actual_intake_time else None,
            "doseQuantity": float(event.dose_quantity),
            "stockLotId": event.stock_lot_id,
            "status": "taken",
        })
    except OccurrenceNotFoundError:
        raise HTTPException(status_code=404, detail="Dose occurrence not found")
    except IntakePermissionDeniedError:
        raise HTTPException(status_code=403, detail="Permission denied to record intake")
    except IntakeWindowClosedError as e:
        raise HTTPException(status_code=422, detail=str(e))
    except DoseAlreadyProcessedError as e:
        raise HTTPException(status_code=409, detail=str(e))


@router.post("/intakes/confirm")
def confirm_intake_spec(payload: IntakeConfirmRequest, db: Session = Depends(get_db)):
    occ_id = payload.occurrence_id
    if not occ_id and payload.schedule_time_id:
        occ = (
            db.query(DoseOccurrence)
            .filter(DoseOccurrence.id == payload.schedule_time_id)
            .first()
        )
        if occ:
            occ_id = occ.id
            if not payload.profile_id:
                payload.profile_id = occ.profile_id

    if not occ_id:
        raise HTTPException(status_code=404, detail="Could not find dose occurrence for schedule")

    mut_id = payload.mutation_id or str(uuid.uuid4())
    prof_id = payload.profile_id or "default-profile"

    try:
        event = record_intake_facade(
            db=db,
            profile_id=prof_id,
            occurrence_id=occ_id,
            actor_user_id=payload.actor_user_id or "default-user",
            device_id=payload.device_id or "default-device",
            mutation_id=mut_id,
            actual_intake_time=payload.actual_intake_time,
            stock_lot_id=payload.stock_lot_id,
        )
        return api_success({
            "logID": event.id,
            "status": "taken",
            "cabinetStockDeducted": float(event.dose_quantity),
            "remainingStock": event.remaining_stock,
            "currentStreak": event.current_streak,
        })
    except OccurrenceNotFoundError:
        raise HTTPException(status_code=404, detail="Dose occurrence not found")
    except IntakePermissionDeniedError:
        raise HTTPException(status_code=403, detail="Permission denied")
    except (IntakeWindowClosedError, DoseAlreadyProcessedError) as e:
        raise HTTPException(status_code=422, detail=str(e))
