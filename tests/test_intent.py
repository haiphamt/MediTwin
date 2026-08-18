"""
test_intent.py — Test module nhận diện ý định (intent.py)

Các test này chạy đồng bộ bằng asyncio.run() để không cần cài
pytest-asyncio (đơn giản hơn cho đồ án).
"""

import asyncio
import pytest
from normalizer import normalize, find_best_drug_match


class TestNormalizer:
    """Test hàm chuẩn hoá văn bản."""

    def test_remove_accents(self):
        """Bỏ dấu tiếng Việt đúng cách."""
        assert normalize("Thuốc Panadol") == "thuoc panadol"
        assert normalize("hạn sử dụng") == "han su dung"
        assert normalize("Đau đầu") == "dau dau"

    def test_lowercase(self):
        """Chuyển hết về chữ thường."""
        assert normalize("PANADOL EXTRA") == "panadol extra"

    def test_strip_special_chars(self):
        """Loại bỏ ký tự đặc biệt."""
        result = normalize("Panadol! (500mg)")
        assert "!" not in result
        assert "(" not in result


class TestFuzzyMatch:
    """Test fuzzy matching tên thuốc."""

    # Danh sách thuốc giả để test (không cần DB)
    MOCK_CANDIDATES = [
        {"drug_id": 1, "brand_name": "Panadol Extra", "ingredient_name": "Paracetamol", "inn_name": "Acetaminophen"},
        {"drug_id": 2, "brand_name": "Amoxil 500", "ingredient_name": "Amoxicillin", "inn_name": "Amoxicillin"},
        {"drug_id": 3, "brand_name": "Redoxon Vitamin C", "ingredient_name": "Vitamin C", "inn_name": "Ascorbic Acid"},
    ]

    def test_exact_match(self):
        """Test case 1: Hỏi đúng tên thuốc → khớp chính xác."""
        result = find_best_drug_match("Panadol Extra", self.MOCK_CANDIDATES)
        assert result is not None
        assert result["drug_id"] == 1

    def test_fuzzy_typo_match(self):
        """Test case 3: Sai chính tả nhẹ → vẫn nhận diện được."""
        # "Panadoll" (thêm l) vẫn phải khớp với "Panadol Extra"
        result = find_best_drug_match("Panadoll", self.MOCK_CANDIDATES)
        assert result is not None
        assert result["drug_id"] == 1

    def test_ingredient_name_match(self):
        """Hỏi bằng tên hoạt chất → khớp với thuốc tương ứng."""
        result = find_best_drug_match("Amoxicillin", self.MOCK_CANDIDATES)
        assert result is not None
        assert result["drug_id"] == 2

    def test_inn_name_match(self):
        """Hỏi bằng tên INN quốc tế → vẫn khớp."""
        result = find_best_drug_match("Acetaminophen", self.MOCK_CANDIDATES)
        assert result is not None
        assert result["drug_id"] == 1

    def test_no_match_returns_none(self):
        """Test case 2: Tên thuốc không tồn tại → trả về None."""
        result = find_best_drug_match("XYZ123_không_tồn_tại", self.MOCK_CANDIDATES)
        assert result is None

    def test_empty_query_returns_none(self):
        """Query rỗng → trả về None an toàn."""
        result = find_best_drug_match("", self.MOCK_CANDIDATES)
        assert result is None

    def test_empty_candidates_returns_none(self):
        """Danh sách thuốc rỗng → trả về None an toàn."""
        result = find_best_drug_match("Panadol", [])
        assert result is None


class TestRuleBasedIntent:
    """Test nhận diện ý định bằng rule-based (không cần DB, không gọi Gemini)."""

    def _detect(self, text: str) -> str:
        """Helper: gọi rule-based intent detection trực tiếp."""
        from intent import _detect_intent_rule
        from normalizer import normalize
        return _detect_intent_rule(normalize(text))

    def test_expiry_keywords(self):
        """Câu hỏi về hạn dùng → intent = 'expiry'."""
        assert self._detect("Thuốc Panadol còn hạn không?") == "expiry"
        assert self._detect("HSD của Amoxil là bao nhiêu?") == "expiry"
        assert self._detect("Thuốc này hết hạn chưa?") == "expiry"

    def test_ai_consult_keywords(self):
        """Câu hỏi tư vấn triệu chứng, tác dụng, cách dùng → intent = 'ai_consult'."""
        assert self._detect("Công dụng của Panadol là gì?") == "ai_consult"
        assert self._detect("Thuốc Amoxil dùng để làm gì?") == "ai_consult"
        assert self._detect("Tôi bị sốt thì nên uống thuốc gì?") == "ai_consult"
        assert self._detect("Tôi bị đau đầu uống thuốc gì?") == "ai_consult"
        assert self._detect("Liều dùng Panadol là bao nhiêu?") == "ai_consult"

    def test_unknown_intent(self):
        """Câu không rõ ý định → intent = 'unknown'."""
        assert self._detect("Xin chào") == "unknown"
        assert self._detect("Phòng khám mở cửa lúc mấy giờ?") == "unknown"

