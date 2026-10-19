import os
import unittest
from pathlib import Path

from app.core.config import settings


class TestTask01Environment(unittest.TestCase):
    """Kiểm tra điều kiện tiên quyết về môi trường và cấu hình (TASK-BE-01)."""

    def test_settings_and_constants_defined(self):
        self.assertIsNotNone(settings.SYSTEM_DATABASE_URL)
        self.assertIsNotNone(settings.DRUG_DATABASE_URL)
        self.assertIsNotNone(settings.REDIS_URL)
        self.assertEqual(settings.CAREGIVER_ALERT_COOLDOWN_SECONDS, 14400)
        self.assertEqual(settings.SECONDARY_REMINDER_DELAY_MINUTES, 20)
        self.assertEqual(settings.SECONDARY_REMINDER_MAX_ATTEMPTS, 3)

    def test_database_migrations_directory_exists(self):
        db_dir = Path(__file__).resolve().parents[2] / "database"
        self.assertTrue((db_dir / "migrations").is_dir())
        self.assertTrue((db_dir / "sql" / "system" / "001_initial.sql").is_file())
        self.assertTrue((db_dir / "sql" / "drug" / "001_initial.sql").is_file())
        self.assertTrue((db_dir / "sqlite" / "migrations").is_dir())
