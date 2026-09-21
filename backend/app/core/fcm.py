from __future__ import annotations

import logging
import os
from pathlib import Path
from typing import Any, Dict, List, Optional

from app.core.config import settings

logger = logging.getLogger(__name__)


class FCMClient:
    """Quản trị gửi thông báo đẩy qua Firebase Cloud Messaging (FCM)."""

    def __init__(self, credentials_path: Optional[str] = None):
        self.credentials_path = credentials_path or settings.FIREBASE_CREDENTIALS_PATH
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
                self._app = firebase_admin.initialize_app(cred)
                self._initialized = True
                logger.info("[FCMClient] Đã khởi tạo Firebase Admin SDK thành công.")
            except Exception as e:
                logger.warning(f"[FCMClient] Không thể khởi tạo Firebase Admin SDK: {e}. Chuyển sang mock mode.")
        else:
            logger.info("[FCMClient] Không tìm thấy credentials file. Chạy ở chế độ FCM Mock Mode (Local/Test).")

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
                message = messaging.MulticastMessage(
                    tokens=device_tokens,
                    notification=messaging.Notification(title=title, body=body),
                    data=string_data,
                    android=messaging.AndroidConfig(
                        priority=priority,
                        notification=messaging.AndroidNotification(
                            channel_id="meditwin_reminders",
                            priority="max",
                            sound="default",
                        ),
                    ),
                )
                response = messaging.send_multicast(message)
                return {
                    "success_count": response.success_count,
                    "failure_count": response.failure_count,
                }
            except Exception as e:
                logger.error(f"[FCMClient] Lỗi khi gửi multicast message: {e}")
                raise

        # Mock Mode
        logger.info(f"[FCMClient MOCK] Gửi Push '{title}' tới {len(device_tokens)} thiết bị: {body}")
        return {"success_count": len(device_tokens), "failure_count": 0}


fcm_client = FCMClient()
