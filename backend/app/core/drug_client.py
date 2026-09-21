from __future__ import annotations

import logging
import time
from dataclasses import dataclass
from typing import Any, Dict, List, Optional
from uuid import UUID

from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine

from app.core.config import settings

logger = logging.getLogger(__name__)


@dataclass
class DrugInfoDTO:
    drug_id: str
    brand_name: str
    generic_name: Optional[str] = None
    strength: Optional[str] = None
    dosage_form: Optional[str] = None
    active_elements: Optional[str] = None
    unit: Optional[str] = None

    def to_dict(self) -> Dict[str, Any]:
        return {
            "drugId": self.drug_id,
            "brandName": self.brand_name,
            "genericName": self.generic_name,
            "strength": self.strength,
            "dosageForm": self.dosage_form,
            "activeElements": self.active_elements,
            "unit": self.unit,
        }


class DrugHydrationClient:
    """Gateway tích hợp thông tin tĩnh sản phẩm/hoạt chất từ Drug DB (ADR-004)."""

    def __init__(self, drug_db_url: Optional[str] = None, cache_ttl: int = 86400):
        self.drug_db_url = drug_db_url or settings.DRUG_DATABASE_URL
        self.cache_ttl = cache_ttl
        self._memory_cache: Dict[str, tuple[DrugInfoDTO, float]] = {}
        self._engine: Optional[Engine] = None

    @property
    def engine(self) -> Engine:
        if self._engine is None:
            connect_args = {"connect_timeout": 2}
            self._engine = create_engine(
                self.drug_db_url,
                connect_args=connect_args,
                pool_pre_ping=True,
                pool_size=5,
                max_overflow=10,
            )
        return self._engine

    def _get_from_cache(self, drug_id: str) -> Optional[DrugInfoDTO]:
        cached = self._memory_cache.get(drug_id)
        if cached:
            dto, expire_time = cached
            if time.time() < expire_time:
                return dto
            del self._memory_cache[drug_id]
        return None

    def _set_cache(self, drug_id: str, dto: DrugInfoDTO) -> None:
        self._memory_cache[drug_id] = (dto, time.time() + self.cache_ttl)

    def batch_hydrate(
        self,
        drug_ids: List[str | UUID],
        fallback_snapshots: Optional[Dict[str, Dict[str, Any]]] = None,
    ) -> Dict[str, DrugInfoDTO]:
        """Truy vấn theo lô danh sách drug_id từ Drug DB với SCD Type 2 filter và fallback."""
        if not drug_ids:
            return {}

        results: Dict[str, DrugInfoDTO] = {}
        clean_ids: List[str] = [str(d) for d in drug_ids if d]
        missing_ids: List[str] = []

        # 1. Kiểm tra cache
        for drug_id in clean_ids:
            cached_dto = self._get_from_cache(drug_id)
            if cached_dto:
                results[drug_id] = cached_dto
            else:
                missing_ids.append(drug_id)

        # 2. Truy vấn Drug DB nếu còn id thiếu
        if missing_ids:
            try:
                query = text("""
                    SELECT 
                        p.id::text AS drug_id,
                        pv.brand_name,
                        pv.generic_name,
                        pv.strength,
                        pv.dosage_form,
                        string_agg(i.name, ', ') AS active_elements
                    FROM drug_core.products p
                    JOIN drug_core.product_versions pv 
                        ON pv.product_id = p.id 
                       AND pv.is_current = TRUE 
                       AND pv.effective_to IS NULL
                    LEFT JOIN drug_core.product_ingredients pi 
                        ON pi.product_version_id = pv.id 
                       AND pi.role = 'active'
                    LEFT JOIN drug_core.ingredients i 
                        ON i.id = pi.ingredient_id
                    WHERE p.id::text = ANY(:drug_ids)
                    GROUP BY p.id, pv.id, pv.brand_name, pv.generic_name, pv.strength, pv.dosage_form;
                """)
                with self.engine.connect() as conn:
                    rows = conn.execute(query, {"drug_ids": missing_ids}).fetchall()
                    for row in rows:
                        dto = DrugInfoDTO(
                            drug_id=row.drug_id,
                            brand_name=row.brand_name,
                            generic_name=row.generic_name,
                            strength=row.strength,
                            dosage_form=row.dosage_form,
                            active_elements=row.active_elements,
                        )
                        self._set_cache(row.drug_id, dto)
                        results[row.drug_id] = dto
            except Exception as exc:
                logger.warning(
                    f"[DrugHydrationClient] Không thể kết nối tới Drug DB ({exc}). Sử dụng fallback snapshot."
                )

        # 3. Áp dụng fallback snapshot cho các drug_id chưa tìm thấy hoặc khi Drug DB lỗi
        if fallback_snapshots:
            for drug_id in clean_ids:
                if drug_id not in results and drug_id in fallback_snapshots:
                    snap = fallback_snapshots[drug_id]
                    dto = DrugInfoDTO(
                        drug_id=drug_id,
                        brand_name=snap.get("drug_name_snapshot") or snap.get("name") or "Thuốc",
                        strength=snap.get("strength_snapshot") or snap.get("strength"),
                        unit=snap.get("unit"),
                        dosage_form=snap.get("dosage_form"),
                    )
                    results[drug_id] = dto

        return results


# Global singleton client
drug_client = DrugHydrationClient()
