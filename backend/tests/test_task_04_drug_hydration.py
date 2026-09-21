import unittest
from unittest.mock import MagicMock
from collections import namedtuple
import uuid

from app.core.drug_client import DrugHydrationClient, DrugInfoDTO


class TestTask04DrugHydration(unittest.TestCase):
    """Kiểm thử Drug Hydration Gateway (TASK-BE-04)."""

    def test_drug_info_dto_to_dict(self):
        dto = DrugInfoDTO(
            drug_id="drug_1",
            brand_name="Panadol Extra",
            generic_name="Paracetamol, Caffeine",
            strength="500mg/65mg",
            dosage_form="tablet",
            active_elements="Paracetamol, Caffeine",
            unit="viên"
        )
        d = dto.to_dict()
        self.assertEqual(d["brandName"], "Panadol Extra")
        self.assertEqual(d["genericName"], "Paracetamol, Caffeine")
        self.assertEqual(d["dosageForm"], "tablet")

    def test_batch_hydrate_success_and_caching(self):
        client = DrugHydrationClient(cache_ttl=60)
        mock_engine = MagicMock()
        client._engine = mock_engine

        Row = namedtuple("Row", ["drug_id", "brand_name", "generic_name", "strength", "dosage_form", "active_elements"])
        mock_conn = MagicMock()
        mock_engine.connect.return_value.__enter__.return_value = mock_conn
        
        drug_id_1 = str(uuid.uuid4())
        mock_conn.execute.return_value.fetchall.return_value = [
            Row(drug_id_1, "Aspirin 81mg", "Aspirin", "81mg", "tablet", "Aspirin")
        ]

        # Call 1: Database hit
        res = client.batch_hydrate([drug_id_1])
        self.assertIn(drug_id_1, res)
        self.assertEqual(res[drug_id_1].brand_name, "Aspirin 81mg")
        self.assertEqual(mock_conn.execute.call_count, 1)

        # Call 2: Cache hit (No DB hit)
        res2 = client.batch_hydrate([drug_id_1])
        self.assertIn(drug_id_1, res2)
        self.assertEqual(mock_conn.execute.call_count, 1)

    def test_batch_hydrate_fallback_when_db_error(self):
        client = DrugHydrationClient()
        mock_engine = MagicMock()
        client._engine = mock_engine
        mock_engine.connect.side_effect = RuntimeError("Database unreachable")

        drug_id_2 = str(uuid.uuid4())
        snapshots = {
            drug_id_2: {
                "drug_name_snapshot": "Thuốc Tự Nhập ABC",
                "strength_snapshot": "100mg",
                "unit": "gói",
            }
        }

        res = client.batch_hydrate([drug_id_2], fallback_snapshots=snapshots)
        self.assertIn(drug_id_2, res)
        self.assertEqual(res[drug_id_2].brand_name, "Thuốc Tự Nhập ABC")
        self.assertEqual(res[drug_id_2].unit, "gói")
