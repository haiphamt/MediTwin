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
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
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
            tokens = [d.push_token_hash for d in devices if d.push_token_hash]

            title = item.payload.get("title", "MediTwin Nhắc Nhở")
            body = item.payload.get("body", "Bạn có một thông báo mới về sức khỏe.")
            data = item.payload.get("data", {})

            # 2. Gửi FCM
            if tokens:
                fcm_client.send_push_notification(
                    device_tokens=tokens,
                    title=title,
                    body=body,
                    data=data,
                    priority="high",
                )

            # 3. Đánh dấu thành công
            item.sent_at = datetime.now(timezone.utc)
            item.attempts += 1
            item.last_error = None
            processed_count += 1
        except Exception as exc:
            logger.error(f"[OutboxConsumer] Lỗi gửi thông báo {item.id}: {exc}")
            item.attempts += 1
            item.last_error = str(exc)
            # Exponential backoff: (2 ^ attempts) * 10 seconds
            backoff_seconds = (2 ** item.attempts) * 10
            base_time = datetime.utcnow() if is_sqlite else datetime.now(timezone.utc)
            item.available_at = base_time + timedelta(seconds=backoff_seconds)

        db.flush()

    db.commit()
    return processed_count
