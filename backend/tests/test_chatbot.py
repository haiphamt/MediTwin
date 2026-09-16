import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.config import settings
from app.core.database import Base, get_db
from app.main import app
from app.modules.cabinet.models import CabinetItem, MedicineCabinet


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


def test_chat_uses_meditwin_cabinet_and_contract():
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
    assert data["matched_drug"] == "Panadol Extra 500mg"
    assert data["intent"] == "ai_consult"
    assert data["prescription_mode"] is True
    assert "GEMINI_API_KEY" in data["reply"]


def test_empty_message_is_rejected():
    response = TestClient(app).post("/api/chat", json={"message": ""})
    assert response.status_code == 400
    assert response.json()["detail"] == "Tin nhắn không được để trống."
