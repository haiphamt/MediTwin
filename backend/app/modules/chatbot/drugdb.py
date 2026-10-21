"""Tra cứu DrugDB (PostgreSQL, chỉ đọc): tên thuốc, thành phần, công dụng, liều dùng.

Không raise: DrugDB tắt/lỗi thì trả None và chatbot dùng các nguồn còn lại.
"""

import re
from functools import lru_cache

from sqlalchemy import create_engine, text

from app.core.config import settings
from app.modules.chatbot.normalizer import normalize

# word_similarity chịu gõ sai nhẹ; DrugDB có ~15k bản nhân bản "Tên #123" nên ưu tiên tên gốc (không '#').
_MATCH = text("""
    SELECT id, brand_name, manufacturer, registration_number, dosage_form, usage_route,
           dosage_guide, description
    FROM public.drugs
    WHERE length(brand_name_norm) >= 3 AND word_similarity(brand_name_norm, :q) >= :threshold
    ORDER BY (brand_name LIKE '%#%'), word_similarity(brand_name_norm, :q) DESC, length(brand_name_norm) DESC
    LIMIT 1
""")
_INGREDIENTS = text("""
    SELECT ai.ingredient_name, di.strength FROM public.drug_ingredients di
    JOIN public.active_ingredients ai ON ai.id = di.ingredient_id WHERE di.drug_id = :id
""")
# Nội dung DrugDB gắn mã bản ghi ở cuối, VD "... (Mã chỉ định #12)" — bỏ khi hiển thị.
_RECORD_TAG = re.compile(r"\s*\([^()]*#\d+\)\s*$")
_CLONE_SUFFIX = re.compile(r"\s*#\d+$")


@lru_cache(maxsize=1)
def _engine():
    return create_engine(settings.DRUGDB_URL, pool_pre_ping=True, connect_args={"connect_timeout": 3})


def _list(conn, table: str, drug_id, limit: int = 5) -> list[str]:
    # table là hằng số nội bộ, không lấy từ input người dùng.
    rows = conn.execute(text(f"SELECT DISTINCT content FROM public.{table} WHERE drug_id = :id LIMIT 100"), {"id": drug_id})
    return list(dict.fromkeys(_RECORD_TAG.sub("", r[0]).strip() for r in rows))[:limit]


def lookup_drugdb(entity: str, threshold: float = 0.7) -> dict | None:
    query = normalize(entity)
    if not query:
        return None
    try:
        with _engine().connect() as conn:
            drug = conn.execute(_MATCH, {"q": query, "threshold": threshold}).mappings().first()
            if drug is None:
                return None
            return {
                "name": _CLONE_SUFFIX.sub("", drug["brand_name"]),
                "manufacturer": drug["manufacturer"], "registration_number": drug["registration_number"],
                "dosage_form": drug["dosage_form"], "usage_route": drug["usage_route"],
                "dosage_guide": drug["dosage_guide"], "description": drug["description"],
                "ingredients": [f"{r.ingredient_name} {r.strength or ''}".strip()
                                for r in conn.execute(_INGREDIENTS, {"id": drug["id"]})],
                "indications": _list(conn, "indications", drug["id"]),
                "contraindications": _list(conn, "contraindications", drug["id"]),
                "side_effects": _list(conn, "side_effects", drug["id"]),
            }
    except Exception:  # Postgres tắt, sai URL, thiếu pg_trgm...
        return None


def _bullets(items: list[str], empty: str) -> str:
    return "\n".join(f"- {item}" for item in items) if items else f"- {empty}"


def format_drugdb(info: dict, topics: list[str]) -> tuple[str, set[str]]:
    """Trả (nội dung hiển thị, các chủ đề đã có dữ liệu). Luôn có tên, thành phần, công dụng, liều dùng."""
    meta = " · ".join(v for v in (info["dosage_form"], info["usage_route"], info["manufacturer"]) if v)
    parts = [f"Tên thuốc: {info['name']}" + (f" ({meta})" if meta else "")
             + (f"\nSố đăng ký: {info['registration_number']}" if info["registration_number"] else ""),
             "Thành phần:\n" + _bullets(info["ingredients"], "Chưa có dữ liệu."),
             "Công dụng:\n" + _bullets(info["indications"], "Chưa có dữ liệu."),
             "Liều dùng khuyến cáo: " + (info["dosage_guide"] or "Chưa có dữ liệu.")]
    found = {"identity"}
    if info["indications"]:
        found.add("indication")
    if info["dosage_guide"]:
        found.add("dosage")
    for topic, key, label in (("contraindication", "contraindications", "Chống chỉ định"),
                              ("side_effect", "side_effects", "Tác dụng phụ")):
        if topic in topics and info[key]:
            parts.append(f"{label}:\n" + _bullets(info[key], ""))
            found.add(topic)
    return "\n\n".join(parts), found
