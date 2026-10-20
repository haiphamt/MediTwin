import uuid
from datetime import datetime
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base, get_db
from tests.prototype_app import app
from app.modules.inventory.models import Cabinet, StockLot
from app.modules.sync.models import ChangeFeed

from sqlalchemy.pool import StaticPool

@pytest.fixture
def client_with_db():
    engine = create_engine(
        "sqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)
    Session = sessionmaker(bind=engine)

    def override_get_db():
        session = Session()
        try:
            yield session
        finally:
            session.close()

    app.dependency_overrides[get_db] = override_get_db
    client = TestClient(app)
    yield client, Session
    app.dependency_overrides.clear()

def test_api_contract_response_envelope_and_camelcase(client_with_db):
    client, Session = client_with_db

    # 1. Test POST /api/v1/cabinets
    create_payload = {
        "name": "Tủ thuốc phòng khách",
        "cabinetType": "personal",
    }
    res = client.post("/api/v1/cabinets", json=create_payload)
    assert res.status_code == 201
    body = res.json()

    # Verify standard JSON envelope
    assert "success" in body
    assert body["success"] is True
    assert "data" in body
    assert "meta" in body
    assert "timestamp" in body["meta"]

    # Verify camelCase keys
    data = body["data"]
    assert "cabinetID" in data
    assert "cabinetType" in data
    assert "rowVersion" in data
    cabinet_id = data["cabinetID"]

    # 2. Test GET /api/v1/cabinets
    res_list = client.get("/api/v1/cabinets")
    assert res_list.status_code == 200
    list_body = res_list.json()
    assert list_body["success"] is True
    assert isinstance(list_body["data"], list)
    assert len(list_body["data"]) == 1
    assert list_body["data"][0]["cabinetID"] == cabinet_id

    # 3. Test POST /api/v1/cabinets/{id}/stock-lots
    lot_payload = {
        "drugNameSnapshot": "Panadol Extra",
        "initialQuantity": 20.0,
        "unit": "viên",
        "lowStockThreshold": 5.0,
        "storageLocation": "Ngăn trên",
    }
    res_lot = client.post(f"/api/v1/cabinets/{cabinet_id}/stock-lots", json=lot_payload)
    assert res_lot.status_code == 201
    lot_body = res_lot.json()
    assert lot_body["success"] is True
    lot_id = lot_body["data"]["lotID"]
    assert lot_body["data"]["quantity"] == 20.0

    # 4. Test GET /api/v1/cabinets/{id}/stock-lots
    res_lots = client.get(f"/api/v1/cabinets/{cabinet_id}/stock-lots")
    assert res_lots.status_code == 200
    lots_body = res_lots.json()
    assert lots_body["success"] is True
    assert len(lots_body["data"]) == 1
    lot_item = lots_body["data"][0]
    assert lot_item["lotID"] == lot_id
    assert lot_item["currentStock"] == 20.0
    assert "isLowStock" in lot_item

    # 5. Test PATCH /api/v1/stock-lots/{id}/stepper
    stepper_payload = {
        "targetQuantity": 15.0,
        "actorUserId": str(uuid.uuid4()),
        "deviceId": str(uuid.uuid4()),
        "mutationId": str(uuid.uuid4()),
        "reason": "manual_adjustment",
    }
    res_step = client.patch(f"/api/v1/stock-lots/{lot_id}/stepper", json=stepper_payload)
    assert res_step.status_code == 200
    step_body = res_step.json()
    assert step_body["success"] is True
    assert step_body["data"]["newQuantity"] == 15.0
    assert step_body["data"]["quantityDelta"] == -5.0

    # 6. Test GET /api/v1/sync/pull with monotonic sequence cursor
    res_pull = client.get("/api/v1/sync/pull?cursor=0&limit=10")
    assert res_pull.status_code == 200
    pull_body = res_pull.json()
    assert pull_body["success"] is True
    assert "cursor" in pull_body["meta"]
    assert "hasMore" in pull_body["meta"]
