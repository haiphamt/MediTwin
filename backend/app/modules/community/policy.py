"""Deterministic posting rules; human moderation handles contextual violations."""
import re
import unicodedata

from fastapi import HTTPException
from app.core.config import settings


def normalized(value):
    value = unicodedata.normalize("NFKD", value.casefold().replace("đ", "d"))
    value = "".join(c for c in value if not unicodedata.combining(c) and unicodedata.category(c) != "Cf")
    return re.sub(r"\s+", " ", value).strip()


def validate_content(*parts):
    content = normalized(" ".join(part or "" for part in parts))
    terms = settings.COMMUNITY_BLOCKED_TERMS.split(",")
    for term in terms:
        term = normalized(term)
        if term and re.search(r"(?<!\w)" + re.escape(term) + r"(?!\w)", content):
            raise HTTPException(422, "Nội dung có từ ngữ vi phạm tiêu chuẩn cộng đồng. Vui lòng chỉnh sửa trước khi gửi.")
    if len(re.findall(r"https?://", content)) > 5:
        raise HTTPException(422, "Nội dung chứa quá nhiều liên kết. Vui lòng giảm số liên kết và gửi lại.")
