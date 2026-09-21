import os
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

_BACKEND_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=_BACKEND_DIR / ".env",
        case_sensitive=True,
        extra="ignore",
    )

    PROJECT_NAME: str = "MediTwin Family Medicine Cabinet API"
    VERSION: str = "1.0.0"
    API_V1_STR: str = "/api/v1"
    GEMINI_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-3.1-flash-lite"
    CHAT_LOG_PATH: str = str(_BACKEND_DIR / "chat_log.jsonl")
    
    # Database connections
    SYSTEM_DATABASE_URL: str = os.getenv(
        "SYSTEM_DATABASE_URL",
        os.getenv("DATABASE_URL", f"sqlite:///{_BACKEND_DIR / 'cabinet.db'}"),
    )
    DATABASE_URL: str = SYSTEM_DATABASE_URL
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
    CAREGIVER_ALERT_COOLDOWN_SECONDS: int = 14400  # 4 hours (BR-ALT-002)
    DRUG_CACHE_TTL_SECONDS: int = 86400  # 24 hours
    SECONDARY_REMINDER_DELAY_MINUTES: int = 20  # BR-REM-002
    SECONDARY_REMINDER_MAX_ATTEMPTS: int = 3
    LOW_STOCK_MIN_QUANTITY: int = 3  # BR-MED-003
    LOW_STOCK_MIN_DAYS: int = 2
    EXPIRING_SOON_DAYS: int = 30

settings = Settings()
