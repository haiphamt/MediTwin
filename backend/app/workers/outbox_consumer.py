from __future__ import annotations

import logging
from datetime import datetime, timezone, timedelta
from typing import Any, Dict, List, Optional
from uuid import UUID

from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.fcm import fcm_client
from app.modules.identity.models import Device
from app.modules.notification.models import NotificationOutbox
from app.modules.notification.policy import is_authorized, utc
from app.modules.notification.runtime_store import runtime_store
from app.modules.medication.models import DoseOccurrence, ScheduleRule

logger = logging.getLogger(__name__)


def enqueue_notification(
    db: Session,
    recipient_user_id: str,
    notification_type: str,
    deduplication_key: str,
    payload: Dict[str, Any],
    profile_id: Optional[str] = None,
    available_at: Optional[datetime] = None,
) -> NotificationOutbox:
    """Đưa thông báo vào transactional notification.outbox."""
    # Kiểm tra deduplication_key
    existing = (
        db.query(NotificationOutbox)
        .filter(NotificationOutbox.deduplication_key == deduplication_key)
        .first()
    )
    if existing:
        return existing

    outbox_item = NotificationOutbox(
        recipient_user_id=recipient_user_id,
        profile_id=profile_id,
        notification_type=notification_type,
        deduplication_key=deduplication_key,
        payload=payload,
        available_at=available_at or datetime.now(timezone.utc),
        attempts=0,
    )
    db.add(outbox_item)
    db.flush()
    return outbox_item


def process_outbox_batch(db: Session, batch_size: int = 50) -> int:
    """Quét và gửi các thông báo đang chờ trong notification.outbox với exponential backoff."""
    is_sqlite = db.get_bind().dialect.name == "sqlite"
    now_dt = datetime.utcnow() if is_sqlite else datetime.now(timezone.utc)

    query = (
        db.query(NotificationOutbox)
        .filter(
            NotificationOutbox.sent_at.is_(None),
            NotificationOutbox.attempts < 5,
            NotificationOutbox.available_at <= now_dt,
        )
        .order_by(NotificationOutbox.available_at.asc())
        .limit(batch_size)
    )

    if not is_sqlite:
        query = query.with_for_update(skip_locked=True)

    items = query.all()
    if not items:
        return 0

    processed_count = 0
    for item in items:
        try:
            if not is_authorized(db, item, now_dt):
                item.attempts = 5
                item.last_error = "Cancelled: recipient access revoked, expired or inactive"
                continue
            if item.notification_type in {"dose_reminder", "secondary_reminder", "dependent_reminder"}:
                occurrence_id = item.payload.get("data", {}).get("occurrenceId")
                occurrence = db.query(DoseOccurrence).filter(DoseOccurrence.id == occurrence_id).first()
                schedule = db.query(ScheduleRule).filter(ScheduleRule.id == occurrence.schedule_id).first() if occurrence else None
                if (not occurrence or occurrence.deleted_at or occurrence.status != "scheduled"
                        or not schedule or schedule.deleted_at or schedule.status != "active"):
                    item.attempts = 5
                    item.last_error = "Cancelled: dose completed or schedule inactive"
                    continue
                expires_at = item.payload.get("expiresAt")
                if expires_at and utc(datetime.fromisoformat(expires_at)) <= utc(now_dt):
                    item.attempts = 5
                    item.last_error = "Cancelled: reminder expired"
                    continue
            # 1. Tìm tokens của người nhận
            devices = (
                db.query(Device)
                .filter(
                    Device.user_id == item.recipient_user_id,
                    Device.revoked_at.is_(None),
                    Device.push_token_hash.isnot(None),
                )
                .all()
            )
            # A token simultaneously associated with another account is ambiguous:
            # suppress until registration rotates or the stale session is revoked.
            hashes = {d.push_token_hash for d in devices}
            ambiguous = {row[0] for row in db.query(Device.push_token_hash).filter(
                Device.push_token_hash.in_(hashes), Device.user_id != item.recipient_user_id,
                Device.revoked_at.is_(None)).all()} if hashes else set()
            devices = [d for d in devices if d.push_token_hash not in ambiguous]
            delivered = set(item.payload.get("deliveredDeviceIds", []))
            delivered_hashes = {d.push_token_hash for d in devices if str(d.id) in delivered}
            distinct = {}
            for device in devices:
                if str(device.id) not in delivered and device.push_token_hash not in delivered_hashes:
                    distinct.setdefault(device.push_token_hash, device)
            devices = list(distinct.values())
            if not devices:
                if delivered:
                    item.sent_at = datetime.now(timezone.utc)
                    item.last_error = None
                    processed_count += 1
                    continue
                raise RuntimeError("No active registered devices for this recipient")

            title = 'MediTwin'
            body = 'Bạn có thông báo mới. Mở ứng dụng để xem chi tiết.'
            data = {'notificationId': str(item.id),
                    'recipientUserId': str(item.recipient_user_id), 'type': 'notification'}

            # 2. Gửi FCM
            failed = 0
            accepted = 0
            for device in devices:
                if not is_authorized(db, item, datetime.now(timezone.utc)):
                    item.attempts = 5
                    item.last_error = 'Cancelled: recipient access changed during delivery'
                    break
                still_active = db.query(Device.id).filter(
                    Device.id == device.id, Device.user_id == item.recipient_user_id,
                    Device.revoked_at.is_(None), Device.push_token_hash == device.push_token_hash).first()
                if not still_active:
                    continue
                result = fcm_client.send_push_notification(
                    device_tokens=[runtime_store.resolve_token(device.push_token_hash)],
                    title=title,
                    body=body,
                    data=data,
                    priority="high",
                )
                if result.get("success_count") == 1 and result.get("failure_count") == 0:
                    delivered.add(str(device.id))
                    item.payload = {**item.payload, "deliveredDeviceIds": sorted(delivered)}
                    accepted += 1
                elif 0 in result.get('invalid_token_indices', []):
                    # Firebase says the installation no longer exists. Remove it
                    # so a reinstall cannot keep retrying an obsolete token forever.
                    device.revoked_at = now_dt
                    device.push_token_hash = None
                else:
                    failed += 1
            if item.attempts >= 5:
                continue
            item.payload = {**item.payload, "deliveredDeviceIds": sorted(delivered)}
            if failed:
                raise RuntimeError(f"FCM rejected {failed} device(s); remaining devices will retry")
            if not accepted and not delivered:
                raise RuntimeError('All registered installations are unavailable')

            # 3. Đánh dấu thành công
            item.sent_at = datetime.now(timezone.utc)
            item.attempts += 1
            item.last_error = None
            processed_count += 1
        except Exception as exc:
            logger.error("Outbox delivery failed id=%s error_type=%s", item.id, type(exc).__name__)
            item.attempts += 1
            item.last_error = ('FCM rejected delivery; retry pending' if isinstance(exc, RuntimeError)
                               else 'Delivery failed; retry pending')
            # Exponential backoff: (2 ^ attempts) * 10 seconds
            backoff_seconds = (2 ** item.attempts) * 10
            base_time = datetime.utcnow() if is_sqlite else datetime.now(timezone.utc)
            item.available_at = base_time + timedelta(seconds=backoff_seconds)

        db.flush()

    db.commit()
    return processed_count
