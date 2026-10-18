"""Source policy shared by Drug DB retrieval and web grounding."""

import re
from urllib.parse import urlsplit


OFFICIAL_HOSTS = ("moh.gov.vn", "dav.gov.vn")


def official_url(url: str | None) -> bool:
    try:
        parsed = urlsplit(url or "")
        host = (parsed.hostname or "").lower().rstrip(".")
        return (
            parsed.scheme == "https"
            and not parsed.username
            and not parsed.password
            and parsed.port in (None, 443)
            and any(host == domain or host.endswith("." + domain) for domain in OFFICIAL_HOSTS)
        )
    except ValueError:
        return False


def approved_sources(manifest: object) -> set[str]:
    entries = manifest.get("sources", []) if isinstance(manifest, dict) else manifest
    if not isinstance(entries, list):
        return set()
    return {
        str(entry["code"]).lower()
        for entry in entries
        if isinstance(entry, dict)
        and entry.get("code")
        and entry.get("approved_for_release") is True
        and entry.get("approved_for_import") is True
        and official_url(entry.get("base_uri"))
        and entry.get("reviewed_by")
        and entry.get("snapshot_at")
        and re.fullmatch(r"[a-fA-F0-9]{64}", str(entry.get("snapshot_sha256", "")))
        and entry.get("license_name")
        and not re.search(r"review_required|pending|synthetic|demo", entry["license_name"], re.I)
    }
