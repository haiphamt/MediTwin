"""
normalizer.py — Chuẩn hoá văn bản và fuzzy matching tên thuốc

Mục đích: giúp chatbot nhận diện tên thuốc dù người dùng gõ sai dấu,
viết tắt, hoặc sai chính tả nhẹ.

Thư viện dùng: rapidfuzz (cài bằng pip)
Fallback: difflib (có sẵn trong Python stdlib) nếu không có rapidfuzz.
"""

import unicodedata
import re

# Thử import rapidfuzz, nếu không có thì dùng difflib làm fallback
try:
    from rapidfuzz import fuzz, process as rf_process
    HAS_RAPIDFUZZ = True
except ImportError:
    import difflib
    HAS_RAPIDFUZZ = False


def remove_vietnamese_accents(text: str) -> str:
    """
    Bỏ dấu tiếng Việt, chuyển về ký tự ASCII tương đương.
    VD: "Paracetamól" → "Paracetamol", "thuốc" → "thuoc"
    """
    # NFD decomposition tách ký tự và dấu thành 2 code points riêng
    nfd = unicodedata.normalize("NFD", text)
    # Giữ lại chỉ các ký tự không phải dấu (category Mn = Mark, Nonspacing)
    ascii_text = "".join(ch for ch in nfd if unicodedata.category(ch) != "Mn")
    # Xử lý đặc biệt: đ → d, Đ → D (không tự chuyển bằng NFD)
    ascii_text = ascii_text.replace("đ", "d").replace("Đ", "D")
    return ascii_text


def normalize(text: str) -> str:
    """
    Chuẩn hoá đầy đủ: bỏ dấu + viết thường + xoá ký tự thừa.
    Dùng để so sánh tên thuốc.
    """
    text = remove_vietnamese_accents(text)
    text = text.lower()
    # Xoá ký tự không phải chữ-số-khoảng trắng
    text = re.sub(r"[^\w\s]", " ", text)
    # Collapse khoảng trắng thừa
    text = re.sub(r"\s+", " ", text).strip()
    return text


def find_best_drug_match(
    query: str,
    candidates: list[dict],
    threshold: int = 75
) -> dict | None:
    """
    Tìm thuốc khớp nhất với query trong danh sách candidates.

    Args:
        query: tên thuốc người dùng nhập (chưa chuẩn hoá)
        candidates: danh sách dict với các key:
                    - "drug_id": int
                    - "brand_name": str
                    - "ingredient_name": str | None
                    - "inn_name": str | None
        threshold: ngưỡng similarity tối thiểu (0-100), mặc định 75

    Returns:
        dict thuốc khớp nhất, hoặc None nếu không đủ ngưỡng.
    """
    if not candidates or not query.strip():
        return None

    query_norm = normalize(query)

    # Xây dựng danh sách (normalized_name, candidate) để so khớp
    # Mỗi thuốc có thể khớp qua BrandName, IngredientName, hoặc INNName
    search_pool: list[tuple[str, dict]] = []
    for c in candidates:
        if c.get("brand_name"):
            search_pool.append((normalize(c["brand_name"]), c))
        if c.get("ingredient_name"):
            search_pool.append((normalize(c["ingredient_name"]), c))
        if c.get("inn_name"):
            search_pool.append((normalize(c["inn_name"]), c))

    if not search_pool:
        return None

    names = [item[0] for item in search_pool]

    if HAS_RAPIDFUZZ:
        # Dùng rapidfuzz: nhanh và chính xác hơn difflib
        result = rf_process.extractOne(
            query_norm, names,
            scorer=fuzz.WRatio,   # WRatio: kết hợp nhiều thuật toán, tốt cho tên thuốc
            score_cutoff=threshold
        )
        if result is None:
            return None
        best_name, best_score, best_idx = result
    else:
        # Fallback: dùng difflib.SequenceMatcher
        best_score = 0
        best_idx = -1
        for idx, name in enumerate(names):
            ratio = difflib.SequenceMatcher(None, query_norm, name).ratio() * 100
            if ratio > best_score:
                best_score = ratio
                best_idx = idx
        if best_score < threshold:
            return None

    matched_candidate = search_pool[best_idx][1]
    return matched_candidate
