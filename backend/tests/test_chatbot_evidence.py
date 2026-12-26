import asyncio
import base64
import io
import hashlib

import httpx
import pytest
from fastapi.testclient import TestClient
from PIL import Image

from app.core.config import settings
from app.main import app
from app.modules.chatbot import service
from app.modules.chatbot.repository import LookupResult, verified_fact
from app.modules.chatbot.schemas import ChatRequest, PrescriptionItem
from app.modules.chatbot.sources import approved_sources, official_url


PRODUCT = {
    "name": "Panadol 500mg", "strength": "500mg", "dosage_form": "Viên nén",
    "registration_number": "VD-123", "source_title": "Cục Quản lý Dược",
    "source_url": "https://dav.gov.vn/thuoc", "generic_name": "Paracetamol",
}
FACT = {"topic": "indication", "content": "Thông tin được xác minh trong tài liệu.",
        "excerpt": "Thông tin được xác minh trong tài liệu.",
        "title": "Tờ hướng dẫn", "url": "https://dav.gov.vn/huong-dan", "page": 2}


@pytest.fixture(autouse=True)
def offline(monkeypatch, tmp_path):
    monkeypatch.setattr(settings, "GEMINI_API_KEY", "")
    monkeypatch.setattr(settings, "GEMINI_WEB_SEARCH_ENABLED", True)
    monkeypatch.setattr(settings, "CHAT_LOG_PATH", str(tmp_path / "chat.jsonl"))
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="no_published_release"))
    async def document(_client, _url):
        return [(2, "Thông tin có nguồn được xác minh. Nguồn đúng.")]
    monkeypatch.setattr(service, "_read_official_document", document)


def answer(message="Công dụng của Panadol là gì?", **kwargs):
    return asyncio.run(service.answer_chat(ChatRequest(message=message, **kwargs)))


def test_complete_database_answer_never_calls_ai_or_web(monkeypatch):
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(
        status="ready", products=[PRODUCT], facts=[FACT], release_id="released"))
    async def forbidden(*_args, **_kwargs):
        pytest.fail("A complete DB answer must not contact Gemini/search")
    monkeypatch.setattr(service, "_gemini", forbidden)
    monkeypatch.setattr(service, "search_web", forbidden)
    response = answer()
    assert response.retrieval_status == "answered"
    assert response.sources[0].kind == "database"
    assert FACT["content"] in response.reply
    assert "[1]" in response.reply


def test_only_missing_topics_go_to_web(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Panadol"], topics=["indication", "side_effect"])
    async def web(question, topics, language):
        assert topics == ["side_effect"]
        return [{"content": "Một đoạn có nguồn web.", "url": "https://moh.gov.vn/nguon", "title": "Bộ Y tế"}], None
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "search_web", web)
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="ready", products=[PRODUCT], facts=[FACT]))
    response = answer()
    assert response.retrieval_status == "partial"
    assert [source.kind for source in response.sources] == ["database", "web"]


def test_ambiguous_medicine_requires_confirmation_before_search(monkeypatch):
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="ready", products=[PRODUCT, {**PRODUCT, "strength": "650mg"}]))
    async def forbidden(*_):
        pytest.fail("Must confirm the medicine before web lookup")
    monkeypatch.setattr(service, "search_web", forbidden)
    response = answer()
    assert response.retrieval_status == "needs_confirmation"
    assert len(response.drug_choices) == 2
    assert not response.sources


@pytest.mark.parametrize("url,allowed", [
    ("https://moh.gov.vn/van-ban", True), ("https://dichvucong.dav.gov.vn/api", True),
    ("https://dav.gov.vn.evil.test/", False), ("https://evil.test/?url=dav.gov.vn", False),
    ("http://dav.gov.vn/", False), ("https://user@dav.gov.vn/", False),
    ("https://dav.gov.vn:443/", True), ("https://dav.gov.vn:8080/", False),
    ("https://who.int/", False), ("javascript:alert(1)", False),
])
def test_source_host_policy(url, allowed):
    assert official_url(url) is allowed


def test_internal_manifest_and_synthetic_release_are_never_public():
    source = {"code": "dav", "approved_for_import": True, "approved_for_release": False,
              "base_uri": "https://dav.gov.vn/api", "reviewed_by": "reviewer",
              "snapshot_at": "2026-09-13T00:00:00+07:00", "snapshot_sha256": "a" * 64,
              "license_name": "Reviewed permission"}
    assert not approved_sources({"sources": [source]})
    assert approved_sources([dict(source, approved_for_release=True)]) == {"dav"}
    assert not approved_sources([dict(source, approved_for_release=True, license_name="REVIEW_REQUIRED")])
    assert not approved_sources([{"source": "meditwin_demo", "records": 1}])


def candidate(text, supports, urls):
    return {"content": {"parts": [{"text": text}]}, "groundingMetadata": {
        "groundingChunks": [{"web": {"uri": url, "title": "Bộ Y tế"}} for url in urls],
        "groundingSupports": supports, "searchEntryPoint": {"renderedContent": "<p>Google</p>"}}}


def support(text, indices=None, start=0):
    return {"segment": {"startIndex": start, "endIndex": start + len(text.encode()), "text": text},
            "groundingChunkIndices": [0] if indices is None else indices}


def test_web_uses_utf8_supported_segments_and_discards_uncited_prose(monkeypatch):
    cited = "Thông tin có nguồn được xác minh."
    async def gemini(*_, **__):
        return candidate(cited + " Phần này không có dẫn chứng.", [support(cited)], ["https://moh.gov.vn/nguon"])
    async def resolve(_client, url):
        return url if official_url(url) else None
    monkeypatch.setattr(service, "_gemini", gemini)
    monkeypatch.setattr(service, "_resolve_source", resolve)
    facts, html = asyncio.run(service.search_web(service.Question(entities=["Panadol"]), ["indication"], "vi"))
    assert [fact["content"] for fact in facts] == [cited]
    assert html == "<p>Google</p>"
    assert facts[0]["page"] == 2


def test_web_rejects_a_claim_not_present_in_the_real_official_document(monkeypatch):
    unsupported = "Kết luận này không xuất hiện trong tài liệu gốc."
    async def gemini(*_, **__):
        return candidate(unsupported, [support(unsupported)], ["https://moh.gov.vn/nguon"])
    async def resolve(_client, url):
        return url
    monkeypatch.setattr(service, "_gemini", gemini)
    monkeypatch.setattr(service, "_resolve_source", resolve)
    facts, _ = asyncio.run(service.search_web(service.Question(entities=["Panadol"]), ["indication"], "vi"))
    assert not facts


def test_database_claim_requires_an_exact_verified_evidence_span():
    fact = {**FACT, "quote_sha256": hashlib.sha256(FACT["excerpt"].encode()).hexdigest(),
            "content_sha256": "a" * 64}
    assert verified_fact(fact)
    assert not verified_fact(dict(fact, content="Một kết luận không có trong bằng chứng."))
    assert not verified_fact(dict(fact, quote_sha256="b" * 64))
    assert not verified_fact(dict(fact, url="https://who.int/"))
    assert not verified_fact(dict(fact, content=""))


@pytest.mark.parametrize("indices,text,url", [
    ([0], "Không có bằng chứng", "https://pharmacy.example/"),
    ([99], "Nguồn được bịa", "https://moh.gov.vn/nguon"),
    ([], "Không có nguồn", "https://moh.gov.vn/nguon"),
])
def test_web_rejects_disallowed_or_fabricated_citations(monkeypatch, indices, text, url):
    async def gemini(*_, **__):
        return candidate(text, [support(text, indices)], [url])
    async def resolve(_client, value):
        return value if official_url(value) else None
    monkeypatch.setattr(service, "_gemini", gemini)
    monkeypatch.setattr(service, "_resolve_source", resolve)
    facts, _ = asyncio.run(service.search_web(service.Question(entities=["Panadol"]), ["indication"], "vi"))
    assert facts == []


def test_fabricated_segment_text_is_rejected(monkeypatch):
    async def gemini(*_, **__):
        invalid = support("Nguồn đúng.")
        invalid["segment"]["text"] = "Kết luận bị thay đổi."
        return candidate("Nguồn đúng.", [invalid], ["https://moh.gov.vn/nguon"])
    async def resolve(_client, url):
        return url
    monkeypatch.setattr(service, "_gemini", gemini)
    monkeypatch.setattr(service, "_resolve_source", resolve)
    assert asyncio.run(service.search_web(service.Question(entities=["Panadol"]), ["indication"], "vi"))[0] == []


def test_redirect_destination_is_checked_not_title():
    visited = []
    def transport(request):
        visited.append(str(request.url))
        return httpx.Response(302, headers={"location": "https://untrusted.example/medical"})
    async def run():
        async with httpx.AsyncClient(transport=httpx.MockTransport(transport)) as client:
            return await service._resolve_source(client, "https://dav.gov.vn/redirect")
    assert asyncio.run(run()) is None
    assert visited == ["https://dav.gov.vn/redirect"]


def test_no_private_payload_is_sent_to_search(monkeypatch):
    requests = []
    async def extract(*_):
        return service.Question(entities=["Panadol"], topics=["indication"])
    async def gemini(parts, system, **kwargs):
        requests.append(parts)
        return candidate("", [], [])
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "_gemini", gemini)
    answer("Tôi là Nguyễn A, 0912345678, chẩn đoán riêng, hỏi về thuốc.",
           prescription_context=[PrescriptionItem(drug_name="Panadol", notes="PRIVATE NOTES", diagnosis="PRIVATE DIAGNOSIS")])
    # Web search plus the unverified Gemini fallback may both run; neither may see private data.
    assert requests and all(len(r) == 1 and "Panadol" in r[0]["text"] for r in requests)
    assert all(secret not in str(requests) for secret in ["0912345678", "Nguyễn", "PRIVATE", "inline_data"])


def test_inventory_does_not_search_and_does_not_use_registration_expiry(monkeypatch):
    async def forbidden(*_):
        pytest.fail("Personal inventory must not be searched on the internet")
    monkeypatch.setattr(service, "search_web", forbidden)
    response = answer("Panadol còn hạn sử dụng không?")
    assert response.intent == "expiry"
    assert not response.sources
    assert "đăng ký" in response.reply


def test_prescription_revocation_takes_effect_immediately(monkeypatch):
    async def extract(*_):
        return service.Question(kind="prescription", topics=["dosage"])
    monkeypatch.setattr(service, "extract_question", extract)
    context = [PrescriptionItem(drug_name="PRIVATE MEDICINE", dosage="PRIVATE DOSE")]
    shared = answer("Lịch uống theo đơn", prescription_context=context)
    revoked = answer("Lịch uống theo đơn", prescription_context=context, revoke_prescription_access=True)
    assert "PRIVATE DOSE" in shared.reply
    assert shared.sources[0].kind == "prescription"
    assert "PRIVATE" not in revoked.reply
    assert not revoked.prescription_mode
    assert not revoked.sources


def test_attached_prescription_image_is_read_not_refused_as_unshared(monkeypatch):
    async def extract(*_):
        return service.Question(kind="prescription", topics=["dosage"], entities=["Panadol"], image_text="Panadol 500mg")
    monkeypatch.setattr(service, "extract_question", extract)
    async def reader(*_):
        return "1. Panadol 500mg"
    monkeypatch.setattr(service, "read_image_list", reader)
    buffer = io.BytesIO()
    Image.new("RGB", (4, 4)).save(buffer, "PNG")
    response = answer("đọc đơn thuốc trên hình đính kèm", image_data=base64.b64encode(buffer.getvalue()).decode(),
                      image_mime_type="image/png")
    assert "chưa cho phép chia sẻ" not in response.reply
    assert "Panadol 500mg" in response.reply


def test_emergency_and_greeting_do_not_depend_on_ai():
    assert "115" in answer("Tôi đang khó thở").reply
    greeting = answer("Xin chào")
    assert "tham khảo" not in greeting.reply
    assert not greeting.sources


def png():
    buffer = io.BytesIO()
    Image.new("RGB", (2, 2)).save(buffer, format="PNG")
    return base64.b64encode(buffer.getvalue()).decode()


def test_image_content_is_checked_before_ai_configuration(monkeypatch):
    from types import SimpleNamespace
    from app.modules.identity.firebase_auth import authenticated_user
    monkeypatch.setitem(app.dependency_overrides, authenticated_user,
                        lambda: SimpleNamespace(id='image-validation-user'))
    data = "data:image/png;base64," + png()
    assert service._parse_image(data, "image/png")[1] == "image/png"
    with pytest.raises(ValueError, match="khớp"):
        service._parse_image(png(), "image/jpeg")
    response = TestClient(app).post("/api/chat", json={"image_data": "data:image/png;base64,AQID"})
    assert response.status_code == 400


def test_image_size_and_disallowed_format(monkeypatch):
    with pytest.raises(ValueError, match="JPEG"):
        service._parse_image(png(), "image/svg+xml")
    monkeypatch.setattr(service, "MAX_IMAGE_BYTES", 1)
    with pytest.raises(ValueError, match="10 MB"):
        service._parse_image(png(), "image/png")


def test_image_is_read_by_ai_into_a_list_without_database(monkeypatch):
    async def extract(request, image):
        assert image[1] == "image/png"
        return service.Question(entities=["Panadol"], topics=["identity"], image_text="Panadol 500mg")
    seen = {}
    async def reader(image, language):
        seen["image"] = image
        return "1. Panadol 500mg - Hướng dẫn: chưa đọc rõ"
    def forbidden(*_):
        pytest.fail("Ảnh không được tra database")
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "read_image_list", reader)
    monkeypatch.setattr(service, "lookup_drug", forbidden)
    monkeypatch.setattr(service, "lookup_drugdb", forbidden)
    response = answer("", image_data="data:image/png;base64," + png(), image_mime_type="image/png")
    assert response.reply.startswith("1. Panadol 500mg") and "chưa đọc rõ" in response.reply
    assert "đối chiếu với ảnh gốc" in response.reply
    assert response.retrieval_status == "answered" and not response.sources
    assert response.image_reading is None and seen["image"][1] == "image/png"


def test_unclear_image_is_still_listed_with_unreadable_marked(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Guess"], uncertain=True)
    async def reader(*_):
        return "Chưa đọc rõ"
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "read_image_list", reader)
    response = answer("", image_data="data:image/png;base64," + png())
    assert response.reply.startswith("Chưa đọc rõ") and not response.sources


def test_image_reader_failure_is_reported_not_guessed(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Panadol"])
    async def reader(*_):
        raise httpx.ConnectError("down")
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "read_image_list", reader)
    response = answer("", image_data="data:image/png;base64," + png())
    assert response.retrieval_status == "unavailable" and "Panadol" not in response.reply


def test_search_outage_preserves_existing_database_evidence(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Panadol"], topics=["indication", "warning"])
    async def failed(*_):
        raise httpx.ConnectError("offline")
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "search_web", failed)
    monkeypatch.setattr(service, "lookup_drug", lambda *_: LookupResult(status="ready", products=[PRODUCT], facts=[FACT]))
    response = answer()
    assert FACT["content"] in response.reply
    assert response.retrieval_status == "partial"


def test_language_and_web_disabled_are_respected(monkeypatch):
    monkeypatch.setattr(settings, "GEMINI_WEB_SEARCH_ENABLED", False)
    response = answer("Công dụng của Panadol là gì?", language="en")
    assert response.retrieval_status == "insufficient_evidence"
    assert "No sufficiently" in response.reply


def _quota_error():
    return httpx.HTTPStatusError("quota", request=httpx.Request("POST", "https://x"), response=httpx.Response(429))


def test_gemini_fallback_when_db_and_web_have_nothing(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Metformin"], topics=["side_effect"])
    async def web(*_):
        raise _quota_error()
    async def gemini(parts, system, **kwargs):
        assert parts == [{"text": "Metformin; Tác dụng phụ"}]
        return candidate("Buồn nôn, tiêu chảy.", [], [])
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "search_web", web)
    monkeypatch.setattr(service, "_gemini", gemini)
    response = answer("Tác dụng phụ của Metformin là gì?")
    assert "Buồn nôn, tiêu chảy." in response.reply
    assert "chưa được kiểm chứng" in response.reply
    assert "hết hạn mức" not in response.reply
    assert response.retrieval_status == "partial"
    assert not response.sources


def test_gemini_fallback_can_be_disabled(monkeypatch):
    async def extract(*_):
        return service.Question(entities=["Metformin"], topics=["side_effect"])
    async def gemini(*_args, **_kwargs):
        pytest.fail("Fallback is disabled")
    monkeypatch.setattr(settings, "GEMINI_AI_FALLBACK_ENABLED", False)
    monkeypatch.setattr(settings, "GEMINI_WEB_SEARCH_ENABLED", False)
    monkeypatch.setattr(service, "extract_question", extract)
    monkeypatch.setattr(service, "_gemini", gemini)
    assert answer("Tác dụng phụ của Metformin là gì?").retrieval_status == "insufficient_evidence"
