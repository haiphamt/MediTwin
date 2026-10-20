import pytest
import uuid
from datetime import datetime, date, time, timedelta
from zoneinfo import ZoneInfo
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from tests.prototype_app import app
from app.modules.medication.models import ScheduleRule, ScheduleTime, DoseOccurrence
from app.modules.medication.schedule_service import (
    create_schedule_service,
    expand_occurrences_for_rule,
    get_today_schedule_service,
    VIETNAM_TZ,
)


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


def test_create_schedule_service_unit(client_with_db):
    client, Session = client_with_db
    db = Session()
    prof_id = str(uuid.uuid4())
    today = datetime.now(VIETNAM_TZ).date()

    result = create_schedule_service(
        db=db,
        profile_id=prof_id,
        drug_name="Paracetamol 500mg",
        dosage_amount=1.0,
        dosage_unit="viên",
        time_slots=[{"time": "08:00", "label": "Sáng"}, {"time": "20:00", "label": "Tối"}],
        frequency_type="daily",
        meal_relation="after_meal",
        start_date=today,
    )

    assert "scheduleId" in result
    assert result["profileId"] == prof_id
    assert result["drugName"] == "Paracetamol 500mg"
    assert len(result["timeSlotIds"]) == 2
    assert result["occurrencesGenerated"] >= 14

    # Check that calling expand_occurrences_for_rule again is idempotent (does not duplicate)
    rule = db.query(ScheduleRule).filter(ScheduleRule.id == result["scheduleId"]).first()
    expanded_again = expand_occurrences_for_rule(db, rule, start_from=today, days=7)
    assert len(expanded_again) == 0  # 0 newly created because of deterministic duplicate check

    db.close()


def test_create_schedule_api_endpoint(client_with_db):
    client, Session = client_with_db
    prof_id = f"prof_{uuid.uuid4().hex[:8]}"

    payload = {
        "profileID": prof_id,
        "drugName": "Amoxicillin 500mg",
        "dosageAmount": 2.0,
        "dosageUnit": "viên",
        "frequencyType": "daily",
        "mealRelation": "after_meal",
        "timeSlots": [
            {"time": "08:00", "label": "Sáng"},
            {"time": "12:30", "label": "Trưa"},
            {"time": "20:00", "label": "Tối"}
        ]
    }

    res = client.post("/api/v1/schedules", json=payload)
    assert res.status_code == 201
    body = res.json()
    assert body["success"] is True
    data = body["data"]
    assert "scheduleId" in data
    assert data["profileId"] == prof_id
    assert len(data["timeSlotIds"]) == 3
    assert data["occurrencesGenerated"] >= 21  # 3 per day for 7+ days


def test_get_today_schedule_api_endpoint(client_with_db):
    client, Session = client_with_db
    db = Session()
    prof_id = f"prof_{uuid.uuid4().hex[:8]}"
    today = datetime.now(VIETNAM_TZ).date()

    # Create schedule via service
    result = create_schedule_service(
        db=db,
        profile_id=prof_id,
        drug_name="Vitamin C 1000mg",
        dosage_amount=1.0,
        dosage_unit="viên",
        time_slots=[{"time": "09:00", "label": "Sáng"}, {"time": "15:00", "label": "Chiều"}],
        frequency_type="daily",
        start_date=today,
    )
    db.close()

    res = client.get(f"/api/v1/schedules/today?profileID={prof_id}")
    assert res.status_code == 200
    body = res.json()
    assert body["success"] is True
    items = body["data"]
    assert len(items) == 2

    # Check camelCase contract conformance
    item1 = items[0]
    assert "occurrenceId" in item1
    assert "scheduleId" in item1
    assert item1["drugName"] == "Vitamin C 1000mg"
    assert "1 viên" in item1["dosage"]
    assert item1["scheduledTime"] == "09:00"
    assert item1["status"] == "scheduled"
    assert item1["intakeTime"] is None
