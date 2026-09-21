import unittest

from app.core.database import Base
# Import all modular models
import app.modules.identity.models as identity_models
import app.modules.sharing.models as sharing_models
import app.modules.health.models as health_models
import app.modules.inventory.models as inventory_models
import app.modules.medication.models as medication_models
import app.modules.notification.models as notification_models
import app.modules.sync.models as sync_models


class TestTask02ModularModels(unittest.TestCase):
    """Kiểm thử nghiệm thu Modular Domain Models 1:1 Schema v0.1 (TASK-BE-02)."""

    def test_all_canonical_tables_registered_in_metadata(self):
        registered_tables = {table.name for table in Base.metadata.tables.values()}
        
        expected_tables = {
            # identity
            "users", "devices", "refresh_tokens",
            # sharing
            "families", "family_members", "caregiver_grants", "profile_shares",
            # health
            "profiles", "allergies", "chronic_conditions",
            # inventory
            "cabinets", "stock_lots", "stock_movements", "current_stock",
            # medication
            "prescriptions", "prescription_items", "schedule_rules",
            "schedule_times", "dose_occurrences", "intake_events",
            # notification
            "outbox",
            # sync
            "client_mutations", "change_feed", "conflicts",
        }
        
        for table in expected_tables:
            self.assertIn(table, registered_tables, f"Bảng {table} chưa được đăng ký trong metadata")

    def test_model_instantiation_without_database_access(self):
        # Identity
        user = identity_models.User(email="patient@meditwin.vn", display_name="Nguyen Van A")
        self.assertEqual(user.display_name, "Nguyen Van A")

        # Inventory
        lot = inventory_models.StockLot(
            cabinet_id="cab_1",
            drug_name_snapshot="Paracetamol 500mg",
            unit="viên",
            source_type="self_purchased"
        )
        self.assertEqual(lot.source_type, "self_purchased")

        # Medication
        rule = medication_models.ScheduleRule(
            profile_id="prof_1",
            drug_name_snapshot="Paracetamol 500mg",
            dose_amount=1.0,
            dose_unit="viên",
            recurrence_type="daily",
            start_date=inventory_models.date(2026, 9, 21),
            meal_relation="after"
        )
        self.assertEqual(rule.recurrence_type, "daily")
