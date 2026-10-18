from __future__ import annotations

import os
import unittest
import uuid
from datetime import datetime, timedelta, timezone


@unittest.skipUnless(
    os.getenv("RUN_POSTGRES_TESTS") == "1",
    "Set RUN_POSTGRES_TESTS=1 after starting and migrating both PostgreSQL databases",
)
class PostgreSQLContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        import psycopg

        cls.psycopg = psycopg
        cls.system_url = os.getenv(
            "SYSTEM_DB_TEST_URL",
            "postgresql://meditwin:meditwin_dev@localhost:55432/meditwin_system",
        )
        cls.drug_url = os.getenv(
            "DRUG_DB_TEST_URL",
            "postgresql://meditwin:meditwin_dev@localhost:55433/meditwin_drug",
        )

    def test_system_schema_has_rls_audit_sync_and_append_only_triggers(self) -> None:
        with self.psycopg.connect(self.system_url) as connection:
            schemas = {
                row[0]
                for row in connection.execute(
                    """
                    SELECT schema_name FROM information_schema.schemata
                    WHERE schema_name IN (
                        'identity', 'sharing', 'health', 'medication', 'inventory',
                        'notification', 'sync', 'audit'
                    )
                    """
                )
            }
            self.assertEqual(8, len(schemas))

            rls_tables = connection.execute(
                """
                SELECT count(*) FROM pg_class c
                JOIN pg_namespace n ON n.oid = c.relnamespace
                WHERE c.relrowsecurity
                  AND n.nspname IN ('health', 'medication', 'inventory')
                """
            ).fetchone()[0]
            trigger_count = connection.execute(
                """
                SELECT count(*) FROM information_schema.triggers
                WHERE trigger_schema IN (
                    'sharing', 'health', 'medication', 'inventory', 'sync', 'audit'
                )
                """
            ).fetchone()[0]
            self.assertGreaterEqual(rls_tables, 15)
            self.assertGreaterEqual(trigger_count, 40)
            self.assertTrue(
                connection.execute(
                    "SELECT has_table_privilege('meditwin_system_app', 'inventory.current_stock', 'SELECT')"
                ).fetchone()[0]
            )

    def test_drug_schema_has_one_canonical_product_model(self) -> None:
        with self.psycopg.connect(self.drug_url) as connection:
            product_tables = connection.execute(
                """
                SELECT table_schema, table_name
                FROM information_schema.tables
                WHERE table_name IN ('products', 'product_versions', 'drugs')
                  AND table_schema NOT IN ('pg_catalog', 'information_schema')
                ORDER BY table_schema, table_name
                """
            ).fetchall()
            self.assertEqual(
                [('drug_core', 'product_versions'), ('drug_core', 'products')],
                product_tables,
            )
            extensions = {
                row[0]
                for row in connection.execute(
                    "SELECT extname FROM pg_extension WHERE extname IN ('pg_trgm', 'unaccent', 'vector')"
                )
            }
            self.assertEqual({'pg_trgm', 'unaccent', 'vector'}, extensions)

    def test_chatbot_role_can_read_reference_provenance_without_raw_ingest(self) -> None:
        with self.psycopg.connect(self.drug_url) as connection:
            connection.execute("SET ROLE meditwin_drug_reader")
            connection.execute("SET TRANSACTION READ ONLY")
            connection.execute("SELECT code, base_uri FROM drug_core.reference_sources LIMIT 1")
            normalized = connection.execute(
                "SELECT maintenance.normalize_text('VD-123')"
            ).fetchone()[0]
            self.assertEqual('vd 123', normalized)
            self.assertFalse(connection.execute(
                "SELECT has_schema_privilege(current_user, 'ingest', 'USAGE')"
            ).fetchone()[0])
            connection.rollback()

    def test_system_intake_command_is_idempotent_and_updates_stock_atomically(self) -> None:
        with self.psycopg.connect(self.system_url) as connection:
            user_id = uuid.uuid4()
            device_id = uuid.uuid4()
            profile_id = uuid.uuid4()
            prescription_id = uuid.uuid4()
            item_id = uuid.uuid4()
            schedule_id = uuid.uuid4()
            occurrence_id = uuid.uuid4()
            cabinet_id = uuid.uuid4()
            lot_id = uuid.uuid4()
            mutation_id = uuid.uuid4()
            scheduled_for = datetime.now(timezone.utc)

            connection.execute(
                "SELECT set_config('app.user_id', %s, true)", (str(user_id),)
            )
            connection.execute(
                "SELECT set_config('app.device_id', %s, true)", (str(device_id),)
            )
            connection.execute(
                "SELECT set_config('app.request_id', %s, true)", ("db-test",)
            )
            connection.execute(
                """
                INSERT INTO identity.users(id, email, display_name)
                VALUES (%s, %s, 'Database Test')
                """,
                (user_id, f"{user_id}@example.test"),
            )
            connection.execute(
                """
                INSERT INTO identity.devices(id, user_id, platform)
                VALUES (%s, %s, 'android')
                """,
                (device_id, user_id),
            )
            connection.execute(
                """
                INSERT INTO health.profiles(id, owner_user_id, profile_type, display_name)
                VALUES (%s, %s, 'self', 'Database Test')
                """,
                (profile_id, user_id),
            )
            connection.execute(
                """
                INSERT INTO medication.prescriptions(id, profile_id, status)
                VALUES (%s, %s, 'draft')
                """,
                (prescription_id, profile_id),
            )
            connection.execute(
                """
                INSERT INTO medication.prescription_items(
                    id, profile_id, prescription_id, drug_id, drug_name_snapshot,
                    dose_amount, dose_unit
                ) VALUES (%s, %s, %s, %s, 'Paracetamol', 1, 'tablet')
                """,
                (item_id, profile_id, prescription_id, uuid.uuid4()),
            )
            connection.execute(
                """
                INSERT INTO medication.schedule_rules(
                    id, profile_id, prescription_item_id, drug_id, drug_name_snapshot,
                    dose_amount, dose_unit, recurrence_type, start_date
                ) VALUES (%s, %s, %s, %s, 'Paracetamol', 1, 'tablet', 'daily', CURRENT_DATE)
                """,
                (schedule_id, profile_id, item_id, uuid.uuid4()),
            )
            connection.execute(
                """
                INSERT INTO medication.dose_occurrences(
                    id, profile_id, schedule_id, scheduled_for
                ) VALUES (%s, %s, %s, %s)
                """,
                (occurrence_id, profile_id, schedule_id, scheduled_for),
            )
            connection.execute(
                """
                INSERT INTO inventory.cabinets(id, profile_id, name, cabinet_type)
                VALUES (%s, %s, 'Personal', 'personal')
                """,
                (cabinet_id, profile_id),
            )
            connection.execute(
                """
                INSERT INTO inventory.stock_lots(
                    id, profile_id, cabinet_id, source_type, prescription_item_id,
                    drug_id, drug_name_snapshot, unit
                ) VALUES (%s, %s, %s, 'prescription', %s, %s, 'Paracetamol', 'tablet')
                """,
                (lot_id, profile_id, cabinet_id, item_id, uuid.uuid4()),
            )
            connection.execute(
                """
                INSERT INTO inventory.stock_movements(
                    profile_id, stock_lot_id, movement_type, quantity_delta,
                    recorded_by_user_id, device_id, mutation_id
                ) VALUES (%s, %s, 'receive', 10, %s, %s, %s)
                """,
                (profile_id, lot_id, user_id, device_id, uuid.uuid4()),
            )

            first_id = connection.execute(
                """
                SELECT medication.record_intake(
                    %s, 'taken', %s, NULL, %s, %s, %s, %s
                )
                """,
                (
                    occurrence_id,
                    scheduled_for,
                    user_id,
                    device_id,
                    mutation_id,
                    lot_id,
                ),
            ).fetchone()[0]
            second_id = connection.execute(
                """
                SELECT medication.record_intake(
                    %s, 'taken', %s, NULL, %s, %s, %s, %s
                )
                """,
                (
                    occurrence_id,
                    scheduled_for,
                    user_id,
                    device_id,
                    mutation_id,
                    lot_id,
                ),
            ).fetchone()[0]
            quantity = connection.execute(
                "SELECT quantity FROM inventory.current_stock WHERE stock_lot_id = %s",
                (lot_id,),
            ).fetchone()[0]
            intake_count = connection.execute(
                "SELECT count(*) FROM medication.intake_events WHERE id = %s",
                (first_id,),
            ).fetchone()[0]
            self.assertEqual(first_id, second_id)
            self.assertEqual(1, intake_count)
            self.assertEqual(9, quantity)
            connection.rollback()

    def test_system_rls_hides_another_users_identity_and_profile(self) -> None:
        with self.psycopg.connect(self.system_url) as connection:
            first_user = uuid.uuid4()
            second_user = uuid.uuid4()
            first_profile = uuid.uuid4()
            second_profile = uuid.uuid4()
            connection.execute(
                """
                INSERT INTO identity.users(id, email, display_name) VALUES
                    (%s, %s, 'First User'),
                    (%s, %s, 'Second User')
                """,
                (
                    first_user,
                    f"{first_user}@example.test",
                    second_user,
                    f"{second_user}@example.test",
                ),
            )
            connection.execute(
                """
                INSERT INTO health.profiles(id, owner_user_id, profile_type, display_name) VALUES
                    (%s, %s, 'self', 'First Profile'),
                    (%s, %s, 'self', 'Second Profile')
                """,
                (first_profile, first_user, second_profile, second_user),
            )
            connection.execute("SET ROLE meditwin_system_app")
            connection.execute(
                "SELECT set_config('app.user_id', %s, true)", (str(first_user),)
            )
            visible_users = connection.execute("SELECT id FROM identity.users").fetchall()
            visible_profiles = connection.execute("SELECT id FROM health.profiles").fetchall()
            self.assertEqual([(first_user,)], visible_users)
            self.assertEqual([(first_profile,)], visible_profiles)
            connection.execute("RESET ROLE")
            connection.rollback()

    def test_system_stock_source_separates_prescription_and_self_purchased_lots(self) -> None:
        with self.psycopg.connect(self.system_url) as connection:
            user_id = uuid.uuid4()
            profile_id = uuid.uuid4()
            prescription_id = uuid.uuid4()
            item_id = uuid.uuid4()
            cabinet_id = uuid.uuid4()
            drug_id = uuid.uuid4()
            prescription_lot_id = uuid.uuid4()
            self_purchased_lot_id = uuid.uuid4()

            connection.execute(
                "SELECT set_config('app.user_id', %s, true)", (str(user_id),)
            )
            connection.execute(
                "SELECT set_config('app.request_id', %s, true)", ("stock-source-test",)
            )
            connection.execute(
                """
                INSERT INTO identity.users(id, email, display_name)
                VALUES (%s, %s, 'Stock Source Test')
                """,
                (user_id, f"{user_id}@example.test"),
            )
            connection.execute(
                """
                INSERT INTO health.profiles(id, owner_user_id, profile_type, display_name)
                VALUES (%s, %s, 'self', 'Stock Source Test')
                """,
                (profile_id, user_id),
            )
            connection.execute(
                """
                INSERT INTO medication.prescriptions(
                    id, profile_id, status, verified_by_user_id, verified_at
                ) VALUES (%s, %s, 'active', %s, clock_timestamp())
                """,
                (prescription_id, profile_id, user_id),
            )
            connection.execute(
                """
                INSERT INTO medication.prescription_items(
                    id, profile_id, prescription_id, drug_id, drug_name_snapshot,
                    dose_amount, dose_unit
                ) VALUES (%s, %s, %s, %s, 'Paracetamol', 1, 'tablet')
                """,
                (item_id, profile_id, prescription_id, drug_id),
            )
            connection.execute(
                """
                INSERT INTO inventory.cabinets(id, profile_id, name, cabinet_type)
                VALUES (%s, %s, 'Personal', 'personal')
                """,
                (cabinet_id, profile_id),
            )
            connection.execute(
                """
                INSERT INTO inventory.stock_lots(
                    id, profile_id, cabinet_id, source_type, prescription_item_id,
                    drug_id, drug_name_snapshot, unit
                ) VALUES
                    (%s, %s, %s, 'prescription', %s, %s, 'Paracetamol', 'tablet'),
                    (%s, %s, %s, 'self_purchased', NULL, %s, 'Paracetamol', 'tablet')
                """,
                (
                    prescription_lot_id,
                    profile_id,
                    cabinet_id,
                    item_id,
                    drug_id,
                    self_purchased_lot_id,
                    profile_id,
                    cabinet_id,
                    drug_id,
                ),
            )
            connection.execute(
                """
                INSERT INTO inventory.stock_movements(
                    profile_id, stock_lot_id, movement_type, quantity_delta, reason
                ) VALUES
                    (%s, %s, 'receive', 5, 'prescription stock'),
                    (%s, %s, 'receive', 7, 'self-purchased stock')
                """,
                (profile_id, prescription_lot_id, profile_id, self_purchased_lot_id),
            )

            rows = connection.execute(
                """
                SELECT stock_lot_id, source_type, prescription_item_id, quantity
                FROM inventory.current_stock
                WHERE drug_id = %s
                ORDER BY source_type
                """,
                (drug_id,),
            ).fetchall()
            self.assertEqual(
                [
                    (prescription_lot_id, "prescription", item_id, 5),
                    (self_purchased_lot_id, "self_purchased", None, 7),
                ],
                rows,
            )

            with self.assertRaises(self.psycopg.errors.CheckViolation):
                with connection.transaction():
                    connection.execute(
                        """
                        INSERT INTO inventory.stock_lots(
                            profile_id, cabinet_id, source_type, drug_id,
                            drug_name_snapshot, unit
                        ) VALUES (%s, %s, 'prescription', %s, 'Invalid', 'tablet')
                        """,
                        (profile_id, cabinet_id, drug_id),
                    )
            connection.rollback()

    def test_drug_scd2_normalization_search_and_evidence_constraint(self) -> None:
        with self.psycopg.connect(self.drug_url) as connection:
            source_id = uuid.uuid4()
            batch_id = uuid.uuid4()
            raw_one = uuid.uuid4()
            raw_two = uuid.uuid4()
            product_id = uuid.uuid4()
            document_id = uuid.uuid4()
            document_version_id = uuid.uuid4()
            span_id = uuid.uuid4()
            claim_id = uuid.uuid4()
            start = datetime.now(timezone.utc)
            sha_a = "a" * 64
            sha_b = "b" * 64
            sha_c = "c" * 64

            connection.execute(
                """
                INSERT INTO ingest.sources(id, code, name, license_name, trust_level)
                VALUES (%s, %s, 'Regulatory Test', 'Test only', 'demo')
                """,
                (source_id, f"test-{source_id.hex[:8]}"),
            )
            connection.execute(
                "INSERT INTO ingest.batches(id, source_id) VALUES (%s, %s)",
                (batch_id, source_id),
            )
            connection.execute(
                """
                INSERT INTO ingest.raw_records(
                    id, source_id, batch_id, external_record_id, payload, payload_sha256
                ) VALUES
                    (%s, %s, %s, 'v1', '{}'::jsonb, %s),
                    (%s, %s, %s, 'v2', '{}'::jsonb, %s)
                """,
                (raw_one, source_id, batch_id, sha_a, raw_two, source_id, batch_id, sha_b),
            )
            connection.execute(
                """
                INSERT INTO drug_core.products(id, source_id, external_record_id, registration_number)
                VALUES (%s, %s, 'product-1', %s)
                """,
                (product_id, source_id, f"REG-{product_id.hex[:8]}"),
            )
            version_one = connection.execute(
                """
                SELECT ingest.publish_product_version(
                    %s, %s, 'Pánadol 500', 'Paracetamol', '500 mg', 'tablet',
                    'oral', 'Test', 'VN', %s, %s
                )
                """,
                (product_id, raw_one, sha_a, start),
            ).fetchone()[0]
            version_two = connection.execute(
                """
                SELECT ingest.publish_product_version(
                    %s, %s, 'Panadol Extra', 'Paracetamol', '500 mg', 'tablet',
                    'oral', 'Test', 'VN', %s, %s
                )
                """,
                (product_id, raw_two, sha_b, start + timedelta(seconds=1)),
            ).fetchone()[0]
            versions = connection.execute(
                """
                SELECT id, is_current, effective_to FROM drug_core.product_versions
                WHERE product_id = %s ORDER BY version_number
                """,
                (product_id,),
            ).fetchall()
            self.assertEqual([(version_one, False), (version_two, True)],
                             [(row[0], row[1]) for row in versions])
            result = connection.execute(
                "SELECT product_id FROM search.find_products('panadol extra', 5)"
            ).fetchone()
            self.assertEqual(product_id, result[0])

            connection.execute(
                """
                INSERT INTO evidence.documents(id, source_id, title, license_name)
                VALUES (%s, %s, 'Leaflet', 'Test only')
                """,
                (document_id, source_id),
            )
            connection.execute(
                """
                INSERT INTO evidence.document_versions(id, document_id, content_sha256)
                VALUES (%s, %s, %s)
                """,
                (document_version_id, document_id, sha_c),
            )
            connection.execute(
                """
                INSERT INTO evidence.spans(id, document_version_id, page_number, quote_sha256)
                VALUES (%s, %s, 1, %s)
                """,
                (span_id, document_version_id, sha_a),
            )
            connection.execute(
                """
                INSERT INTO clinical.claims(id, product_version_id, claim_type, content, normalized_content)
                VALUES (%s, %s, 'indication', 'Giảm đau và hạ sốt', '')
                """,
                (claim_id, version_two),
            )
            connection.execute(
                """
                INSERT INTO clinical.claim_evidence(claim_id, evidence_span_id)
                VALUES (%s, %s)
                """,
                (claim_id, span_id),
            )
            connection.execute("SET CONSTRAINTS ALL IMMEDIATE")
            normalized = connection.execute(
                "SELECT normalized_content FROM clinical.claims WHERE id = %s", (claim_id,)
            ).fetchone()[0]
            self.assertIn("giam dau", normalized)
            connection.rollback()


if __name__ == "__main__":
    unittest.main()
