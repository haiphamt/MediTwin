import pytest
from datetime import date, timedelta
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from sqlalchemy.pool import StaticPool
from app.main import app
from app.core.database import Base, get_db

# Use in-memory SQLite for testing
SQLALCHEMY_DATABASE_URL = "sqlite:///:memory:"
engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False}, poolclass=StaticPool)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def override_get_db():
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()


app.dependency_overrides[get_db] = override_get_db

client = TestClient(app)


@pytest.fixture(autouse=True)
def setup_db():
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


def test_create_cabinet():
    response = client.post("/api/v1/cabinets", json={
        "cabinet_type": "PERSONAL",
        "cabinet_name": "Tủ thuốc Cá Nhân Tiền Lê",
        "owner_user_id": "user-001"
    })
    assert response.status_code == 201
    data = response.json()
    assert data["cabinet_name"] == "Tủ thuốc Cá Nhân Tiền Lê"
    assert "cabinet_id" in data


def test_add_and_get_cabinet_item():
    # 1. Create Cabinet
    cab_res = client.post("/api/v1/cabinets", json={
        "cabinet_type": "FAMILY",
        "cabinet_name": "Tủ thuốc Gia Đình",
        "owner_family_id": "fam-001"
    })
    cab_id = cab_res.json()["cabinet_id"]

    # 2. Add Item
    item_res = client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Panadol Extra 500mg",
        "type": "OTC",
        "quantity": 10,
        "unit": "viên",
        "dosage": "500mg",
        "shape": "pill",
        "color_hex": "#5B8DEF",
        "min_quantity_warning": 3,
        "expiry_date": (date.today() + timedelta(days=60)).isoformat()
    })
    assert item_res.status_code == 201
    item_data = item_res.json()
    assert item_data["drug_name"] == "Panadol Extra 500mg"
    assert item_data["quantity"] == 10

    # 3. List items
    list_res = client.get(f"/api/v1/cabinets/{cab_id}/items")
    assert list_res.status_code == 200
    assert len(list_res.json()) == 1


def test_stepper_quantity_adjustment():
    # Setup cabinet & item
    cab_res = client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
    cab_id = cab_res.json()["cabinet_id"]
    item_res = client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Efferalgan 500mg",
        "quantity": 5
    })
    item_id = item_res.json()["cabinet_item_id"]

    # Test Stepper +1
    plus_res = client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": 1})
    assert plus_res.status_code == 200
    assert plus_res.json()["quantity"] == 6

    # Test Bottom Sheet +10
    plus10_res = client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": 10})
    assert plus10_res.status_code == 200
    assert plus10_res.json()["quantity"] == 16

    # Test Stepper -1
    minus_res = client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": -1})
    assert minus_res.status_code == 200
    assert minus_res.json()["quantity"] == 15

    # Test error when quantity drops below 0
    err_res = client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": -100})
    assert err_res.status_code == 400


def test_auto_deduct_on_intake():
    cab_res = client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
    cab_id = cab_res.json()["cabinet_id"]
    item_res = client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Vitamin C 1000mg",
        "quantity": 20
    })
    item_id = item_res.json()["cabinet_item_id"]

    # Deduct 2 tablets
    deduct_res = client.post(f"/api/v1/cabinets/items/{item_id}/auto-deduct", json={
        "dose_amount": 2,
        "notes": "Đã uống 2 viên lúc 08:00 sáng"
    })
    assert deduct_res.status_code == 200
    assert deduct_res.json()["quantity"] == 18

    # Check transactions
    tx_res = client.get(f"/api/v1/cabinets/items/{item_id}/transactions")
    assert tx_res.status_code == 200
    assert len(tx_res.json()) >= 2  # Creation + Deduct


def test_import_prescription():
    cab_res = client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
    cab_id = cab_res.json()["cabinet_id"]

    import_res = client.post("/api/v1/cabinets/import-prescription", json={
        "prescription_id": "presc-999",
        "cabinet_id": cab_id,
        "items": [
            {"drug_name": "Amoxicillin 500mg", "quantity": 14, "unit": "viên", "dosage": "500mg"},
            {"drug_name": "Paracetamol 500mg", "quantity": 10, "unit": "viên", "dosage": "500mg"}
        ]
    })
    assert import_res.status_code == 201
    assert len(import_res.json()) == 2


def test_cabinet_alerts():
    cab_res = client.post("/api/v1/cabinets", json={"cabinet_name": "Alerts Cabinet"})
    cab_id = cab_res.json()["cabinet_id"]

    # 1. Low stock item
    client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Low Stock Med",
        "quantity": 2,
        "min_quantity_warning": 5
    })

    # 2. Expired item
    client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Expired Med",
        "quantity": 10,
        "expiry_date": (date.today() - timedelta(days=10)).isoformat()
    })

    # 3. Expiring soon item
    client.post(f"/api/v1/cabinets/{cab_id}/items", json={
        "drug_name": "Expiring Soon Med",
        "quantity": 10,
        "expiry_date": (date.today() + timedelta(days=10)).isoformat()
    })

    alerts_res = client.get(f"/api/v1/cabinets/{cab_id}/alerts")
    assert alerts_res.status_code == 200
    data = alerts_res.json()
    assert len(data["low_stock_items"]) == 1
    assert len(data["expired_items"]) == 1
    assert len(data["expiring_soon_items"]) == 1
