"""
intent.py — Module nhận diện ý định (Intent Recognition)

Luồng xử lý:
  1. Phát hiện ý định: expiry (hạn dùng / tồn kho) hoặc ai_consult (tư vấn y tế / triệu chứng / tác dụng).
  2. Tách tên thuốc bằng fuzzy matching với danh sách từ DB.
  3. Nếu rule-based không nhận diện được ý định → fallback Gemini API.

Output: IntentResult(intent, drug_name, drug_id, confidence)
"""

import re
import os
from dataclasses import dataclass
from sqlalchemy.orm import Session
from dotenv import load_dotenv

_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(os.path.join(_DIR, ".env"))
load_dotenv(os.path.join(_DIR, "..", ".env"))
load_dotenv()
from normalizer import normalize, find_best_drug_match
from query import get_all_drug_candidates


# ─── Từ khoá nhận diện ý định ──────────────────────────────────────────────

# Từ khoá "hạn sử dụng" / "tồn kho"
EXPIRY_KEYWORDS = [
    r"han su dung", r"\bhsd\b", r"\bdate\b", r"han dung",
    r"het han", r"con dung duoc", r"con han", r"bao lau nua",
    r"expir", r"han\b", r"ton kho", r"con trong kho",
]

# Từ khoá câu hỏi tư vấn y tế / triệu chứng / cách dùng / tác dụng
AI_CONSULT_KEYWORDS = [
    r"trieu chung", r"lieu dung", r"lieu luong", r"tuong tac",
    r"bi dau", r"uong gi", r"nen uong", r"co the uong", r"bao nhieu vien",
    r"chia lam", r"uong may lan", r"co duoc uong", r"thuoc nao tot",
    r"chan doan", r"benh gi", r"dau gi", r"bi sot", r"sot\b", r"ho\b",
    r"viem", r"dau dau", r"dau bung", r"cam cum", r"cach dung",
    r"ket hop", r"cung uong", r"dosage", r"overdose",
    r"cong dung", r"dung de", r"tri gi", r"chua gi", r"chua benh",
    r"tac dung", r"chuc nang", r"dieu tri", r"dung cho", r"lam gi", r"indication",
]


@dataclass
class IntentResult:
    """Kết quả nhận diện ý định từ câu hỏi của người dùng."""
    intent: str          # "expiry" | "ai_consult" | "unknown"
    drug_name: str | None    # Tên thuốc người dùng nhập (gốc, không chuẩn hoá)
    drug_id: int | None      # ID thuốc tìm được trong DB (None nếu không tìm thấy)
    matched_brand: str | None  # Tên thương mại đã khớp trong DB
    confidence: str      # "rule" | "gemini" | "low"


def _match_keywords(text_normalized: str, patterns: list[str]) -> bool:
    """Kiểm tra text_normalized có chứa bất kỳ pattern nào không."""
    for pattern in patterns:
        if re.search(pattern, text_normalized):
            return True
    return False


def _detect_intent_rule(text_normalized: str) -> str:
    """
    Nhận diện ý định bằng rule-based (regex keyword matching).
    
    Returns:
        "expiry" | "ai_consult" | "unknown"
    """
    if _match_keywords(text_normalized, EXPIRY_KEYWORDS):
        return "expiry"
    if _match_keywords(text_normalized, AI_CONSULT_KEYWORDS):
        return "ai_consult"
    return "unknown"


def _extract_drug_name_from_query(user_message: str) -> str:
    """
    Cố gắng tách phần tên thuốc ra khỏi câu hỏi.
    Loại bỏ các cụm từ phổ biến để còn lại phần có thể là tên thuốc.
    """
    remove_phrases = [
        r"han su dung cua thuoc", r"han dung cua thuoc",
        r"cong dung cua thuoc", r"tac dung cua thuoc",
        r"cong dung cua", r"tac dung cua", r"han su dung cua",
        r"thuoc\b", r"han su dung", r"cong dung", r"tac dung",
        r"con han khong", r"het han chua", r"con han",
        r"nhu the nao", r"la gi", r"dung de lam gi", r"dung de gi",
        r"co tac dung gi", r"tri duoc gi", r"tri gi", r"dung cho",
        r"\bcua\b",
    ]
    text = normalize(user_message)
    for phrase in remove_phrases:
        text = re.sub(phrase, " ", text)
    text = re.sub(r"\d+", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text


async def _fallback_gemini_intent(user_message: str) -> str:
    """
    Fallback: gọi Gemini API để phân loại ý định khi rule-based trả về "unknown".
    
    Returns:
        "expiry" | "ai_consult" | "unknown"
    """
    api_key = os.getenv("GEMINI_API_KEY", "").strip()
    if not api_key or api_key == "your_gemini_api_key_here":
        return "unknown"
    
    prompt = f"""Bạn là hệ thống phân loại câu hỏi cho chatbot phòng khám.
Phân loại câu hỏi sau vào ĐÚNG MỘT trong các nhãn:
- "expiry": câu hỏi về hạn sử dụng / còn hạn không / ngày hết hạn / tồn kho của một loại thuốc cụ thể
- "ai_consult": câu hỏi về tư vấn y tế, triệu chứng, cách chữa trị, nên uống thuốc gì, công dụng hay liều dùng
- "unknown": câu chào hỏi thông thường hoặc không liên quan đến y tế / thuốc

Chỉ trả về đúng một trong ba từ trên, không giải thích thêm.

Câu hỏi: "{user_message}"
Nhãn:"""
    
    # Model phân loại intent — cần nhanh, dùng token ít (maxOutputTokens=20).
    # Thứ tự ưu tiên giống response_builder: model chính → lite fallback → mini fallback.
    models_to_try = [
        "gemini-3.1-flash-lite",
    ]
    import httpx

    for model in models_to_try:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
        payload = {
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {"maxOutputTokens": 20, "temperature": 0.0}
        }
        try:
            async with httpx.AsyncClient(timeout=8.0) as client:
                response = await client.post(url, json=payload)
                if response.status_code == 200:
                    data = response.json()
                    label = data["candidates"][0]["content"]["parts"][0]["text"].strip().lower().strip('"\'')
                    if label in ("expiry", "ai_consult", "unknown"):
                        return label
                elif response.status_code == 429:
                    print(f"[Gemini Intent] Model '{model}' bị rate limit (429), thử model tiếp theo...")
                    continue
                elif response.status_code == 404:
                    print(f"[Gemini Intent] Model '{model}' không tìm thấy (404), bỏ qua.")
                    continue
                else:
                    print(f"[Gemini Intent] Model '{model}' lỗi HTTP {response.status_code}")
        except Exception as e:
            pass

    return "unknown"


async def recognize_intent(user_message: str, db: Session) -> IntentResult:
    """
    Nhận diện ý định và tìm tên thuốc từ câu hỏi của người dùng.
    """
    text_norm = normalize(user_message)
    
    intent = _detect_intent_rule(text_norm)
    confidence = "rule"
    
    if intent == "unknown":
        intent = await _fallback_gemini_intent(user_message)
        confidence = "gemini" if intent != "unknown" else "low"
    
    drug_candidates = get_all_drug_candidates(db)
    drug_query = _extract_drug_name_from_query(user_message)
    matched = find_best_drug_match(drug_query, drug_candidates)
    
    if matched:
        return IntentResult(
            intent=intent,
            drug_name=user_message,
            drug_id=matched["drug_id"],
            matched_brand=matched["brand_name"],
            confidence=confidence,
        )
    else:
        return IntentResult(
            intent=intent,
            drug_name=None,
            drug_id=None,
            matched_brand=None,
            confidence=confidence,
        )

