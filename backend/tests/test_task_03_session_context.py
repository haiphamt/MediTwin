import unittest
from unittest.mock import MagicMock
import uuid

from app.core.session_context import (
    set_transaction_context,
    system_session_scope,
    get_db_with_context,
)


class TestTask03SessionContext(unittest.TestCase):
    """Kiểm thử Session Context Manager (TASK-BE-03)."""

    def test_system_session_scope_lifecycle(self):
        with system_session_scope(actor_user_id=str(uuid.uuid4()), role="worker") as session:
            self.assertIsNotNone(session)

    def test_set_transaction_context_on_mocked_postgres(self):
        mock_session = MagicMock()
        user_id = str(uuid.uuid4())
        device_id = str(uuid.uuid4())
        request_id = "req-12345"

        # Tạm thời đổi settings DATABASE_URL sang postgresql giả định để test logic câu lệnh SQL
        import app.core.session_context as sc
        original_db_url = sc.settings.DATABASE_URL
        sc.settings.DATABASE_URL = "postgresql+psycopg://user:pass@localhost:5432/db"
        
        try:
            # 1. Test HTTP App role
            set_transaction_context(
                session=mock_session,
                user_id=user_id,
                device_id=device_id,
                request_id=request_id,
                role="app",
            )
            # Kiểm tra các execute được gọi
            calls = [str(c[0][0]) for c in mock_session.execute.call_args_list]
            self.assertTrue(any("app.user_id" in c for c in calls))
            self.assertTrue(any("app.device_id" in c for c in calls))
            self.assertTrue(any("app.request_id" in c for c in calls))

            # 2. Test Worker role
            mock_session.reset_mock()
            set_transaction_context(
                session=mock_session,
                user_id=user_id,
                device_id=device_id,
                request_id=request_id,
                role="worker",
            )
            worker_calls = [str(c[0][0]) for c in mock_session.execute.call_args_list]
            self.assertTrue(any("SET LOCAL ROLE meditwin_notification_worker" in c for c in worker_calls))
            self.assertTrue(any("app.user_id" in c for c in worker_calls))
        finally:
            sc.settings.DATABASE_URL = original_db_url

    def test_get_db_with_context_extracts_headers(self):
        mock_request = MagicMock()
        mock_request.state = MagicMock(spec=[])  # Không có user_id trên state
        mock_request.headers = {
            "X-User-Id": str(uuid.uuid4()),
            "X-Device-Id": str(uuid.uuid4()),
            "X-Request-Id": "trace-test-99",
        }

        gen = get_db_with_context(mock_request)
        session = next(gen)
        self.assertIsNotNone(session)
        try:
            next(gen)
        except StopIteration:
            pass
