import asyncio

import pytest

from app.core.config import settings
from app.modules.chatbot import drugdb, service
from app.modules.chatbot.repository import LookupResult
from app.modules.chatbot.schemas import ChatRequest

INFO = {
    "name": "Glucophage", "manufacturer": "Merck", "registration_number": "VN-10001-20",
    "dosage_form": "Viên nén", "usage_route": "Đường uống",
    "dosage_guide": "Uống 500mg - 1000mg/ngày sau bữa ăn.", "description": "Thuốc điều trị tiểu đường.",
    "ingredients": ["Metformin 500mg"], "indications": ["Điều trị đái tháo đường týp 2"],
    "contraindications": ["Suy thận nặng"], "side_effects": ["Buồn nôn"],
}


@pytest.fixture(autouse=True)
def offline(monkeypatch, tmp_path):
    monkeypatch.setattr(settings, "GEMINI_API_KEY", "")
    monkeypatch.setattr(settings, "CHAT_LOG_PATH", str(tmp_path / "chat.jsonl"))
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="no_published_release"))


def test_reply_has_name_ingredients_uses_and_dose(monkeypatch):
    monkeypatch.setattr(service, "lookup_drugdb", lambda entity: INFO)
    async def forbidden(*_a, **_k):
        pytest.fail("Câu trả lời đủ từ DrugDB không được gọi AI/web")
    monkeypatch.setattr(service, "_gemini", forbidden)
    reply = asyncio.run(service.answer_chat(ChatRequest(message="Công dụng của Glucophage là gì?")))
    for expected in ("Tên thuốc: Glucophage", "Metformin 500mg", "Điều trị đái tháo đường týp 2", "Uống 500mg - 1000mg/ngày"):
        assert expected in reply.reply
    assert reply.sources[0].kind == "database" and reply.database_status == "ready"
    assert reply.retrieval_status == "answered"
    assert "Suy thận nặng" not in reply.reply  # chỉ hiện khi người dùng hỏi


def test_contraindication_shown_when_asked(monkeypatch):
    monkeypatch.setattr(service, "lookup_drugdb", lambda entity: INFO)
    async def extract(*_):
        return service.Question(entities=["Glucophage"], topics=["contraindication"])
    monkeypatch.setattr(service, "extract_question", extract)
    reply = asyncio.run(service.answer_chat(ChatRequest(message="Chống chỉ định của Glucophage")))
    assert "Suy thận nặng" in reply.reply


def test_lookup_none_when_drugdb_unreachable():
    drugdb._engine.cache_clear()
    assert drugdb.lookup_drugdb("Glucophage") is None
