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
            logger.warning(f"[Scheduler] Lỗi Redis ({e}). Dùng fallback in-memory cooldown.")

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
        schedule = db.query(ScheduleRule).filter(ScheduleRule.id == occ.schedule_id).first()
        drug_name = schedule.drug_name_snapshot if schedule else "Thuốc theo lịch"
        next_attempt = occ.snooze_count + 1

        # Lấy profile owner làm recipient
        profile = db.query(Profile).filter(Profile.id == occ.profile_id).first()
        recipient_user_id = profile.owner_user_id if profile and profile.owner_user_id else occ.profile_id

        dedup_key = f"secondary_reminder:{occ.id}:attempt_{next_attempt}"
        payload = {
            "title": f"🔔 Nhắc nhở uống thuốc (Lần {next_attempt})",
            "body": f"Bạn có cữ thuốc {drug_name} chưa uống. Vui lòng bấm xác nhận hoặc hoãn liều.",
            "data": {
                "type": "secondary_reminder",
                "occurrenceId": str(occ.id),
                "scheduleId": str(occ.schedule_id),
                "attempt": next_attempt,
            },
        }

        enqueue_notification(
            db=db,
            recipient_user_id=recipient_user_id,
            profile_id=occ.profile_id,
            notification_type="secondary_reminder",
            deduplication_key=dedup_key,
            payload=payload,
        )

        occ.snooze_count = next_attempt
        occ.last_snoozed_at = now
        count += 1

    db.commit()
    return count


def finalize_daily_missed_doses(db: Session, target_date: Optional[date] = None) -> int:
    """Job 2: Quét chốt trạng thái missed cho toàn bộ cữ thuốc trong ngày lúc 23:59 (BR-INT-001)."""
    check_date = target_date or date.today()
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()

    # Query occurrences có scheduled_for trong check_date mà status vẫn là 'scheduled'
    query = db.query(DoseOccurrence).filter(
        DoseOccurrence.status == "scheduled",
        DoseOccurrence.deleted_at.is_(None),
    )

    if is_sqlite:
        # Trong SQLite so sánh string date hoặc filter thủ công
        occurrences = [
            occ for occ in query.all()
            if occ.scheduled_for.date() <= check_date
        ]
    else:
        occurrences = query.filter(
            func.date(DoseOccurrence.scheduled_for) <= check_date
        ).all()

    count = 0
    for occ in occurrences:
        occ.status = "missed"
        count += 1

    db.commit()
    return count


def scan_caregiver_alerts(db: Session, redis_client: Any = None) -> int:
    """Job 3: Quét phát hiện 2 cữ missed liên tiếp và bắn cảnh báo Người chăm sóc (BR-ALT-001, BR-ALT-002)."""
    # Lấy danh sách profile_id có cữ missed
    missed_profiles = (
        db.query(DoseOccurrence.profile_id)
        .filter(DoseOccurrence.status == "missed", DoseOccurrence.deleted_at.is_(None))
        .distinct()
        .all()
    )

    alert_count = 0
    for (prof_id,) in missed_profiles:
        # Lấy 2 cữ gần nhất của profile này
        recent_doses = (
            db.query(DoseOccurrence)
            .filter(DoseOccurrence.profile_id == prof_id, DoseOccurrence.deleted_at.is_(None))
            .order_by(DoseOccurrence.scheduled_for.desc())
            .limit(2)
            .all()
        )

        if len(recent_doses) == 2 and all(d.status == "missed" for d in recent_doses):
            # Phát hiện 2 cữ Missed liên tiếp!
            cooldown_key = f"cooldown:caregiver_alert:{prof_id}"
            can_send = check_and_set_cooldown(
                redis_client=redis_client,
                key=cooldown_key,
                ttl_seconds=settings.CAREGIVER_ALERT_COOLDOWN_SECONDS,
            )

            if not can_send:
                logger.info(f"[CaregiverAlert] Bệnh nhân {prof_id} đang trong thời gian Cooldown 4h. Bỏ qua.")
                continue

            # Tìm người chăm sóc có quyền quản lý
            caregiver_ids: List[str] = []
            grants = (
                db.query(CaregiverGrant)
                .filter(
                    CaregiverGrant.profile_id == prof_id,
                    CaregiverGrant.can_manage == True,
                    CaregiverGrant.revoked_at.is_(None),
                )
                .all()
            )
            for g in grants:
                caregiver_ids.append(g.caregiver_user_id)

            shares = (
                db.query(ProfileShare)
                .filter(
                    ProfileShare.profile_id == prof_id,
                    ProfileShare.can_manage == True,
                    ProfileShare.grantee_user_id.isnot(None),
                    ProfileShare.revoked_at.is_(None),
                )
                .all()
            )
            for s in shares:
                if s.grantee_user_id not in caregiver_ids:
                    caregiver_ids.append(s.grantee_user_id)

            profile = db.query(Profile).filter(Profile.id == prof_id).first()
            patient_name = profile.display_name if profile else "Người thân"

            for cg_id in caregiver_ids:
                dedup_key = f"caregiver_alert:{prof_id}:{recent_doses[0].id}"
                payload = {
                    "title": "🚨 CẢNH BÁO KHẨN CẤP: Người thân quên uống thuốc!",
                    "body": f"{patient_name} đã bỏ lỡ 2 cữ thuốc liên tiếp. Vui lòng liên hệ hỗ trợ ngay.",
                    "data": {
                        "type": "caregiver_emergency_alert",
                        "patientProfileId": str(prof_id),
                        "missedDoseCount": 2,
                    },
                }
                enqueue_notification(
                    db=db,
                    recipient_user_id=cg_id,
                    profile_id=prof_id,
                    notification_type="caregiver_alert",
                    deduplication_key=dedup_key,
                    payload=payload,
                )
                alert_count += 1

    db.commit()
    return alert_count
