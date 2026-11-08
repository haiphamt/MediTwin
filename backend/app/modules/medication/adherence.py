"""Read-only adherence projections. Intake events, never client counters, earn credit."""
from datetime import datetime, time, timedelta, timezone
from zoneinfo import ZoneInfo

from sqlalchemy import and_

from app.modules.medication.models import DoseOccurrence, IntakeEvent


def utc(value):
    return value.replace(tzinfo=timezone.utc) if value.tzinfo is None else value.astimezone(timezone.utc)


def adherence_summary(db, profile_id, timezone_name="Asia/Ho_Chi_Minh", now=None):
    zone = ZoneInfo(timezone_name)
    now = utc(now or datetime.now(timezone.utc))
    today = now.astimezone(zone).date()
    end = datetime.combine(today + timedelta(days=1), time.min, zone).astimezone(timezone.utc)
    # Keep historical doses even after a rule is archived/deleted. Cancelled doses
    # do not contribute. Scope both sides of the join to the authorized profile.
    rows = (db.query(DoseOccurrence, IntakeEvent)
        .outerjoin(IntakeEvent, and_(IntakeEvent.occurrence_id == DoseOccurrence.id,
                                    IntakeEvent.profile_id == profile_id))
        .filter(DoseOccurrence.profile_id == profile_id,
                DoseOccurrence.deleted_at.is_(None), DoseOccurrence.status != "cancelled",
                DoseOccurrence.scheduled_for < end).all())
    occurrences, latest = {}, {}
    for occurrence, event in rows:
        occurrences[occurrence.id] = occurrence
        if event and (event.occurrence_id not in latest or
                      (utc(event.created_at), event.id) >
                      (utc(latest[event.occurrence_id].created_at), latest[event.occurrence_id].id)):
            latest[event.occurrence_id] = event
    days = {}
    for occurrence in occurrences.values():
        due = utc(occurrence.scheduled_for)
        key = due.astimezone(zone).date().isoformat()
        day = days.setdefault(key, {"date": key, "scheduledCount": 0, "dueCount": 0,
                                    "takenCount": 0, "missedCount": 0})
        event = latest.get(occurrence.id)
        taken = bool(event and event.event_type in {"taken", "taken_late"}
                     and event.actual_at and utc(event.actual_at) <= now)
        day["scheduledCount"] += 1
        day["takenCount"] += int(taken)
        day["dueCount"] += int(due <= now or taken)
        day["missedCount"] += int(not taken and (
            key < today.isoformat() or occurrence.status in {"missed", "skipped"}
            or bool(event and event.event_type == "skipped")))
    current = longest = 0
    for key in sorted(days):
        day = days[key]
        day["completed"] = day["scheduledCount"] == day["takenCount"]
        day["adherenceRate"] = (day["takenCount"] / day["dueCount"] if day["dueCount"] else None)
        if day["completed"]:
            current += 1
            longest = max(longest, current)
        elif key != today.isoformat() or day["missedCount"]:
            current = 0
    recent = []
    for offset in range(29, -1, -1):
        key = (today - timedelta(days=offset)).isoformat()
        recent.append(days.get(key, {"date": key, "scheduledCount": 0, "dueCount": 0,
            "takenCount": 0, "missedCount": 0, "completed": False, "adherenceRate": None}))
    return {"profileID": profile_id, "timezone": timezone_name, "asOf": now.isoformat(),
            "currentStreak": current, "longestStreak": longest,
            "hasMissedDoseToday": bool(recent[-1]["missedCount"]), "days": recent}
