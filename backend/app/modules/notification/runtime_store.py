"""Encrypted FCM tokens and opt-ins in Redis, without changing schema v0.1."""
import hashlib
import json
import os
from pathlib import Path

from cryptography.fernet import Fernet
from filelock import FileLock
from redis import Redis

from app.core.config import settings


class NotificationRuntimeStore:
    def __init__(self):
        self.redis = Redis.from_url(settings.REDIS_URL, decode_responses=True,
                                    socket_connect_timeout=2, socket_timeout=2)

    def _cipher(self):
        if not settings.PUSH_TOKEN_ENCRYPTION_KEY:
            raise RuntimeError("PUSH_TOKEN_ENCRYPTION_KEY is required")
        return Fernet(settings.PUSH_TOKEN_ENCRYPTION_KEY.encode())

    def _file_access(self, key, value=None):
        """Local single-host fallback; encrypt the entire vault and lock across workers."""
        path = Path(settings.PUSH_TOKEN_STORE_PATH)
        if not path.is_absolute():
            path = Path(__file__).resolve().parents[3] / path
        path.parent.mkdir(parents=True, exist_ok=True)
        with FileLock(str(path) + ".lock", timeout=5):
            data = json.loads(self._cipher().decrypt(path.read_bytes())) if path.exists() else {}
            if value is None:
                return data.get(key)
            data[key] = value
            temporary = path.with_suffix(path.suffix + ".tmp")
            try:
                temporary.write_bytes(self._cipher().encrypt(json.dumps(data).encode()))
                os.replace(temporary, path)
            finally:
                temporary.unlink(missing_ok=True)

    def _get(self, key):
        if settings.PUSH_TOKEN_STORE == "file":
            return self._file_access(key)
        return self.redis.get(key)

    def _set(self, key, value):
        if settings.PUSH_TOKEN_STORE == "file":
            self._file_access(key, value)
        else:
            self.redis.set(key, value)

    def save_token(self, token):
        digest = hashlib.sha256(token.encode()).hexdigest()
        self._set(f"push:token:{digest}", self._cipher().encrypt(token.encode()).decode())
        return digest

    def resolve_token(self, digest):
        encrypted = self._get(f"push:token:{digest}")
        if not encrypted:
            raise RuntimeError("Registered push token is unavailable; device must register again")
        return self._cipher().decrypt(encrypted.encode()).decode()

    def reminders_enabled(self, user_id, profile_id):
        try:
            return self._get(f"push:optin:{user_id}:{profile_id}") == "1"
        except Exception:
            return False  # BR-ALT-003 defaults OFF; never guess a consent.

    def set_reminders_enabled(self, user_id, profile_id, enabled):
        self._set(f"push:optin:{user_id}:{profile_id}", "1" if enabled else "0")


runtime_store = NotificationRuntimeStore()
