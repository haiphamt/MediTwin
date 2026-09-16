import re
import unicodedata

try:
    from rapidfuzz import fuzz, process as rf_process
except ImportError:  # pragma: no cover - requirements installs rapidfuzz
    fuzz = None
    rf_process = None


def normalize(text: str) -> str:
    decomposed = unicodedata.normalize("NFD", text)
    text = "".join(
        character
        for character in decomposed
        if unicodedata.category(character) != "Mn"
    )
    text = text.replace("đ", "d").replace("Đ", "D").lower()
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", text)).strip()


def find_best_drug_match(
    query: str, candidates: list[dict], threshold: int = 75
) -> dict | None:
    if not query.strip() or not candidates:
        return None

    names = [normalize(candidate["brand_name"]) for candidate in candidates]
    query_normalized = normalize(query)

    # A medicine name embedded in a full sentence is an exact semantic match.
    for index, name in enumerate(names):
        if name and name in query_normalized:
            return candidates[index]

    if rf_process is not None and fuzz is not None:
        result = rf_process.extractOne(
            query_normalized,
            names,
            scorer=fuzz.WRatio,
            score_cutoff=threshold,
        )
        return None if result is None else candidates[result[2]]

    import difflib

    scores = [
        difflib.SequenceMatcher(None, query_normalized, name).ratio() * 100
        for name in names
    ]
    best_index = max(range(len(scores)), key=scores.__getitem__)
    return candidates[best_index] if scores[best_index] >= threshold else None
