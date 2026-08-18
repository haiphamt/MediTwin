"""
test_api.py — Integration tests cho FastAPI endpoint /api/chat

Dùng FastAPI TestClient để test toàn bộ luồng end-to-end
(không cần server đang chạy).

CHÚ Ý: pytest.ini đã cấu hình pythonpath = backend.
"""

import pytest
from fastapi.testclient import TestClient

# Override database dependency để dùng test DB
from main import app
from database import get_db


@pytest.fixture(scope="module")
def client(db_session):
    """
    Tạo TestClient với database được override bằng test DB.
    """
    def override_get_db():
        db = db_session()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()


class TestHealthEndpoint:
    """Test /health endpoint."""

    def test_health_check_returns_ok(self, client):
        """Health check phải trả về 200 và status='ok'."""
        response = client.get("/health")
        assert response.status_code == 200
        assert response.json()["status"] == "ok"


class TestChatEndpoint:
    """Test POST /api/chat — các tình huống theo đặc tả."""

    def test_case_1_correct_drug_name_expiry(self, client):
        """Test case 1: Hỏi câu tư vấn → trả lời thành công từ AI."""
        response = client.post("/api/chat", json={"message": "Tôi bị đau đầu"})
        assert response.status_code == 200
        data = response.json()
        assert len(data["reply"]) > 0

    def test_case_ai_consult_symptom(self, client):
        """Test câu hỏi triệu chứng (sốt) → trả lời tư vấn."""
        response = client.post("/api/chat", json={"message": "Tôi bị sốt thì nên uống thuốc gì?"})
        assert response.status_code == 200
        data = response.json()
        assert len(data["reply"]) > 0

    def test_case_2_nonexistent_drug(self, client):
        """Test case 2: Câu hỏi bất kỳ → trả lời bình thường từ AI."""
        response = client.post("/api/chat", json={"message": "Thuốc XYZUnknown123"})
        assert response.status_code == 200
        data = response.json()
        assert "reply" in data
        assert len(data["reply"]) > 0

    def test_case_3_typo_drug_name(self, client):
        """Test case 3: Nhập bệnh sai nhẹ → AI tự xử lý."""
        response = client.post("/api/chat", json={"message": "tôi bị đau đầuuu"})
        assert response.status_code == 200
        data = response.json()
        assert len(data["reply"]) > 0

    def test_case_4_unclear_intent(self, client):
        """Test case 4: Câu chào hỏi → AI phản hồi."""
        response = client.post("/api/chat", json={"message": "Xin chào phòng khám"})
        assert response.status_code == 200
        data = response.json()
        assert len(data["reply"]) > 0

    def test_case_5_ai_consult_headache(self, client):
        """Test case 5: Hỏi bị đau đầu uống gì."""
        response = client.post("/api/chat", json={"message": "Tôi bị đau đầu uống thuốc gì?"})
        assert response.status_code == 200
        data = response.json()
        assert len(data["reply"]) > 0

    def test_empty_message_returns_400(self, client):
        """Message rỗng → 400 Bad Request."""
        response = client.post("/api/chat", json={"message": ""})
        assert response.status_code == 400

    def test_response_schema_always_complete(self, client):
        """Response luôn có đủ 3 fields: reply, matched_drug, intent."""
        response = client.post("/api/chat", json={"message": "test"})
        assert response.status_code == 200
        data = response.json()
        assert "reply" in data
        assert "matched_drug" in data
        assert "intent" in data
        assert len(data["reply"]) > 0

    def test_chat_with_image_data(self, client):
        """Test gửi hình ảnh (base64) kèm tin nhắn rỗng → hệ thống nhận diện intent=ai_consult và trả về reply."""
        dummy_base64 = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
        response = client.post("/api/chat", json={
            "message": "",
            "image_data": dummy_base64,
            "image_mime_type": "image/png"
        })
        assert response.status_code == 200
        data = response.json()
        assert "reply" in data
        assert len(data["reply"]) > 0
        assert data["intent"] == "ai_consult"

