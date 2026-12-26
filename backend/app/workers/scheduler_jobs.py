from __future__ import annotations

import logging
from datetime import datetime, date, timezone, timedelta
from typing import Any, Dict, List, Optional
from uuid import UUID

from sqlalchemy import and_, func, cast, Date
from sqlalchemy.orm import Session

from app.core.config import settings
from app.modules.health.models import Profile
from app.modules.medication.models import DoseOccurrence, ScheduleRule
from app.modules.sharing.models import CaregiverGrant, ProfileShare
from app.workers.outbox_consumer import enqueue_notification
from app.modules.notification.policy import caregiver_recipients, utc
from app.modules.notification.models import NotificationOutbox
from app.modules.notification.runtime_store import runtime_store
from zoneinfo import ZoneInfo

logger = logging.getLogger(__name__)

# Fallback in-memory cache cho cooldown khi không có Redis runtime
_MEMORY_COOLDOWNS: Dict[str, float] = {}


def check_and_set_cooldown(redis_client: Any, key: str, ttl_seconds: int = 14400) -> bool:
    """Kiểm tra và đặt khóa Cooldown nguyên tử. Trả về True nếu được phép gửi (chưa bị cooldown)."""
    if redis_client:
        try:
            # set nx=True trả về True nếu key chưa tồn tại và set thành công
            acquired = redis_client.set(key, "active", ex=ttl_seconds, nx=True)
            return bool(acquired)
        except Exception as e:
            logger.warning('Scheduler cooldown store unavailable error_type=%s', type(e).__name__)
            if settings.APP_ENV in {'production', 'staging'}:
                return False

    if settings.APP_ENV in {'production', 'staging'}:
        return False

    # Fallback in-memory
    import time
    now_ts = time.time()
    expire_ts = _MEMORY_COOLDOWNS.get(key)
    if expire_ts and now_ts < expire_ts:
        return False  # Vẫn trong thời gian cooldown

    _MEMORY_COOLDOWNS[key] = now_ts + ttl_seconds
    return True


def scan_secondary_reminders(db: Session, now_dt: Optional[datetime] = None) -> int:
    """Job 1: Quét các cữ thuốc đã quá giờ hẹn 20 phút mà chưa uống (BR-REM-002).
    
    Tối đa nhắc lại 3 lần. Đẩy thông báo phụ vào notification.outbox.
    """
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
    now = now_dt or (datetime.utcnow() if is_sqlite else datetime.now(timezone.utc))

    # Tìm các occurrence quá hạn từ 20 phút trở lên, chưa uống, snooze_count < 3
    # Ngưỡng: scheduled_for <= now - 20m, và không quá cũ (ví dụ trong vòng 24h)
    min_overdue = now - timedelta(minutes=settings.SECONDARY_REMINDER_DELAY_MINUTES)
    max_overdue = now - timedelta(hours=24)

    occurrences = (
        db.query(DoseOccurrence)
        .filter(
            DoseOccurrence.status == "scheduled",
            DoseOccurrence.deleted_at.is_(None),
            DoseOccurrence.snooze_count < settings.SECONDARY_REMINDER_MAX_ATTEMPTS,
            DoseOccurrence.scheduled_for <= min_overdue,
            DoseOccurrence.scheduled_for >= max_overdue,
        )
        .all()
    )

    count = 0
    for occ in occurrences:
        previous = occ.last_snoozed_at or occ.scheduled_for
        if utc(now) < utc(previous) + timedelta(minutes=settings.SECONDARY_REMINDER_DELAY_MINUTES):
            continue
        schedule = db.query(ScheduleRule).filter(ScheduleRule.id == occ.schedule_id).first()
        if not schedule or schedule.deleted_at or schedule.status != "active":
            continue
        zone = ZoneInfo(schedule.timezone)
        if utc(occ.scheduled_for).astimezone(zone).date() != utc(now).astimezone(zone).date():
            continue
        drug_name = schedule.drug_name_snapshot if schedule else "Thuốc theo lịch"
        next_attempt = occ.snooze_count + 1

        # Lấy profile owner làm recipient
        profile = db.query(Profile).filter(Profile.id == occ.profile_id).first()
        if not profile or profile.deleted_at:
            continue
        recipients = {uid for uid in caregiver_recipients(db, profile.id, now)
                      if runtime_store.reminders_enabled(uid, profile.id)}

        dedup_key = f"secondary_reminder:{occ.id}:attempt_{next_attempt}"
        payload = {
            "title": f"🔔 Nhắc nhở uống thuốc (Lần {next_attempt})",
            "body": f"{profile.display_name}: {drug_name}, {schedule.dose_amount} {schedule.dose_unit} ({schedule.meal_relation}). Vui lòng kiểm tra cữ chưa uống.",
            "expiresAt": (utc(now) + timedelta(minutes=20)).isoformat(),
            "data": {
                "type": "secondary_reminder",
                "occurrenceId": str(occ.id),
                "scheduleId": str(occ.schedule_id),
                "attempt": next_attempt,
            },
        }

        # Personal retries are local alarms; FCM is only for opted-in caregivers.
        for recipient_user_id in recipients:
            enqueue_notification(
                db=db, recipient_user_id=recipient_user_id, profile_id=occ.profile_id,
                notification_type="secondary_reminder",
                deduplication_key=f"{dedup_key}:{recipient_user_id}", payload=payload,
            )

        occ.snooze_count = next_attempt
        occ.last_snoozed_at = now
        count += 1

    db.commit()
    return count


def finalize_daily_missed_doses(db: Session, target_date: Optional[date] = None, now_dt=None) -> int:
    """Job 2: Quét chốt trạng thái missed cho toàn bộ cữ thuốc trong ngày lúc 23:59 (BR-INT-001)."""
    now = utc(now_dt or datetime.now(timezone.utc))
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()

    # Query occurrences có scheduled_for trong check_date mà status vẫn là 'scheduled'
    query = db.query(DoseOccurrence).filter(
        DoseOccurrence.status == "scheduled",
        DoseOccurrence.deleted_at.is_(None),
    )

    occurrences = query.all()

    count = 0
    for occ in occurrences:
        rule = db.query(ScheduleRule).filter(ScheduleRule.id == occ.schedule_id).first()
        zone = ZoneInfo(rule.timezone if rule else "Asia/Ho_Chi_Minh")
        local_now = now.astimezone(zone)
        check_date = target_date or (local_now.date() if (local_now.hour, local_now.minute) >= (23, 59)
                                    else local_now.date() - timedelta(days=1))
        if utc(occ.scheduled_for).astimezone(zone).date() > check_date:
            continue
        occ.status = "missed"
        count += 1

    db.commit()
    return count


def scan_due_dependent_reminders(db, now_dt=None):
    now = utc(now_dt or datetime.now(timezone.utc))
    count = 0
    for occ in db.query(DoseOccurrence).filter(DoseOccurrence.status == "scheduled", DoseOccurrence.deleted_at.is_(None)).all():
        due = utc(occ.scheduled_for)
        if not due <= now < due + timedelta(minutes=20):
            continue
        rule = db.query(ScheduleRule).filter(ScheduleRule.id == occ.schedule_id).first()
        profile = db.query(Profile).filter(Profile.id == occ.profile_id).first()
        if not rule or rule.deleted_at or rule.status != "active" or not profile or profile.deleted_at:
            continue
        for user_id in caregiver_recipients(db, profile.id, now):
            if not runtime_store.reminders_enabled(user_id, profile.id):
                continue
            key = f"dependent_reminder:{occ.id}:{user_id}"
            if db.query(NotificationOutbox).filter(NotificationOutbox.deduplication_key == key).first():
                continue
            enqueue_notification(db, user_id, "dependent_reminder", key,
                {"title": f"Đến giờ uống thuốc: {profile.display_name}",
                 "body": f"{rule.drug_name_snapshot}: {rule.dose_amount} {rule.dose_unit} ({rule.meal_relation})",
                 "expiresAt": (due + timedelta(minutes=20)).isoformat(),
                 "data": {"type": "dependent_reminder", "occurrenceId": str(occ.id), "scheduleId": str(rule.id)}},
                profile_id=profile.id)
            count += 1
    db.commit()
    return count


def _missed_pair(db, profile_id, now):
    doses = [o for o in db.query(DoseOccurrence).filter(
        DoseOccurrence.profile_id == profile_id, DoseOccurrence.deleted_at.is_(None)
    ).order_by(DoseOccurrence.scheduled_for, DoseOccurrence.id).all()
        if utc(o.scheduled_for) <= now and o.status != "cancelled"]
    # Pending doses after the missed pair do not erase that alert while today's
    # doses are still unresolved. An intervening taken/skipped dose does break it.
    while doses and doses[-1].status == 'scheduled':
        doses.pop()
    slots = {}
    for dose in doses:
        slots.setdefault(utc(dose.scheduled_for), []).append(dose)
    times = sorted(slots)
    if len(times) >= 2:
        first, second = times[-2:]
        rule = db.query(ScheduleRule).filter(ScheduleRule.id == slots[second][0].schedule_id).first()
        zone = ZoneInfo(rule.timezone if rule else "Asia/Ho_Chi_Minh")
        if first.astimezone(zone).date() == second.astimezone(zone).date() and all(
            d.status == "missed" for d in slots[first] + slots[second]
        ):
            return slots[second][0]
    groups = {}
    for dose in doses:
        rule = db.query(ScheduleRule).filter(ScheduleRule.id == dose.schedule_id).first()
        key = (rule.drug_id or rule.drug_name_snapshot.casefold()) if rule else dose.schedule_id
        groups.setdefault(key, []).append(dose)
    pairs = []
    for group in groups.values():
        while group and group[-1].status == 'scheduled':
            group.pop()
        if len(group) < 2 or not all(d.status == 'missed' for d in group[-2:]):
            continue
        rule = db.query(ScheduleRule).filter(ScheduleRule.id == group[-1].schedule_id).first()
        zone = ZoneInfo(rule.timezone if rule else 'Asia/Ho_Chi_Minh')
        if utc(group[-2].scheduled_for).astimezone(zone).date() != utc(group[-1].scheduled_for).astimezone(zone).date():
            pairs.append(group[-1])
    return max(pairs, key=lambda d: utc(d.scheduled_for)) if pairs else None


def scan_caregiver_alerts(db, redis_client=None, now_dt=None):
    now = utc(now_dt or datetime.now(timezone.utc))
    count = 0
    profile_ids = db.query(DoseOccurrence.profile_id).filter(
        DoseOccurrence.status == "missed", DoseOccurrence.deleted_at.is_(None)
    ).distinct().all()
    for (profile_id,) in profile_ids:
        trigger = _missed_pair(db, profile_id, now)
        recipients = caregiver_recipients(db, profile_id, now) if trigger else set()
        if not recipients:
            continue
        recent = db.query(NotificationOutbox).filter(
            NotificationOutbox.profile_id == profile_id, NotificationOutbox.notification_type == "caregiver_alert"
        ).order_by(NotificationOutbox.created_at.desc()).first()
        if recent and utc(recent.created_at) + timedelta(seconds=settings.CAREGIVER_ALERT_COOLDOWN_SECONDS) > now:
            continue
        profile = db.query(Profile).filter(Profile.id == profile_id).first()
        for user_id in recipients:
            key = f"caregiver_alert:{profile_id}:{trigger.id}:{user_id}"
            if db.query(NotificationOutbox).filter(NotificationOutbox.deduplication_key == key).first():
                continue
            enqueue_notification(db, user_id, "caregiver_alert", key,
                {"title": "🚨 CẢNH BÁO KHẨN CẤP: Người thân quên uống thuốc!",
                 "body": f"CẢNH BÁO: {profile.display_name} đã bỏ lỡ 2 cữ thuốc liên tiếp. Vui lòng liên hệ kiểm tra",
                 "data": {"type": "caregiver_emergency_alert", "patientProfileId": str(profile_id), "missedDoseCount": 2}},
                profile_id=profile_id)
            count += 1
    db.commit()
    return count
