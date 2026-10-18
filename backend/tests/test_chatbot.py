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
    cabinet = MedicineCabinet(cabinet_name="Tủ thuốc cá nhân")
    db.add(cabinet)
    db.flush()
    db.add(
        CabinetItem(
            cabinet_id=cabinet.cabinet_id,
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
    from datetime import date, timedelta
    db = TestingSessionLocal()
    mine = MedicineCabinet(cabinet_name="Của tôi", owner_user_id="u1")
    other = MedicineCabinet(cabinet_name="Của người khác", owner_user_id="u2")
    db.add_all([mine, other])
    db.flush()
    today = date.today()
    db.add_all([
        CabinetItem(cabinet_id=mine.cabinet_id, drug_name="Amoxicillin 500mg", quantity=20,
                    expiry_date=today - timedelta(days=5)),
        CabinetItem(cabinet_id=mine.cabinet_id, drug_name="Amoxicillin 500mg", quantity=30,
                    expiry_date=today + timedelta(days=200)),
        CabinetItem(cabinet_id=mine.cabinet_id, drug_name="Gone", quantity=1, is_deleted=True),
        CabinetItem(cabinet_id=other.cabinet_id, drug_name="Secretin", quantity=9,
                    expiry_date=today + timedelta(days=90)),
    ])
    db.commit()
    db.close()


def _ask(message, user_id):
    return TestClient(app).post("/api/chat", json={"message": message, "user_id": user_id}).json()


def test_expiry_question_reads_users_own_cabinet_all_lots():
    _seed_cabinets()
    data = _ask("Hạn sử dụng của Amoxicillin?", "u1")
    assert data["intent"] == "expiry"
    assert data["database_status"] == "ready"
    assert "ĐÃ HẾT HẠN" in data["reply"] and "còn hạn" in data["reply"]
    assert data["reply"].index("ĐÃ HẾT HẠN") < data["reply"].index("còn hạn")


def test_expiry_question_never_reads_another_users_cabinet():
    _seed_cabinets()
    assert "Secretin" not in _ask("Hạn sử dụng của Secretin?", "u1")["reply"]
    assert "không tìm thấy" in _ask("Hạn sử dụng của Secretin?", "u1")["reply"]
    assert "không tìm thấy" in _ask("Hạn sử dụng của Gone?", "u1")["reply"]


def test_expiry_question_without_user_id_keeps_privacy_message():
    _seed_cabinets()
    reply = TestClient(app).post("/api/chat", json={"message": "Hạn sử dụng của Amoxicillin?"}).json()["reply"]
    assert "chưa có quyền truy cập" in reply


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
