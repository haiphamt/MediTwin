"""Read only released drug references; never use other users' medicine cabinets."""

from sqlalchemy import select
from sqlalchemy.orm import Session
import hashlib
import json
from dataclasses import dataclass, field
from functools import lru_cache

from sqlalchemy import create_engine, text
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import settings
from app.modules.chatbot.normalizer import normalize
from app.modules.chatbot.sources import approved_sources, official_url


@dataclass
class LookupResult:
    status: str = "unavailable"
    products: list[dict] = field(default_factory=list)
    facts: list[dict] = field(default_factory=list)
    release_id: str | None = None


def verified_fact(fact: dict) -> bool:
    excerpt = fact.get("excerpt")
    content = fact.get("content")
    return bool(
        isinstance(excerpt, str) and 0 < len(excerpt) <= 4000
        and isinstance(content, str) and content.strip()
        and official_url(fact.get("url"))
        and hashlib.sha256(excerpt.encode()).hexdigest() == fact.get("quote_sha256")
        and content.strip() == excerpt.strip()
        and isinstance(fact.get("content_sha256"), str)
        and len(fact["content_sha256"]) == 64
    )


@lru_cache(maxsize=2)
def _drug_engine(url: str):
    return create_engine(url, pool_pre_ping=True, connect_args={"connect_timeout": 3})


PRODUCT_QUERY = text("""
    SELECT pv.id::text AS version_id, p.id::text AS product_id,
           pv.brand_name AS name, pv.generic_name, pv.strength, pv.dosage_form,
           pv.manufacturer, pv.route, p.registration_number,
           s.name AS source_title, s.base_uri AS source_url,
           greatest(similarity(pv.brand_name_normalized, :query),
                    similarity(coalesce(pv.generic_name_normalized, ''), :query)) AS score
    FROM release.release_items ri
    JOIN drug_core.product_versions pv ON pv.id = ri.product_version_id
    JOIN drug_core.products p ON p.id = pv.product_id
    JOIN drug_core.reference_sources s ON s.id = p.source_id
    WHERE ri.release_id = CAST(:release_id AS uuid)
      AND lower(s.code) = ANY(:source_codes) AND s.active
      AND s.trust_level IN ('regulatory', 'primary')
      AND p.retired_at IS NULL
      AND (pv.brand_name_normalized = :query
           OR pv.generic_name_normalized = :query
           OR maintenance.normalize_text(p.registration_number) = :query
           OR pv.brand_name_normalized % :query
           OR coalesce(pv.generic_name_normalized, '') % :query
           OR EXISTS (SELECT 1 FROM drug_core.aliases a WHERE a.product_id = p.id
                      AND (a.normalized_alias = :query OR a.normalized_alias % :query)))
    ORDER BY (maintenance.normalize_text(p.registration_number) = :query) DESC NULLS LAST,
             (pv.brand_name_normalized = :query) DESC, score DESC, pv.brand_name
    LIMIT 6
""")

CLAIM_QUERY = text("""
    SELECT c.claim_type AS topic, c.content, es.quote_text AS excerpt,
           es.quote_sha256, es.page_number AS page, es.section_path AS section,
           d.title, d.canonical_uri AS url, dv.content_sha256
    FROM clinical.claims c
    JOIN clinical.claim_evidence ce ON ce.claim_id = c.id AND ce.relation = 'supports'
    JOIN evidence.spans es ON es.id = ce.evidence_span_id
    JOIN evidence.document_versions dv ON dv.id = es.document_version_id
    JOIN evidence.documents d ON d.id = dv.document_id
    JOIN drug_core.reference_sources s ON s.id = d.source_id
    WHERE c.product_version_id = CAST(:version_id AS uuid)
      AND c.review_status = 'verified' AND c.claim_type = ANY(:topics)
      AND lower(s.code) = ANY(:source_codes) AND s.active
      AND s.trust_level IN ('regulatory', 'primary')
      AND es.quote_text IS NOT NULL
    ORDER BY c.claim_type, c.id, es.page_number
    LIMIT 30
""")


def lookup_drug(entity: str, topics: list[str]) -> LookupResult:
    try:
        with _drug_engine(settings.DRUG_DATABASE_URL).connect() as connection:
            with connection.begin():
                connection.execute(text("SET TRANSACTION READ ONLY"))
                connection.execute(text("SET LOCAL statement_timeout = '3000ms'"))
                releases = connection.execute(text("""
                    SELECT id::text, source_manifest FROM release.releases
                    WHERE status = 'published' AND dataset_sha256 IS NOT NULL
                      AND (:release_id = '' OR id::text = :release_id)
                    ORDER BY published_at DESC
                """), {"release_id": settings.DRUG_RELEASE_ID}).mappings()
                release = None
                codes: set[str] = set()
                for candidate in releases:
                    manifest = candidate["source_manifest"]
                    if isinstance(manifest, str):
                        manifest = json.loads(manifest)
                    codes = approved_sources(manifest)
                    if codes:
                        release = candidate
                        break
                if release is None:
                    return LookupResult(status="no_published_release")
                parameters = {"query": normalize(entity), "release_id": release["id"],
                              "source_codes": sorted(codes)}
                products = [dict(row) for row in connection.execute(PRODUCT_QUERY, parameters).mappings()]
                products = [product for product in products if official_url(product["source_url"])]
                exact = [product for product in products if normalize(product.get("registration_number") or "") == normalize(entity)]
                if not exact:
                    exact = [product for product in products if normalize(product["name"]) == normalize(entity)
                             or normalize(product["name"] + " " + (product.get("strength") or "")) == normalize(entity)]
                if len(exact) == 1:
                    products = exact
                result = LookupResult(status="ready" if products else "no_match",
                                      products=products, release_id=release["id"])
                if len(products) != 1:
                    return result
                rows = connection.execute(CLAIM_QUERY, {
                    "version_id": products[0]["version_id"], "topics": topics,
                    "source_codes": sorted(codes),
                }).mappings()
                for row in rows:
                    fact = dict(row)
                    # Exact evidence only: paraphrase-only claims require further review.
                    if verified_fact(fact):
                        result.facts.append(fact)
                return result
    except (SQLAlchemyError, ValueError, TypeError, KeyError):
        return LookupResult()


from app.modules.inventory.models import StockLot
from app.modules.health.models import Profile


def get_drug_candidates(db: Session, user_id: str) -> list[dict]:
    """Read only medication belonging to the authenticated profile owner."""
    rows = db.execute(
        select(StockLot.drug_id, StockLot.drug_name_snapshot)
        .join(Profile, StockLot.profile_id == Profile.id)
        .where(
            Profile.owner_user_id == user_id,
            Profile.deleted_at.is_(None),
            StockLot.deleted_at.is_(None),
        )
        .distinct()
    ).all()
    return [
        {"drug_id": drug_id, "brand_name": drug_name}
        for drug_id, drug_name in rows
        if drug_name
    ]
