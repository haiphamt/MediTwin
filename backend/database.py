"""
database.py — Kết nối database và tạo bảng

Mặc định dùng SQLite để chạy độc lập (không cần cài PostgreSQL).
Để chuyển sang PostgreSQL: thay DATABASE_URL trong file .env thành
  postgresql://user:password@host:port/dbname
rồi cài psycopg2-binary vào requirements.txt.
"""

import os
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker, DeclarativeBase
from dotenv import load_dotenv

_BACKEND_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(os.path.join(_BACKEND_DIR, ".env"))
load_dotenv(os.path.join(_BACKEND_DIR, "..", ".env"))
load_dotenv()

# File .db nằm trong backend/ — đường dẫn tuyệt đối để tránh nhầm lẫn
_DEFAULT_DB_PATH = os.path.join(_BACKEND_DIR, "clinic_chatbot.db")

# Lấy URL kết nối từ biến môi trường, fallback về SQLite trong thư mục backend/
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{_DEFAULT_DB_PATH}")

# Tạo engine
# check_same_thread=False chỉ cần cho SQLite (cho phép nhiều thread dùng chung connection)
connect_args = {"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {}
engine = create_engine(DATABASE_URL, connect_args=connect_args, echo=False)

# Bật foreign key enforcement cho SQLite (mặc định SQLite tắt)
if DATABASE_URL.startswith("sqlite"):
    @event.listens_for(engine, "connect")
    def set_sqlite_pragma(dbapi_connection, connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

# Session factory — dùng trong dependency injection của FastAPI
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class Base(DeclarativeBase):
    """Base class cho tất cả ORM models."""
    pass


def get_db():
    """
    Dependency injection cho FastAPI.
    Đảm bảo session được đóng đúng cách sau mỗi request.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def init_db():
    """Tạo tất cả bảng nếu chưa tồn tại (dùng khi khởi động server)."""
    # Import models để SQLAlchemy biết các bảng cần tạo
    from models import (  # noqa: F401
        Drug, ActiveIngredient, DrugIngredient,
        Indication, MedicineCabinet, CabinetItem
    )
    Base.metadata.create_all(bind=engine)
    print(f"[DB] Đã khởi tạo database tại: {DATABASE_URL}")
