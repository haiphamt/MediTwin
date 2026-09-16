from __future__ import annotations

import json
import sqlite3
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MIGRATIONS = ROOT / "sqlite" / "migrations"
NOW = "2026-09-12T10:00:00.000Z"
USER_ID = "10000000-0000-0000-0000-000000000001"
DEVICE_ID = "20000000-0000-0000-0000-000000000001"
PROFILE_ID = "30000000-0000-0000-0000-000000000001"


class SQLiteSchemaTests(unittest.TestCase):
    def setUp(self) -> None:
        self.db = sqlite3.connect(":memory:")
        self.db.execute("PRAGMA foreign_keys = ON")
        for migration in sorted(MIGRATIONS.glob("*.sql")):
            self.db.executescript(migration.read_text(encoding="utf-8"))
        self.db.execute(
            "INSERT INTO app_identity(singleton_id, user_id, device_id) VALUES (1, ?, ?)",
            (USER_ID, DEVICE_ID),
        )

    def tearDown(self) -> None:
        self.db.close()

    def insert_profile(self, profile_id: str = PROFILE_ID, version: int = 1) -> None:
        self.db.execute(
            """
            INSERT INTO profiles(
                id, owner_user_id, profile_type, display_name, row_version, updated_at
            ) VALUES (?, ?, 'self', 'An', ?, ?)
            """,
            (profile_id, USER_ID, version, NOW),
        )

    def test_local_insert_update_and_soft_delete_create_versioned_mutations(self) -> None:
        self.insert_profile()
        first = self.db.execute(
            "SELECT operation, base_version, payload FROM mutation_queue ORDER BY rowid"
        ).fetchone()
        self.assertEqual(("insert", 0), first[:2])
        self.assertEqual(PROFILE_ID, json.loads(first[2])["id"])

        self.db.execute("UPDATE profiles SET display_name = 'An Nguyen' WHERE id = ?", (PROFILE_ID,))
        version = self.db.execute(
            "SELECT row_version FROM profiles WHERE id = ?", (PROFILE_ID,)
        ).fetchone()[0]
        update = self.db.execute(
            "SELECT operation, base_version, payload FROM mutation_queue ORDER BY rowid DESC LIMIT 1"
        ).fetchone()
        self.assertEqual(2, version)
        self.assertEqual(("update", 1), update[:2])
        self.assertEqual(2, json.loads(update[2])["row_version"])

        self.db.execute("UPDATE profiles SET deleted_at = ? WHERE id = ?", (NOW, PROFILE_ID))
        deletion = self.db.execute(
            "SELECT operation, base_version FROM mutation_queue ORDER BY rowid DESC LIMIT 1"
        ).fetchone()
        self.assertEqual(("delete", 2), deletion)

    def test_remote_apply_does_not_echo_or_bump_server_version(self) -> None:
        self.db.execute("UPDATE sync_runtime SET suppress_outbox = 1 WHERE singleton_id = 1")
        self.insert_profile(version=7)
        self.db.execute("UPDATE sync_runtime SET suppress_outbox = 0 WHERE singleton_id = 1")
        count = self.db.execute("SELECT count(*) FROM mutation_queue").fetchone()[0]
        version = self.db.execute(
            "SELECT row_version FROM profiles WHERE id = ?", (PROFILE_ID,)
        ).fetchone()[0]
        self.assertEqual(0, count)
        self.assertEqual(7, version)

    def test_intake_and_stock_are_append_only_and_intake_is_a_command(self) -> None:
        self.insert_profile()
        prescription_id = "40000000-0000-0000-0000-000000000001"
        item_id = "50000000-0000-0000-0000-000000000001"
        schedule_id = "60000000-0000-0000-0000-000000000001"
        occurrence_id = "70000000-0000-0000-0000-000000000001"
        cabinet_id = "80000000-0000-0000-0000-000000000001"
        lot_id = "90000000-0000-0000-0000-000000000001"
        intake_id = "a0000000-0000-0000-0000-000000000001"
        mutation_id = "b0000000-0000-0000-0000-000000000001"

        self.db.execute(
            """
            INSERT INTO prescriptions(
                id, profile_id, status, verified_at, updated_at
            ) VALUES (?, ?, 'active', ?, ?)
            """,
            (prescription_id, PROFILE_ID, NOW, NOW),
        )
        self.db.execute(
            """
            INSERT INTO prescription_items(
                id, profile_id, prescription_id, drug_id, is_custom_drug,
                drug_name_snapshot, dose_amount, dose_unit, updated_at
            ) VALUES (?, ?, ?, ?, 0, 'Paracetamol', 1, 'tablet', ?)
            """,
            (item_id, PROFILE_ID, prescription_id, "drug-1", NOW),
        )
        self.db.execute(
            """
            INSERT INTO schedule_rules(
                id, profile_id, prescription_item_id, drug_id, drug_name_snapshot,
                dose_amount, dose_unit, recurrence_type, meal_relation,
                start_date, timezone, status, updated_at
            ) VALUES (?, ?, ?, ?, 'Paracetamol', 1, 'tablet', 'daily',
                      'after', '2026-09-12', 'Asia/Ho_Chi_Minh', 'active', ?)
            """,
            (schedule_id, PROFILE_ID, item_id, "drug-1", NOW),
        )
        self.db.execute(
            """
            INSERT INTO dose_occurrences(
                id, profile_id, schedule_id, scheduled_for, status, updated_at
            ) VALUES (?, ?, ?, ?, 'scheduled', ?)
            """,
            (occurrence_id, PROFILE_ID, schedule_id, NOW, NOW),
        )
        self.db.execute(
            """
            INSERT INTO cabinets(id, profile_id, name, cabinet_type, updated_at)
            VALUES (?, ?, 'Personal', 'personal', ?)
            """,
            (cabinet_id, PROFILE_ID, NOW),
        )
        self.db.execute(
            """
            INSERT INTO stock_lots(
                id, profile_id, cabinet_id, source_type, prescription_item_id,
                drug_id, drug_name_snapshot, unit, updated_at
            ) VALUES (?, ?, ?, 'prescription', ?, ?, 'Paracetamol', 'tablet', ?)
            """,
            (lot_id, PROFILE_ID, cabinet_id, item_id, "drug-1", NOW),
        )
        self.db.execute(
            """
            INSERT INTO stock_movements(
                id, profile_id, stock_lot_id, movement_type, quantity_delta,
                recorded_by_user_id, device_id, mutation_id, created_at
            ) VALUES ('movement-receive', ?, ?, 'receive', 10, ?, ?, 'receive-mutation', ?)
            """,
            (PROFILE_ID, lot_id, USER_ID, DEVICE_ID, NOW),
        )
        self.db.execute(
            """
            INSERT INTO intake_events(
                id, profile_id, occurrence_id, event_type, actual_at,
                recorded_by_user_id, device_id, mutation_id, created_at,
                stock_lot_id, dose_quantity
            ) VALUES (?, ?, ?, 'taken', ?, ?, ?, ?, ?, ?, 1)
            """,
            (
                intake_id,
                PROFILE_ID,
                occurrence_id,
                NOW,
                USER_ID,
                DEVICE_ID,
                mutation_id,
                NOW,
                lot_id,
            ),
        )
        command = self.db.execute(
            "SELECT operation, entity_type, payload FROM mutation_queue WHERE mutation_id = ?",
            (mutation_id,),
        ).fetchone()
        self.assertEqual(("command", "medication.record_intake"), command[:2])
        self.assertEqual(lot_id, json.loads(command[2])["stock_lot_id"])

        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE intake_events SET reason = 'changed' WHERE id = ?", (intake_id,))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("DELETE FROM stock_movements WHERE id = 'movement-receive'")

    def test_constraints_reject_invalid_medication_data(self) -> None:
        self.insert_profile()
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                """
                INSERT INTO prescriptions(id, profile_id, status, updated_at)
                VALUES ('bad-rx', ?, 'active', ?)
                """,
                (PROFILE_ID, NOW),
            )

    def test_stock_source_keeps_prescription_and_self_purchased_quantities_separate(self) -> None:
        self.insert_profile()
        prescription_id = "40000000-0000-0000-0000-000000000002"
        item_id = "50000000-0000-0000-0000-000000000002"
        cabinet_id = "80000000-0000-0000-0000-000000000002"
        prescription_lot_id = "90000000-0000-0000-0000-000000000002"
        self_purchased_lot_id = "90000000-0000-0000-0000-000000000003"

        self.db.execute(
            """
            INSERT INTO prescriptions(id, profile_id, status, verified_at, updated_at)
            VALUES (?, ?, 'active', ?, ?)
            """,
            (prescription_id, PROFILE_ID, NOW, NOW),
        )
        self.db.execute(
            """
            INSERT INTO prescription_items(
                id, profile_id, prescription_id, drug_id, is_custom_drug,
                drug_name_snapshot, dose_amount, dose_unit, updated_at
            ) VALUES (?, ?, ?, 'drug-shared', 0, 'Paracetamol', 1, 'tablet', ?)
            """,
            (item_id, PROFILE_ID, prescription_id, NOW),
        )
        self.db.execute(
            """
            INSERT INTO cabinets(id, profile_id, name, cabinet_type, updated_at)
            VALUES (?, ?, 'Personal', 'personal', ?)
            """,
            (cabinet_id, PROFILE_ID, NOW),
        )
        self.db.execute(
            """
            INSERT INTO stock_lots(
                id, profile_id, cabinet_id, source_type, prescription_item_id,
                drug_id, drug_name_snapshot, unit, updated_at
            ) VALUES (?, ?, ?, 'prescription', ?, 'drug-shared', 'Paracetamol', 'tablet', ?)
            """,
            (prescription_lot_id, PROFILE_ID, cabinet_id, item_id, NOW),
        )
        self.db.execute(
            """
            INSERT INTO stock_lots(
                id, profile_id, cabinet_id, source_type, drug_id,
                drug_name_snapshot, unit, updated_at
            ) VALUES (?, ?, ?, 'self_purchased', 'drug-shared', 'Paracetamol', 'tablet', ?)
            """,
            (self_purchased_lot_id, PROFILE_ID, cabinet_id, NOW),
        )
        self.db.executemany(
            """
            INSERT INTO stock_movements(
                id, profile_id, stock_lot_id, movement_type, quantity_delta,
                recorded_by_user_id, device_id, mutation_id, created_at
            ) VALUES (?, ?, ?, 'receive', ?, ?, ?, ?, ?)
            """,
            [
                ("movement-rx", PROFILE_ID, prescription_lot_id, 5, USER_ID, DEVICE_ID, "mutation-rx", NOW),
                ("movement-otc", PROFILE_ID, self_purchased_lot_id, 7, USER_ID, DEVICE_ID, "mutation-otc", NOW),
            ],
        )

        rows = self.db.execute(
            """
            SELECT stock_lot_id, source_type, prescription_item_id, quantity
            FROM current_stock WHERE drug_id = 'drug-shared'
            ORDER BY source_type
            """
        ).fetchall()
        self.assertEqual(
            [
                (prescription_lot_id, "prescription", item_id, 5.0),
                (self_purchased_lot_id, "self_purchased", None, 7.0),
            ],
            rows,
        )

        payload = self.db.execute(
            "SELECT payload FROM mutation_queue WHERE entity_id = ? AND entity_type = 'inventory.stock_lots'",
            (prescription_lot_id,),
        ).fetchone()[0]
        self.assertEqual("prescription", json.loads(payload)["source_type"])

        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                """
                INSERT INTO stock_lots(
                    id, profile_id, cabinet_id, source_type, drug_id,
                    drug_name_snapshot, unit, updated_at
                ) VALUES ('bad-rx-lot', ?, ?, 'prescription', 'drug-shared',
                          'Paracetamol', 'tablet', ?)
                """,
                (PROFILE_ID, cabinet_id, NOW),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                """
                INSERT INTO stock_lots(
                    id, profile_id, cabinet_id, source_type, prescription_item_id,
                    drug_id, drug_name_snapshot, unit, updated_at
                ) VALUES ('bad-otc-lot', ?, ?, 'self_purchased', ?, 'drug-shared',
                          'Paracetamol', 'tablet', ?)
                """,
                (PROFILE_ID, cabinet_id, item_id, NOW),
            )

    def test_stock_source_migration_backfills_legacy_lots(self) -> None:
        legacy = sqlite3.connect(":memory:")
        legacy.execute("PRAGMA foreign_keys = ON")
        try:
            for migration in sorted(MIGRATIONS.glob("*.sql")):
                if migration.name == "005_stock_source.sql":
                    break
                legacy.executescript(migration.read_text(encoding="utf-8"))

            legacy.execute(
                "INSERT INTO app_identity(singleton_id, user_id, device_id) VALUES (1, ?, ?)",
                (USER_ID, DEVICE_ID),
            )
            legacy.execute("UPDATE sync_runtime SET suppress_outbox = 1 WHERE singleton_id = 1")
            legacy.execute(
                """
                INSERT INTO profiles(id, owner_user_id, profile_type, display_name, updated_at)
                VALUES (?, ?, 'self', 'Legacy', ?)
                """,
                (PROFILE_ID, USER_ID, NOW),
            )
            legacy.execute(
                """
                INSERT INTO prescriptions(id, profile_id, status, updated_at)
                VALUES ('legacy-rx', ?, 'draft', ?)
                """,
                (PROFILE_ID, NOW),
            )
            legacy.execute(
                """
                INSERT INTO prescription_items(
                    id, profile_id, prescription_id, drug_id, is_custom_drug,
                    drug_name_snapshot, dose_amount, dose_unit, updated_at
                ) VALUES ('legacy-item', ?, 'legacy-rx', 'legacy-drug', 0,
                          'Paracetamol', 1, 'tablet', ?)
                """,
                (PROFILE_ID, NOW),
            )
            legacy.execute(
                """
                INSERT INTO cabinets(id, profile_id, name, cabinet_type, updated_at)
                VALUES ('legacy-cabinet', ?, 'Personal', 'personal', ?)
                """,
                (PROFILE_ID, NOW),
            )
            legacy.execute(
                """
                INSERT INTO stock_lots(
                    id, profile_id, cabinet_id, prescription_item_id, drug_id,
                    drug_name_snapshot, unit, updated_at
                ) VALUES
                    ('legacy-prescription', ?, 'legacy-cabinet', 'legacy-item',
                     'legacy-drug', 'Paracetamol', 'tablet', ?),
                    ('legacy-self-purchased', ?, 'legacy-cabinet', NULL,
                     'legacy-drug', 'Paracetamol', 'tablet', ?)
                """,
                (PROFILE_ID, NOW, PROFILE_ID, NOW),
            )

            legacy.executescript(
                (MIGRATIONS / "005_stock_source.sql").read_text(encoding="utf-8")
            )
            rows = legacy.execute(
                "SELECT id, source_type FROM stock_lots ORDER BY id"
            ).fetchall()
            self.assertEqual(
                [
                    ("legacy-prescription", "prescription"),
                    ("legacy-self-purchased", "self_purchased"),
                ],
                rows,
            )
        finally:
            legacy.close()


if __name__ == "__main__":
    unittest.main()
