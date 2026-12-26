from __future__ import annotations

import json
import uuid
from datetime import datetime, date, time, timedelta, timezone
from typing import Any, Dict, List, Optional, Union
from zoneinfo import ZoneInfo
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.orm import Session

from app.modules.medication.models import ScheduleRule, ScheduleTime, DoseOccurrence, IntakeEvent
from app.modules.inventory.models import StockLot
from app.modules.notification.policy import utc
from app.modules.sync.service import entity_to_dict, record_change_feed_if_sqlite


VIETNAM_TZ = ZoneInfo("Asia/Ho_Chi_Minh")


def map_meal_relation(val: Optional[str]) -> str:
    if not val:
        return "independent"
    v = val.lower().strip()
    if v in ("before", "before_meal"):
        return "before"
    if v in ("after", "after_meal"):
        return "after"
    if v in ("during", "during_meal"):
        return "during"
    return "independent"


def map_recurrence_type(val: Optional[str]) -> str:
    if not val:
        return "daily"
    v = val.lower().strip()
    if v in ("daily", "hang_ngay"):
        return "daily"
    if v in ("interval", "interval_days", "cach_ngay"):
        return "interval_days"
    if v in ("weekdays", "ngay_trong_tuan"):
        return "weekdays"
    return "daily"


def parse_time_string(time_str: str) -> time:
    # Handles "08:00", "8:00", "08:00:00"
    parts = [int(p) for p in time_str.strip().split(":")]
    if len(parts) == 2:
        return time(hour=parts[0], minute=parts[1])
    elif len(parts) >= 3:
        return time(hour=parts[0], minute=parts[1], second=parts[2])
    return time(hour=8, minute=0)


def expand_occurrences_for_rule(
    db: Session,
    rule: ScheduleRule,
    start_from: Optional[date] = None,
    days: int = 7,
    *,
    reconcile_from: Optional[datetime] = None,
    actor_user_id: Optional[str] = None,
    device_id: Optional[str] = None,
) -> List[DoseOccurrence]:
    """Expand the inclusive horizon and reconcile future doses after a schedule edit."""
    rule_tz = ZoneInfo(rule.timezone)
    if start_from is None:
        start_from = datetime.now(rule_tz).date()

    allowed_weekdays = set()
    if rule.weekdays:
        try:
            parsed = rule.weekdays if isinstance(rule.weekdays, list) else json.loads(rule.weekdays)
            if isinstance(parsed, list):
                allowed_weekdays = {int(x) for x in parsed}
        except (ValueError, TypeError):
            for part in str(rule.weekdays).split(","):
                if part.strip().isdigit():
                    allowed_weekdays.add(int(part.strip()))

    def matches(day: date) -> bool:
        if day < rule.start_date or (rule.end_date and day > rule.end_date):
            return False
        if rule.recurrence_type == 'daily':
            return True
        if rule.recurrence_type == 'interval_days':
            return (day - rule.start_date).days % (rule.interval_days or 1) == 0
        return rule.recurrence_type == 'weekdays' and day.isoweekday() in allowed_weekdays

    slots = set()
    if rule.status == 'active' and rule.deleted_at is None:
        slots = {slot.local_time for slot in rule.times if slot.deleted_at is None}

    def instants(day: date) -> set[datetime]:
        if not matches(day):
            return set()
        return {utc(datetime.combine(day, slot, rule_tz)) for slot in slots}

    horizon_start = utc(datetime.combine(start_from, time.min, rule_tz))
    horizon_end = utc(datetime.combine(start_from + timedelta(days=days + 1), time.min, rule_tz))
    query = db.query(DoseOccurrence).filter(
        DoseOccurrence.schedule_id == rule.id,
        DoseOccurrence.profile_id == rule.profile_id,
        DoseOccurrence.scheduled_for >= horizon_start,
    )
    if reconcile_from is None:
        query = query.filter(DoseOccurrence.scheduled_for < horizon_end)
    else:
        query = query.order_by(DoseOccurrence.id).with_for_update()
    rows = query.all()
    # Keep retired IDs reserved as well. Old records may have a non-deterministic
    # ID, so match a live occurrence by instant before creating a deterministic ID.
    by_instant = {utc(row.scheduled_for): row for row in rows if row.deleted_at is None}
    reserved_ids = {row.id for row in rows}
    changed = []
    sqlite = db.get_bind().dialect.name == 'sqlite'
    if reconcile_from is not None:
        instants_by_day = {}
        for due, row in by_instant.items():
            if due <= reconcile_from or row.status not in {'scheduled', 'cancelled'}:
                continue
            local_day = due.astimezone(rule_tz).date()
            if local_day not in instants_by_day:
                instants_by_day[local_day] = instants(local_day)
            status = 'scheduled' if due in instants_by_day[local_day] else 'cancelled'
            if status != row.status:
                row.status = status
                if sqlite:
                    row.row_version += 1
                changed.append(row)

    pending = []
    for offset in range(days + 1):
        for due in sorted(instants(start_from + timedelta(days=offset))):
            if due in by_instant:
                continue
            occurrence_id = str(uuid.uuid5(uuid.NAMESPACE_URL, f'meditwin:dose:{rule.id}:{int(due.timestamp())}'))
            if occurrence_id in reserved_ids:
                continue
            pending.append(dict(id=occurrence_id, profile_id=rule.profile_id, schedule_id=rule.id,
                                scheduled_for=due, status='scheduled', snooze_count=0))
            reserved_ids.add(occurrence_id)

    if not sqlite and pending:
        statement = insert(DoseOccurrence).values(pending).on_conflict_do_nothing().returning(DoseOccurrence)
        created_occurrences = list(db.scalars(statement))
    else:
        created_occurrences = [DoseOccurrence(**values) for values in pending]
        db.add_all(created_occurrences)
    db.flush()
    if sqlite:
        for operation, occurrences in (('insert', created_occurrences), ('update', changed)):
            for occurrence in occurrences:
                record_change_feed_if_sqlite(db, 'medication.dose_occurrences', occurrence.id,
                                             operation, occurrence.row_version, entity_to_dict(occurrence),
                                             actor_user_id=actor_user_id, device_id=device_id,
                                             profile_id=occurrence.profile_id)
    return created_occurrences


def create_schedule_service(
    db: Session,
    profile_id: str,
    dosage_amount: float,
    dosage_unit: str,
    time_slots: List[Dict[str, Any]],
    drug_name: Optional[str] = None,
    cabinet_item_id: Optional[str] = None,
    prescription_item_id: Optional[str] = None,
    drug_id: Optional[str] = None,
    drug_release_id: Optional[str] = None,
    frequency_type: str = "daily",
    interval_days: Optional[int] = None,
    weekdays: Optional[Union[List[int], str]] = None,
    meal_relation: str = "after",
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    schedule_id: Optional[str] = None,
    timezone_str: str = "Asia/Ho_Chi_Minh"
) -> Dict[str, Any]:
    """
    Tạo một schedule_rule và các schedule_times, sau đó tự động sinh cữ thuốc 7 ngày tới.
    """
    # 1. Resolve drug name and drug_id if cabinet_item_id is provided
    resolved_drug_name = drug_name
    resolved_drug_id = drug_id

    if cabinet_item_id:
        stock_lot = db.query(StockLot).filter(StockLot.id == cabinet_item_id).first()
        if stock_lot:
            if not resolved_drug_name:
                resolved_drug_name = stock_lot.drug_name_snapshot
            if not resolved_drug_id:
                resolved_drug_id = stock_lot.drug_id
            if not dosage_unit and stock_lot.unit:
                dosage_unit = stock_lot.unit

    if not resolved_drug_name:
        resolved_drug_name = "Thuốc theo lịch"

    if start_date is None:
        start_date = datetime.now(VIETNAM_TZ).date()

    norm_recurrence = map_recurrence_type(frequency_type)
    norm_meal = map_meal_relation(meal_relation)

    weekdays_str = None
    if weekdays:
        if isinstance(weekdays, list):
            weekdays_str = json.dumps(weekdays)
        else:
            weekdays_str = str(weekdays)

    rule_uuid = schedule_id or str(uuid.uuid4())

    schedule_rule = ScheduleRule(
        id=rule_uuid,
        profile_id=profile_id,
        prescription_item_id=prescription_item_id,
        drug_id=resolved_drug_id,
        drug_release_id=drug_release_id,
        drug_name_snapshot=resolved_drug_name,
        dose_amount=dosage_amount,
        dose_unit=dosage_unit or "viên",
        recurrence_type=norm_recurrence,
        interval_days=interval_days,
        weekdays=weekdays_str,
        meal_relation=norm_meal,
        start_date=start_date,
        end_date=end_date,
        timezone=timezone_str,
        status="active"
    )
    db.add(schedule_rule)
    db.flush()

    # 2. Add time slots
    slot_ids = []
    for slot in time_slots:
        raw_t = slot.get("time") if isinstance(slot, dict) else str(slot)
        parsed_t = parse_time_string(raw_t)
        st_id = str(uuid.uuid4())
        st = ScheduleTime(
            id=st_id,
            profile_id=profile_id,
            schedule_id=schedule_rule.id,
            local_time=parsed_t
        )
        db.add(st)
        slot_ids.append(st_id)

    db.flush()

    # 3. Expand occurrences for the next 7 days
    occurrences = expand_occurrences_for_rule(db, schedule_rule, start_from=start_date, days=7)
    db.commit()

    return {
        "scheduleId": schedule_rule.id,
        "profileId": profile_id,
        "drugName": resolved_drug_name,
        "timeSlotIds": slot_ids,
        "occurrencesGenerated": len(occurrences)
    }


def get_today_schedule_service(
    db: Session,
    profile_id: str,
    query_date: Optional[date] = None
) -> List[Dict[str, Any]]:
    """
    Lấy danh sách các cữ thuốc trong ngày chỉ định cho một profile_id (chuẩn Today View).
    """
    if query_date is None:
        query_date = datetime.now(VIETNAM_TZ).date()

    start_dt = datetime.combine(query_date, time(0, 0, 0), tzinfo=VIETNAM_TZ).astimezone(timezone.utc)
    end_dt = datetime.combine(query_date, time(23, 59, 59, 999999), tzinfo=VIETNAM_TZ).astimezone(timezone.utc)

    occurrences = (
        db.query(DoseOccurrence)
        .join(ScheduleRule, ScheduleRule.id == DoseOccurrence.schedule_id)
        .filter(
            DoseOccurrence.profile_id == profile_id,
            DoseOccurrence.scheduled_for >= start_dt,
            DoseOccurrence.scheduled_for <= end_dt,
            DoseOccurrence.deleted_at.is_(None)
        )
        .order_by(DoseOccurrence.scheduled_for.asc())
        .all()
    )

    results = []
    for occ in occurrences:
        rule = occ.schedule
        scheduled_utc = (occ.scheduled_for.replace(tzinfo=timezone.utc)
                         if occ.scheduled_for.tzinfo is None else occ.scheduled_for)
        local_time_str = scheduled_utc.astimezone(VIETNAM_TZ).strftime("%H:%M")

        # Find latest intake event if taken
        latest_intake = (
            db.query(IntakeEvent)
            .filter(IntakeEvent.occurrence_id == occ.id)
            .order_by(IntakeEvent.created_at.desc())
            .first()
        )

        intake_time_str = None
        if latest_intake and latest_intake.actual_at:
            intake_time_str = latest_intake.actual_at.isoformat()

        results.append({
            "occurrenceId": occ.id,
            "scheduleId": rule.id if rule else None,
            "drugName": rule.drug_name_snapshot if rule else "Thuốc",
            "dosage": f"{int(rule.dose_amount) if float(rule.dose_amount).is_integer() else float(rule.dose_amount)} {rule.dose_unit}" if rule else "",
            "scheduledTime": local_time_str,
            "scheduledFor": scheduled_utc.isoformat(),
            "mealRelation": rule.meal_relation if rule else "independent",
            "status": occ.status,
            "snoozeCount": occ.snooze_count,
            "intakeTime": intake_time_str
        })

    return results
