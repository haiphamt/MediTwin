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
                id, profile_id, cabinet_id, drug_id, drug_name_snapshot, unit, updated_at
            ) VALUES (?, ?, ?, ?, 'Paracetamol', 'tablet', ?)
            """,
            (lot_id, PROFILE_ID, cabinet_id, "drug-1", NOW),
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


if __name__ == "__main__":
    unittest.main()

