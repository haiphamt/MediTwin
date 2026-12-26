import unittest
from datetime import datetime, timezone, timedelta
from unittest.mock import MagicMock, patch
import uuid

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.core.fcm import fcm_client
from app.modules.identity.models import User, Device
from app.modules.notification.models import NotificationOutbox
from app.workers.outbox_consumer import enqueue_notification, process_outbox_batch


class TestTask07OutboxConsumer(unittest.TestCase):
    """Kiểm thử Notification Outbox Consumer (TASK-BE-07)."""

    def setUp(self):
        self.token_patch = patch("app.workers.outbox_consumer.runtime_store.resolve_token", return_value="sample_fcm_token_12345")
        self.token_patch.start()
        self.engine = create_engine("sqlite:///:memory:")
        Base.metadata.create_all(self.engine)
        self.Session = sessionmaker(bind=self.engine)
        self.db = self.Session()

        # Tạo user & device
        self.user_id = str(uuid.uuid4())
        self.user = User(id=self.user_id, email="patient@meditwin.vn", display_name="Test User")
        self.db.add(self.user)

        self.device = Device(
            id=str(uuid.uuid4()),
            user_id=self.user_id,
            platform="android",
            push_token_hash="sample_fcm_token_12345",
        )
        self.db.add(self.device)
        self.db.commit()

    def tearDown(self):
        self.token_patch.stop()
        self.db.close()
        Base.metadata.drop_all(self.engine)

    def test_enqueue_notification_deduplication(self):
        key = "dose_reminder:occ_123:attempt_1"
        item1 = enqueue_notification(
            db=self.db,
            recipient_user_id=self.user_id,
            notification_type="secondary_reminder",
            deduplication_key=key,
            payload={"title": "Đến giờ uống thuốc", "body": "Panadol 1 viên"},
        )
        self.db.commit()
        self.assertIsNotNone(item1.id)

        # Enqueue lại cùng key
        item2 = enqueue_notification(
            db=self.db,
            recipient_user_id=self.user_id,
            notification_type="secondary_reminder",
            deduplication_key=key,
            payload={"title": "Đến giờ uống thuốc", "body": "Panadol 1 viên"},
        )
        self.assertEqual(item1.id, item2.id)

    def test_process_outbox_batch_success(self):
        enqueue_notification(
            db=self.db,
            recipient_user_id=self.user_id,
            notification_type="test_push",
            deduplication_key="test:unique:1",
            payload={"title": "Uống thuốc sáng", "body": "1 viên"},
        )
        self.db.commit()

        with patch.object(fcm_client, "send_push_notification", return_value={"success_count": 1, "failure_count": 0}):
            count = process_outbox_batch(self.db, batch_size=10)
        self.assertEqual(count, 1)

        item = self.db.query(NotificationOutbox).first()
        self.assertIsNotNone(item.sent_at)
        self.assertEqual(item.attempts, 1)
        self.assertIsNone(item.last_error)

    def test_process_outbox_batch_failure_and_backoff(self):
        enqueue_notification(
            db=self.db,
            recipient_user_id=self.user_id,
            notification_type="test_push_fail",
            deduplication_key="test:fail:1",
            payload={"title": "Thử lỗi", "body": "Fail test"},
        )
        self.db.commit()

        # Mock fcm_client ném lỗi mạng
        with patch.object(fcm_client, "send_push_notification", side_effect=RuntimeError("FCM Connection Refused")):
            count = process_outbox_batch(self.db, batch_size=10)
            self.assertEqual(count, 0)

        item = self.db.query(NotificationOutbox).first()
        self.assertIsNone(item.sent_at)
        self.assertEqual(item.attempts, 1)
        self.assertEqual("FCM rejected delivery; retry pending", item.last_error)
        self.assertNotIn("FCM Connection Refused", item.last_error)
        # Backoff: 2^1 * 10 = 20s
        self.assertGreater(item.available_at, datetime.utcnow() + timedelta(seconds=15))
