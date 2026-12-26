import os
from pathlib import Path
from typing import Literal

from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import Field, model_validator

_BACKEND_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=_BACKEND_DIR / ".env",
        case_sensitive=True,
        extra="ignore",
        hide_input_in_errors=True,
    )

    PROJECT_NAME: str = "MediTwin Family Medicine Cabinet API"
    VERSION: str = "1.0.0"
    APP_ENV: Literal['development', 'test', 'staging', 'production'] = 'development'
    SERVICE_ROLE: Literal['api', 'worker'] = 'api'
    ENABLE_LEGACY_API: bool = False
    API_V1_STR: str = "/api/v1"
    GEMINI_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-3.1-flash-lite"
    GEMINI_WEB_SEARCH_ENABLED: bool = True
    GEMINI_AI_FALLBACK_ENABLED: bool = True
    DRUG_RELEASE_ID: str = ""
    # DrugDB (PostgreSQL, chỉ đọc): nguồn tên/thành phần/công dụng/liều dùng cho chatbot.
    DRUGDB_URL: str = "postgresql+psycopg://postgres:postgres@localhost:5432/DrugDB"
    CHAT_LOG_PATH: str = str(_BACKEND_DIR / "chat_log.jsonl")
    COMMUNITY_ALLOW_DEV_IDENTITY: bool = False
    COMMUNITY_EVIDENCE_DIR: str = str(_BACKEND_DIR / ".runtime" / "verifications")
    COMMUNITY_BLOCKED_TERMS: str = "địt mẹ,đụ má,con cặc"
    # Set JWT_SECRET from a secret manager in production, or explicitly run
    # `python -m app.modules.auth.cli init-secret` for a persistent local key.
    JWT_SECRET: str = ""
    JWT_SECRET_FILE: str = str(_BACKEND_DIR / ".env.jwt-key")
    JWT_ISSUER: str = "meditwin"
    JWT_ACCESS_MINUTES: int = Field(default=15, ge=1, le=1440)
    AUTH_REFRESH_DAYS: int = Field(default=30, ge=1, le=365)
    # PostgreSQL: a dedicated server-only login granted meditwin_system_auth.
    AUTH_DATABASE_URL: str = ""
    WORKER_DATABASE_URL: str = ""
    
    # Database connections
    SYSTEM_DATABASE_URL: str = f"sqlite:///{_BACKEND_DIR / 'cabinet.db'}"
    DATABASE_URL: str = f"sqlite:///{_BACKEND_DIR / 'cabinet.db'}"
    DRUG_DATABASE_URL: str = os.getenv(
        "DRUG_DATABASE_URL",
        "postgresql+psycopg://meditwin:meditwin_dev@localhost:55433/meditwin_drug",
    )
    REDIS_URL: str = os.getenv("REDIS_URL", "redis://localhost:6379/0")
    FIREBASE_CREDENTIALS_PATH: str = os.getenv(
        "FIREBASE_CREDENTIALS_PATH",
        str(_BACKEND_DIR / "secrets" / "firebase-credentials.json"),
    )
    
    # Flags & Timers
    PUSH_TOKEN_ENCRYPTION_KEY: str = ""
    PUSH_TOKEN_STORE: str = "redis"
    PUSH_TOKEN_STORE_PATH: str = str(_BACKEND_DIR / "secrets" / "push-runtime.bin")
    CAREGIVER_ALERT_COOLDOWN_SECONDS: int = 14400  # 4 hours (BR-ALT-002)
    DRUG_CACHE_TTL_SECONDS: int = 86400  # 24 hours
    SECONDARY_REMINDER_DELAY_MINUTES: int = 20  # BR-REM-002
    SECONDARY_REMINDER_MAX_ATTEMPTS: int = 3
    LOW_STOCK_MIN_QUANTITY: int = 3  # BR-MED-003
    LOW_STOCK_MIN_DAYS: int = 2
    EXPIRING_SOON_DAYS: int = 30

    @model_validator(mode="after")
    def canonical_database_url(self):
        # Resolve aliases after BaseSettings has loaded both environment and .env.
        supplied = [getattr(self, name) for name in ("DATABASE_URL", "SYSTEM_DATABASE_URL")
                    if name in self.model_fields_set and getattr(self, name)]
        if len(set(supplied)) > 1:
            raise ValueError("DATABASE_URL và SYSTEM_DATABASE_URL phải cùng trỏ tới một database.")
        selected = supplied[0] if supplied else f"sqlite:///{_BACKEND_DIR / 'cabinet.db'}"
        self.DATABASE_URL = self.SYSTEM_DATABASE_URL = selected
        return self

settings = Settings()
