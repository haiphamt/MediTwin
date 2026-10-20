from __future__ import annotations

import logging
from pathlib import Path
from typing import Any, Dict, List, Optional

from app.core.config import settings

logger = logging.getLogger(__name__)


class FCMClient:
    """Quản trị gửi thông báo đẩy qua Firebase Cloud Messaging (FCM)."""

    def __init__(self, credentials_path: Optional[str] = None):
        self.credentials_path = credentials_path or settings.FIREBASE_CREDENTIALS_PATH
        if not Path(self.credentials_path).is_absolute():
            self.credentials_path = str(Path(__file__).resolve().parents[2] / self.credentials_path)
        self._initialized = False
        self._app = None
        self._init_firebase()

    def _init_firebase(self) -> None:
        """Khởi tạo Firebase Admin SDK nếu có tệp credentials."""
        if Path(self.credentials_path).is_file():
            try:
                import firebase_admin
                from firebase_admin import credentials
                cred = credentials.Certificate(self.credentials_path)
                try:
                    self._app = firebase_admin.get_app()
                except ValueError:
                    self._app = firebase_admin.initialize_app(cred)
                self._initialized = True
                logger.info("[FCMClient] Đã khởi tạo Firebase Admin SDK thành công.")
            except Exception as e:
                logger.error("[FCMClient] Không thể khởi tạo Firebase Admin SDK: %s", type(e).__name__)
        else:
            logger.warning("[FCMClient] Chưa cấu hình Firebase. Thông báo sẽ giữ trạng thái chưa gửi.")

    def send_push_notification(
        self,
        device_tokens: List[str],
        title: str,
        body: str,
        data: Optional[Dict[str, Any]] = None,
        priority: str = "high",
    ) -> Dict[str, int]:
        """Gửi Push Notification đến danh sách thiết bị."""
        if not device_tokens:
            return {"success_count": 0, "failure_count": 0}

        if self._initialized:
            try:
                from firebase_admin import messaging
                string_data = {k: str(v) for k, v in (data or {}).items()}
                string_data.update({'title': title, 'body': body})
                message = messaging.MulticastMessage(
                    tokens=device_tokens,
                    # Data-only lets the app verify the current recipient even
                    # when Android wakes a background isolate after logout.
                    data=string_data,
                    android=messaging.AndroidConfig(
                        priority=priority,
                    ),
                    apns=messaging.APNSConfig(
                        headers={"apns-priority": "10"},
                        payload=messaging.APNSPayload(messaging.Aps(content_available=True)),
                    ),
                )
                response = messaging.send_each_for_multicast(message, app=self._app)
                invalid = [i for i, result in enumerate(response.responses)
                           if isinstance(result.exception, (messaging.UnregisteredError, messaging.SenderIdMismatchError))]
                return {
                    "success_count": response.success_count,
                    "failure_count": response.failure_count,
                    "invalid_token_indices": invalid,
                }
            except Exception as e:
                logger.error(f"[FCMClient] Lỗi khi gửi multicast message: {e}")
                raise

        raise RuntimeError("Firebase is not configured; no notification was sent")


fcm_client = FCMClient()
