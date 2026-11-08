"""Authenticated medication reads, also available when the prototype API is off."""
from datetime import datetime, time, timedelta, timezone
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from fastapi import APIRouter, Depends, HTTPException, Query

from app.core.database import get_db
from app.core.schemas import api_success
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.medication.adherence import adherence_summary
from app.modules.medication.models import DoseOccurrence, ScheduleRule
from app.modules.sync.mobile_router import own_profile

router = APIRouter(prefix="/medications", tags=["Authenticated medication"])


def valid_zone(value):
    try:
        return ZoneInfo(value)
    except (ValueError, ZoneInfoNotFoundError):
        raise HTTPException(422, "Invalid timezone") from None


@router.get("/adherence")
def adherence(profileID: str, timezone: str = Query("Asia/Ho_Chi_Minh", max_length=100),
              user=Depends(authenticated_user), db=Depends(get_db)):
    own_profile(db, user, profileID)
    valid_zone(timezone)
    return api_success(adherence_summary(db, profileID, timezone))


@router.get("/today")
def today(profileID: str, timezone_name: str = Query("Asia/Ho_Chi_Minh", alias="timezone", max_length=100),
          user=Depends(authenticated_user), db=Depends(get_db)):
    own_profile(db, user, profileID)
    zone = valid_zone(timezone_name)
    day = datetime.now(timezone.utc).astimezone(zone).date()
    start = datetime.combine(day, time.min, zone).astimezone(timezone.utc)
    end = datetime.combine(day + timedelta(days=1), time.min, zone).astimezone(timezone.utc)
    rows = (db.query(DoseOccurrence, ScheduleRule)
        .join(ScheduleRule, ScheduleRule.id == DoseOccurrence.schedule_id)
        .filter(DoseOccurrence.profile_id == profileID, ScheduleRule.profile_id == profileID,
                DoseOccurrence.deleted_at.is_(None), ScheduleRule.deleted_at.is_(None),
                DoseOccurrence.status != "cancelled", DoseOccurrence.scheduled_for >= start,
                DoseOccurrence.scheduled_for < end)
        .order_by(DoseOccurrence.scheduled_for).all())
    return api_success([{"id": dose.id, "medicineId": rule.id,
        "medicineName": rule.drug_name_snapshot, "dosage": f"{rule.dose_amount:g} {rule.dose_unit}",
        "time": (dose.scheduled_for.replace(tzinfo=timezone.utc) if dose.scheduled_for.tzinfo is None
                 else dose.scheduled_for).isoformat(),
        "isTaken": dose.status in {"taken", "taken_late"}} for dose, rule in rows])
