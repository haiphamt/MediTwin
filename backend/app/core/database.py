from sqlalchemy import create_engine, event, String
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import declarative_base, sessionmaker
from app.core.config import settings

# SQLite require check_same_thread=False
connect_args = {"check_same_thread": False, "timeout": 30} if "sqlite" in settings.DATABASE_URL else {}

engine = create_engine(
    settings.DATABASE_URL,
    connect_args=connect_args,
    pool_pre_ping=True,
    pool_recycle=1800,
    echo=False
)

if engine.dialect.name == "sqlite":
    @event.listens_for(engine, "connect")
    def enable_foreign_keys(connection, _):
        connection.execute("PRAGMA foreign_keys=ON")

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()


def uuid_type():
    """Match existing PostgreSQL uuid columns while preserving SQLite text IDs."""
    return String(36).with_variant(UUID(as_uuid=False), 'postgresql')


def table_schema_args(schema_name: str, *args, **kwargs):
    """Trả về __table_args__ với schema trên PostgreSQL, hoặc bỏ qua schema trên SQLite."""
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
    if not is_sqlite:
        kwargs["schema"] = schema_name
    if args and kwargs:
        return (*args, kwargs)
    if args:
        return args
    return kwargs if kwargs else None


def fk_ref(target: str) -> str:
    """Trả về target có schema trên PostgreSQL ('identity.users.id'), hoặc bỏ schema trên SQLite ('users.id')."""
    if "sqlite" in settings.DATABASE_URL.lower():
        parts = target.split(".")
        if len(parts) == 3:
            return f"{parts[1]}.{parts[2]}"
    return target


def get_db():
    """Dependency cung cấp Session SQLAlchemy cho FastAPI endpoints."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

