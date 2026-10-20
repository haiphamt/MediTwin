from types import SimpleNamespace
from uuid import uuid4
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.config import settings
from app.core.database import Base, get_db
from app.main import app
from app.modules.cabinet.models import CabinetItem, MedicineCabinet
from app.modules.chatbot import service
from app.modules.chatbot.repository import LookupResult
from app.modules.identity.models import User
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import authenticated_user


engine = create_engine(
    "sqlite:///:memory:",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


@pytest.fixture(autouse=True)
def setup_db(monkeypatch, tmp_path):
    monkeypatch.setattr(settings, "GEMINI_API_KEY", "")
    monkeypatch.setattr(settings, "CHAT_LOG_PATH", str(tmp_path / "chat.jsonl"))
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="no_published_release"))
    app.dependency_overrides[get_db] = override_get_db
    Base.metadata.create_all(bind=engine)
    db = TestingSessionLocal()
    user_id, profile_id = str(uuid4()), str(uuid4())
    db.add(User(id=user_id, email='chat-qa@example.invalid', display_name='Chat QA'))
    db.add(Profile(id=profile_id, owner_user_id=user_id, display_name='Chat QA'))
    app.dependency_overrides[authenticated_user] = lambda: SimpleNamespace(id=user_id)
    cabinet = MedicineCabinet(cabinet_name="Tủ thuốc cá nhân", profile_id=profile_id)
    db.add(cabinet)
    db.flush()
    db.add(
        CabinetItem(
            cabinet_id=cabinet.cabinet_id,
            profile_id=profile_id,
            drug_id="panadol-500",
            drug_name="Panadol Extra 500mg",
            quantity=10,
        )
    )
    db.commit()
    db.close()
    yield
    app.dependency_overrides.clear()
    Base.metadata.drop_all(bind=engine)


def test_health_is_served_by_meditwin_backend():
    response = TestClient(app).get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "meditwin-backend"}


def test_chat_does_not_use_global_private_cabinet_as_reference():
    response = TestClient(app).post(
        "/api/chat",
        json={
            "message": "Công dụng của Panadol Extra 500mg là gì?",
            "prescription_context": [
                {"drug_name": "Panadol Extra 500mg", "dosage": "500mg"}
            ],
        },
    )
    assert response.status_code == 200
    data = response.json()
    assert data["matched_drug"] is None
    assert data["intent"] == "ai_consult"
    assert data["prescription_mode"] is True
    assert data["database_status"] == "no_published_release"
    assert data["sources"] == []
    assert "chưa" in data["reply"].lower()


def test_empty_message_is_rejected():
    response = TestClient(app).post("/api/chat", json={"message": ""})
    assert response.status_code == 400
    assert response.json()["detail"] == "Tin nhắn không được để trống."


def _seed_cabinets():
    from datetime import date, datetime, timedelta
    from app.modules.inventory.models import StockMovement
    db = TestingSessionLocal()
    user_id = app.dependency_overrides[authenticated_user]().id
    profile = db.query(Profile).filter_by(owner_user_id=user_id).one()
    other_user, other_profile = str(uuid4()), str(uuid4())
    db.add(User(id=other_user, email='stock-other@example.invalid', display_name='Other'))
    db.add(Profile(id=other_profile, owner_user_id=other_user, display_name='Other'))
    mine = MedicineCabinet(cabinet_name="Của tôi", profile_id=profile.id)
    other = MedicineCabinet(cabinet_name="Của người khác", profile_id=other_profile)
    db.add_all([mine, other])
    db.flush()
    today = date.today()
    lots = [
        CabinetItem(cabinet_id=mine.id, profile_id=profile.id, drug_name="Amoxicillin 500mg",
                    expires_on=today - timedelta(days=5)),
        CabinetItem(cabinet_id=mine.id, profile_id=profile.id, drug_name="Amoxicillin 500mg",
                    expires_on=today + timedelta(days=200)),
        CabinetItem(cabinet_id=mine.id, profile_id=profile.id, drug_name="Gone", deleted_at=datetime.now()),
        CabinetItem(cabinet_id=other.id, profile_id=other_profile, drug_name="Secretin",
                    expires_on=today + timedelta(days=90)),
    ]
    db.add_all(lots)
    db.flush()
    for lot, amount in zip(lots, [20, 30, 1, 9]):
        db.add(StockMovement(stock_lot_id=lot.id, profile_id=lot.profile_id,
            movement_type='receive', quantity_delta=amount))
    db.commit()
    db.close()


def _ask(message, user_id):
    return TestClient(app).post("/api/chat", json={"message": message, "user_id": user_id}).json()


def test_expiry_question_reads_users_own_cabinet_all_lots():
    _seed_cabinets()
    data = _ask("Hạn sử dụng của Amoxicillin?", "u1")
    assert data["intent"] == "expiry"
    assert data["database_status"] == "ready"
    assert "20 viên" in data["reply"] and "30 viên" in data["reply"]
    assert "ĐÃ HẾT HẠN" in data["reply"] and "còn hạn" in data["reply"]
    assert data["reply"].index("ĐÃ HẾT HẠN") < data["reply"].index("còn hạn")


def test_expiry_question_never_reads_another_users_cabinet():
    _seed_cabinets()
    assert "Secretin" not in _ask("Hạn sử dụng của Secretin?", "u1")["reply"]
    assert "không tìm thấy" in _ask("Hạn sử dụng của Secretin?", "u1")["reply"]
    assert "không tìm thấy" in _ask("Hạn sử dụng của Gone?", "u1")["reply"]


def test_expiry_question_uses_verified_identity_without_body_user_id():
    _seed_cabinets()
    reply = TestClient(app).post("/api/chat", json={"message": "Hạn sử dụng của Amoxicillin?"}).json()["reply"]
    assert "ĐÃ HẾT HẠN" in reply


def test_clinic_reference_notes_answer_before_gemini(monkeypatch):
    from app.modules.chatbot.reference import DrugReference
    db = TestingSessionLocal()
    db.add(DrugReference(drug_name="Panadol Extra", topic="indication", content="Giảm đau, hạ sốt."))
    db.commit()
    db.close()

    async def forbidden(*_args, **_kwargs):
        raise AssertionError("Gemini must not be called when the reference table covers the topic")
    monkeypatch.setattr(service, "_gemini", forbidden)
    data = TestClient(app).post("/api/chat", json={"message": "Công dụng của Panadol 500mg"}).json()
    assert "Giảm đau, hạ sốt." in data["reply"]
    assert data["matched_drug"] == "Panadol Extra"
    assert data["retrieval_status"] == "answered"
def test_chat_requires_verified_identity():
    app.dependency_overrides.pop(authenticated_user)
    response = TestClient(app).post('/api/chat', json={'message': 'Xin chào'})
    assert response.status_code == 401


def test_revoked_access_does_not_read_personal_cabinet():
    response = TestClient(app).post('/api/chat', json={
        'message': 'Công dụng Panadol Extra 500mg',
        'prescription_context': [{'drug_name': 'Panadol Extra 500mg'}],
        'revoke_prescription_access': True,
    })
    assert response.status_code == 200
    assert response.json()['matched_drug'] is None
    assert response.json()['prescription_mode'] is False


def test_chat_does_not_match_another_patients_medication():
    with TestingSessionLocal() as db:
        other_user, other_profile = str(uuid4()), str(uuid4())
        db.add(User(id=other_user, email='other-chat@example.invalid', display_name='Other'))
        db.add(Profile(id=other_profile, owner_user_id=other_user, display_name='Other'))
        cabinet = MedicineCabinet(cabinet_name='Other cabinet', profile_id=other_profile)
        db.add(cabinet)
        db.flush()
        db.add(CabinetItem(cabinet_id=cabinet.id, profile_id=other_profile, drug_name='Private QA Drug'))
        db.commit()
    response = TestClient(app).post('/api/chat', json={
        'message': 'Công dụng Private QA Drug',
        'prescription_context': [{'drug_name': 'Private QA Drug'}],
    })
    assert response.status_code == 200
    assert response.json()['matched_drug'] is None
