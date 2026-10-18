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
    GEMINI_WEB_SEARCH_ENABLED: bool = True
    GEMINI_AI_FALLBACK_ENABLED: bool = True
    DRUG_RELEASE_ID: str = ""
    CHAT_LOG_PATH: str = str(_BACKEND_DIR / "chat_log.jsonl")
    
    # Backward-compatible runtime connection. Production should set
    # SYSTEM_DATABASE_URL and apply database/ Alembic migrations first.
    DATABASE_URL: str = os.getenv(
        "SYSTEM_DATABASE_URL",
        os.getenv("DATABASE_URL", f"sqlite:///{_BACKEND_DIR / 'cabinet.db'}"),
    )
    DRUG_DATABASE_URL: str = os.getenv(
        "DRUG_DATABASE_URL",
        "postgresql+psycopg://meditwin:meditwin_dev@localhost:55433/meditwin_drug",
    )
    AUTO_CREATE_LEGACY_SCHEMA: bool = os.getenv(
        "AUTO_CREATE_LEGACY_SCHEMA",
        "true" if DATABASE_URL.startswith("sqlite") else "false",
    ).lower() in {"1", "true", "yes"}

settings = Settings()
