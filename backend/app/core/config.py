import os
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", case_sensitive=True, extra="ignore")

    PROJECT_NAME: str = "MediTwin Family Medicine Cabinet API"
    VERSION: str = "1.0.0"
    API_V1_STR: str = "/api/v1"
    
    # Backward-compatible runtime connection. Production should set
    # SYSTEM_DATABASE_URL and apply database/ Alembic migrations first.
    DATABASE_URL: str = os.getenv(
        "SYSTEM_DATABASE_URL",
        os.getenv("DATABASE_URL", "sqlite:///./cabinet.db"),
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
