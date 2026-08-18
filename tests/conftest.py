"""
conftest.py — Cấu hình pytest dùng chung cho tất cả test

Tạo database SQLite in-memory cho mỗi test session,
seed dữ liệu mẫu, và cung cấp db session fixture.

CHÚ Ý: pytest.ini đã cấu hình pythonpath = backend,
nên không cần thêm sys.path thủ công ở đây.
"""

import pytest
from datetime import datetime, timezone
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from database import Base
from models import Drug, ActiveIngredient, DrugIngredient, Indication, MedicineCabinet, CabinetItem


# Dùng SQLite in-memory với StaticPool để tránh lỗi threading trong tests
TEST_DATABASE_URL = "sqlite:///:memory:"

engine = create_engine(
    TEST_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,  # StaticPool: dùng chung 1 connection, tránh lỗi thread boundary
)

# Bật foreign key cho SQLite test
@event.listens_for(engine, "connect")
def set_sqlite_pragma(dbapi_connection, connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()

TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


@pytest.fixture(scope="session")
def db_session():
    """
    Tạo database và seed dữ liệu mẫu một lần cho cả test session.
    Trả về session factory để mỗi test tạo session mới.
    """
    # Tạo tất cả bảng
    Base.metadata.create_all(bind=engine)
    
    # Seed dữ liệu mẫu
    session = TestingSessionLocal()
    _seed_test_data(session)
    session.close()
    
    yield TestingSessionLocal
    
    # Cleanup sau khi test xong
    Base.metadata.drop_all(bind=engine)


def _seed_test_data(db):
    """Chèn dữ liệu mẫu vào database test."""
    # Thuốc mẫu
    drugs = [
        Drug(DrugID=1, BrandName="Panadol Extra", DosageForm="Viên nén", Unit="Viên",
             Manufacturer="GlaxoSmithKline"),
        Drug(DrugID=2, BrandName="Amoxil 500", DosageForm="Viên nang", Unit="Viên",
             Manufacturer="GSK"),
        Drug(DrugID=3, BrandName="Redoxon Vitamin C", DosageForm="Viên sủi", Unit="Viên",
             Manufacturer="Bayer"),
        Drug(DrugID=4, BrandName="Losec 20mg", DosageForm="Viên nang", Unit="Viên",
             Manufacturer="AstraZeneca"),
        Drug(DrugID=5, BrandName="Advil 400mg", DosageForm="Viên bao phim", Unit="Viên",
             Manufacturer="Pfizer"),
    ]
    db.add_all(drugs)
    db.flush()

    # Hoạt chất
    ingredients = [
        ActiveIngredient(IngredientID=1, IngredientName="Paracetamol", INNName="Acetaminophen"),
        ActiveIngredient(IngredientID=2, IngredientName="Amoxicillin", INNName="Amoxicillin"),
        ActiveIngredient(IngredientID=3, IngredientName="Vitamin C", INNName="Ascorbic Acid"),
        ActiveIngredient(IngredientID=4, IngredientName="Omeprazole", INNName="Omeprazole"),
        ActiveIngredient(IngredientID=5, IngredientName="Ibuprofen", INNName="Ibuprofen"),
    ]
    db.add_all(ingredients)
    db.flush()

    # Liên kết
    db.add_all([
        DrugIngredient(DrugID=1, IngredientID=1, Strength="500mg"),
        DrugIngredient(DrugID=2, IngredientID=2, Strength="500mg"),
        DrugIngredient(DrugID=3, IngredientID=3, Strength="1000mg"),
        DrugIngredient(DrugID=4, IngredientID=4, Strength="20mg"),
        DrugIngredient(DrugID=5, IngredientID=5, Strength="400mg"),
    ])

    # Công dụng
    db.add_all([
        Indication(DrugID=1, Content="Giảm đau, hạ sốt."),
        Indication(DrugID=1, Content="Hạ sốt do cảm cúm."),
        Indication(DrugID=2, Content="Điều trị nhiễm khuẩn đường hô hấp."),
        Indication(DrugID=3, Content="Bổ sung Vitamin C, tăng đề kháng."),
        Indication(DrugID=4, Content="Điều trị viêm loét dạ dày."),
        Indication(DrugID=5, Content="Giảm đau, kháng viêm, hạ sốt."),
    ])

    # Kho phòng khám
    cabinet = MedicineCabinet(
        CabinetID=1,
        CabinetType="clinic",
        CabinetName="Kho thuốc Phòng Khám Test"
    )
    db.add(cabinet)
    db.flush()

    # Tồn kho — Panadol có 2 lô
    db.add_all([
        CabinetItem(
            CabinetID=1, DrugID=1, DrugName="Panadol Extra",
            LotNumber="PN-LOT-A", Quantity=50, Unit="Viên",
            ExpiryDate=datetime(2025, 6, 30, tzinfo=timezone.utc),  # sắp hết hạn hơn
        ),
        CabinetItem(
            CabinetID=1, DrugID=1, DrugName="Panadol Extra",
            LotNumber="PN-LOT-B", Quantity=200, Unit="Viên",
            ExpiryDate=datetime(2026, 12, 31, tzinfo=timezone.utc),
        ),
        CabinetItem(
            CabinetID=1, DrugID=2, DrugName="Amoxil 500",
            LotNumber="AX-001", Quantity=120, Unit="Viên",
            ExpiryDate=datetime(2026, 3, 15, tzinfo=timezone.utc),
        ),
        CabinetItem(
            CabinetID=1, DrugID=3, DrugName="Redoxon Vitamin C",
            LotNumber="RX-2024", Quantity=60, Unit="Viên",
            ExpiryDate=datetime(2027, 1, 1, tzinfo=timezone.utc),
        ),
        CabinetItem(
            CabinetID=1, DrugID=5, DrugName="Advil 400mg",
            LotNumber="AD-099", Quantity=80, Unit="Viên",
            ExpiryDate=datetime(2025, 9, 30, tzinfo=timezone.utc),
        ),
        # DrugID=4 (Losec) KHÔNG có tồn kho — test nhánh thiếu dữ liệu
    ])

    db.commit()
