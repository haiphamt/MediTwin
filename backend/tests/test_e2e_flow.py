import uuid
from datetime import datetime, date, timedelta
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base, get_db
from tests.prototype_app import app
from app.modules.identity.models import User
from app.modules.identity.models import Device
from app.core.fcm import fcm_client
from unittest.mock import patch
from app.modules.health.models import Profile
from app.modules.medication.models import ScheduleRule, DoseOccurrence
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.notification.models import NotificationOutbox
from app.workers.outbox_consumer import process_outbox_batch, enqueue_notification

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

def test_full_e2e_backend_lifecycle(client_with_db):
    client, Session = client_with_db
    session = Session()

    # Step 1: Create User & Patient Profile
    user_id = str(uuid.uuid4())
    prof_id = str(uuid.uuid4())
    user = User(id=user_id, email="e2e_patient@meditwin.vn", display_name="E2E Patient")
    profile = Profile(id=prof_id, owner_user_id=user_id, display_name="E2E Patient")
    session.add_all([user, profile])
    session.commit()

    # Step 2: Create Cabinet via API
    cab_res = client.post("/api/v1/cabinets", json={
        "name": "Tủ thuốc Gia đình E2E",
        "cabinetType": "family",
        "profileID": prof_id,
    })
    assert cab_res.status_code == 201
    cab_id = cab_res.json()["data"]["cabinetID"]

    # Step 3: Add Stock Lot with 30 pills
    lot_res = client.post(f"/api/v1/cabinets/{cab_id}/stock-lots", json={
        "drugNameSnapshot": "Amoxicillin 500mg",
        "initialQuantity": 30.0,
        "unit": "viên",
        "lowStockThreshold": 5.0,
    })
    assert lot_res.status_code == 201
    lot_id = lot_res.json()["data"]["lotID"]

    # Step 4: Adjust Stock via Stepper (User consumes 2 pills manually -> 28)
    step_res = client.patch(f"/api/v1/stock-lots/{lot_id}/stepper", json={
        "targetQuantity": 28.0,
        "actorUserId": user_id,
        "deviceId": "e2e-device-01",
        "mutationId": "e2e-mut-001",
        "reason": "manual_adjustment",
    })
    assert step_res.status_code == 200
    assert step_res.json()["data"]["newQuantity"] == 28.0

    # Step 5: Schedule medication & generate Dose Occurrence
    rule_id = str(uuid.uuid4())
    rule = ScheduleRule(
        id=rule_id,
        profile_id=prof_id,
        drug_name_snapshot="Amoxicillin 500mg",
        dose_amount=1.0,
        dose_unit="viên",
        recurrence_type="daily",
        start_date=date.today(),
    )
    occ_id = str(uuid.uuid4())
    occ = DoseOccurrence(
        id=occ_id,
        profile_id=prof_id,
        schedule_id=rule_id,
        scheduled_for=datetime.utcnow() - timedelta(minutes=5),
        status="scheduled",
    )
    session.add_all([rule, occ])
    session.commit()

    # Step 6: Record Medication Intake via API
    intake_res = client.post("/api/v1/medications/intake", json={
        "profileId": prof_id,
        "occurrenceId": occ_id,
        "actorUserId": user_id,
        "deviceId": "e2e-device-01",
        "mutationId": "e2e-mut-002",
        "stockLotId": lot_id,
    })
    assert intake_res.status_code == 200
    intake_data = intake_res.json()["data"]
    assert intake_data["status"] == "taken"

    # Verify dose status updated in DB
    session.refresh(occ)
    assert occ.status == "taken"

    # Step 7: Push Sync Batch via API (Idempotent + OCC)
    batch_payload = {
        "deviceId": "e2e-device-01",
        "actorUserId": user_id,
        "mutations": [
            {
                "mutationId": "e2e-mut-sync-001",
                "entityType": "inventory.cabinets",
                "entityId": cab_id,
                "operation": "update",
                "baseVersion": 1,
                "patch": {"name": "Tủ thuốc Gia đình E2E (Renamed)"},
            }
        ]
    }
    sync_res = client.post("/api/v1/sync/batch", json=batch_payload)
    assert sync_res.status_code == 200
    assert sync_res.json()["data"][0]["status"] == "applied"

    # Step 8: Monotonic Pull Sync via API using server_seq cursor
    pull_res = client.get("/api/v1/sync/pull?cursor=0&limit=50")
    assert pull_res.status_code == 200
    assert pull_res.json()["success"] is True

    # Step 9: Notification Outbox Consumer delivery verification
    enqueue_notification(
        db=session,
        recipient_user_id=user_id,
        profile_id=prof_id,
        notification_type="schedule_reminder",
        deduplication_key=f"e2e-notif-{occ_id}",
        payload={"title": "Đến giờ uống thuốc", "body": "Amoxicillin 500mg"},
    )
    session.add(Device(user_id=user_id, platform="android", push_token_hash="e2e-token-hash"))
    session.commit()
    with patch("app.workers.outbox_consumer.runtime_store.resolve_token", return_value="e2e-token"), patch.object(
        fcm_client, "send_push_notification", return_value={"success_count": 1, "failure_count": 0}
    ):
        sent_count = process_outbox_batch(session, batch_size=10)
    assert sent_count == 1

    session.close()
