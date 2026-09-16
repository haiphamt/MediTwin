import json
from datetime import datetime, timezone
from pathlib import Path

from app.core.config import settings


def log_interaction(
    intent: str, matched_drug: str | None, reply_length: int
) -> None:
    """Log operational metadata only; never persist health conversation text."""
    entry = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "intent": intent,
        "matched_drug": matched_drug,
        "reply_length": reply_length,
    }
    try:
        path = Path(settings.CHAT_LOG_PATH)
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("a", encoding="utf-8") as log_file:
            log_file.write(json.dumps(entry, ensure_ascii=False) + "\n")
    except OSError:
        pass
