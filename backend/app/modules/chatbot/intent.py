import re
from dataclasses import dataclass

import httpx
from sqlalchemy.orm import Session

from app.core.config import settings
from app.modules.chatbot.normalizer import find_best_drug_match, normalize
from app.modules.chatbot.repository import get_drug_candidates


EXPIRY_KEYWORDS = [
    r"han su dung",
    r"\bhsd\b",
    r"han dung",
    r"het han",
    r"con han",
    r"ton kho",
]
AI_CONSULT_KEYWORDS = [
    r"trieu chung",
    r"lieu dung",
    r"tuong tac",
    r"bi dau",
    r"uong gi",
    r"nen uong",
    r"sot\b",
    r"ho\b",
    r"cong dung",
    r"tac dung",
    r"dieu tri",
]


@dataclass
class IntentResult:
    intent: str
    matched_drug: str | None = None
    drug_id: str | None = None
    confidence: str = "low"


def _matches(text: str, patterns: list[str]) -> bool:
    return any(re.search(pattern, text) for pattern in patterns)


async def _fallback_intent(message: str) -> str:
    if not settings.GEMINI_API_KEY:
        return "unknown"

    prompt = (
        "Phân loại câu hỏi sau vào đúng một nhãn: expiry, ai_consult, unknown. "
        "Chỉ trả về nhãn. Câu hỏi: " + message
    )
    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        f"{settings.GEMINI_MODEL}:generateContent?key={settings.GEMINI_API_KEY}"
    )
    try:
        async with httpx.AsyncClient(timeout=8) as client:
            response = await client.post(
                url,
                json={
                    "contents": [{"parts": [{"text": prompt}]}],
                    "generationConfig": {"maxOutputTokens": 20, "temperature": 0},
                },
            )
        if response.is_success:
            label = (
                response.json()["candidates"][0]["content"]["parts"][0]["text"]
                .strip()
                .lower()
                .strip("\"'")
            )
            if label in {"expiry", "ai_consult", "unknown"}:
                return label
    except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
        pass
    return "unknown"


async def recognize_intent(message: str, db: Session, user_id: str, allow_personal_data: bool = False) -> IntentResult:
    normalized = normalize(message)
    if _matches(normalized, EXPIRY_KEYWORDS):
        intent, confidence = "expiry", "rule"
    elif _matches(normalized, AI_CONSULT_KEYWORDS):
        intent, confidence = "ai_consult", "rule"
    else:
        intent = await _fallback_intent(message)
        confidence = "gemini" if intent != "unknown" else "low"

    candidates = get_drug_candidates(db, user_id) if allow_personal_data else []
    matched = find_best_drug_match(message, candidates)
    return IntentResult(
        intent=intent,
        matched_drug=matched["brand_name"] if matched else None,
        drug_id=matched["drug_id"] if matched else None,
        confidence=confidence,
    )
