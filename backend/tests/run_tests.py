import sys
import os
from pathlib import Path

# Add backend directory to sys.path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import unittest
from datetime import date, timedelta
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.main import app
from app.core.database import Base, get_db

from sqlalchemy.pool import StaticPool

SQLALCHEMY_DATABASE_URL = "sqlite:///:memory:"
engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


app.dependency_overrides[get_db] = override_get_db


class TestCabinetAPI(unittest.TestCase):

    def setUp(self):
        Base.metadata.create_all(bind=engine)
        self.client = TestClient(app)

    def tearDown(self):
        Base.metadata.drop_all(bind=engine)

    def test_01_create_cabinet(self):
        res = self.client.post("/api/v1/cabinets", json={
            "cabinet_type": "PERSONAL",
            "cabinet_name": "Tủ thuốc Cá Nhân Tiền Lê",
            "owner_user_id": "user-001"
        })
        self.assertEqual(res.status_code, 201)
        data = res.json()
        self.assertEqual(data["cabinet_name"], "Tủ thuốc Cá Nhân Tiền Lê")
        self.assertIn("cabinet_id", data)

    def test_02_add_and_get_cabinet_item(self):
        cab_res = self.client.post("/api/v1/cabinets", json={
            "cabinet_type": "FAMILY",
            "cabinet_name": "Tủ thuốc Gia Đình",
            "owner_family_id": "fam-001"
        })
        cab_id = cab_res.json()["cabinet_id"]

        item_res = self.client.post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Panadol Extra 500mg",
            "type": "OTC",
            "quantity": 10,
            "unit": "viên",
            "dosage": "500mg",
            "shape": "pill",
            "color_hex": "#5B8DEF",
            "min_quantity_warning": 3,
            "expiry_date": (date.today() + timedelta(days=60)).isoformat()
        })
        self.assertEqual(item_res.status_code, 201)
        item_data = item_res.json()
        self.assertEqual(item_data["drug_name"], "Panadol Extra 500mg")
        self.assertEqual(item_data["quantity"], 10)

        list_res = self.client.get(f"/api/v1/cabinets/{cab_id}/items")
        self.assertEqual(list_res.status_code, 200)
        self.assertEqual(len(list_res.json()), 1)

    def test_03_stepper_quantity_adjustment(self):
        cab_res = self.client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
        cab_id = cab_res.json()["cabinet_id"]
        item_res = self.client.post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Efferalgan 500mg",
            "quantity": 5
        })
        item_id = item_res.json()["cabinet_item_id"]

        plus_res = self.client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": 1})
        self.assertEqual(plus_res.status_code, 200)
        self.assertEqual(plus_res.json()["quantity"], 6)

        plus10_res = self.client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": 10})
        self.assertEqual(plus10_res.status_code, 200)
        self.assertEqual(plus10_res.json()["quantity"], 16)

        minus_res = self.client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": -1})
        self.assertEqual(minus_res.status_code, 200)
        self.assertEqual(minus_res.json()["quantity"], 15)

        err_res = self.client.patch(f"/api/v1/cabinets/items/{item_id}/quantity", json={"delta": -100})
        self.assertEqual(err_res.status_code, 400)

    def test_04_auto_deduct_on_intake(self):
        cab_res = self.client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
        cab_id = cab_res.json()["cabinet_id"]
        item_res = self.client.post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Vitamin C 1000mg",
            "quantity": 20
        })
        item_id = item_res.json()["cabinet_item_id"]

        deduct_res = self.client.post(f"/api/v1/cabinets/items/{item_id}/auto-deduct", json={
            "dose_amount": 2,
            "notes": "Đã uống 2 viên lúc 08:00 sáng"
        })
        self.assertEqual(deduct_res.status_code, 200)
        self.assertEqual(deduct_res.json()["quantity"], 18)

        tx_res = self.client.get(f"/api/v1/cabinets/items/{item_id}/transactions")
        self.assertEqual(tx_res.status_code, 200)
        self.assertGreaterEqual(len(tx_res.json()), 2)

    def test_05_import_prescription(self):
        cab_res = self.client.post("/api/v1/cabinets", json={"cabinet_name": "Test Cabinet"})
        cab_id = cab_res.json()["cabinet_id"]

        import_res = self.client.post("/api/v1/cabinets/import-prescription", json={
            "prescription_id": "presc-999",
            "cabinet_id": cab_id,
            "items": [
                {"drug_name": "Amoxicillin 500mg", "quantity": 14, "unit": "viên", "dosage": "500mg"},
                {"drug_name": "Paracetamol 500mg", "quantity": 10, "unit": "viên", "dosage": "500mg"}
            ]
        })
        self.assertEqual(import_res.status_code, 201)
        self.assertEqual(len(import_res.json()), 2)

    def test_06_cabinet_alerts(self):
        cab_res = self.client.post("/api/v1/cabinets", json={"cabinet_name": "Alerts Cabinet"})
        cab_id = cab_res.json()["cabinet_id"]

        client_post = self.client.post

        client_post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Low Stock Med",
            "quantity": 2,
            "min_quantity_warning": 5
        })

        client_post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Expired Med",
            "quantity": 10,
            "expiry_date": (date.today() - timedelta(days=10)).isoformat()
        })

        client_post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Expiring Soon Med",
            "quantity": 10,
            "expiry_date": (date.today() + timedelta(days=10)).isoformat()
        })

        alerts_res = self.client.get(f"/api/v1/cabinets/{cab_id}/alerts")
        self.assertEqual(alerts_res.status_code, 200)
        data = alerts_res.json()
        self.assertEqual(len(data["low_stock_items"]), 1)
        self.assertEqual(len(data["expired_items"]), 1)
        self.assertEqual(len(data["expiring_soon_items"]), 1)

    def test_07_consent_invitation_workflow(self):
        # 1. User A creates cabinet
        cab_res = self.client.post("/api/v1/cabinets", json={
            "cabinet_type": "PERSONAL",
            "cabinet_name": "Tủ thuốc Bố",
            "owner_user_id": "user-A"
        })
        cab_id = cab_res.json()["cabinet_id"]

        # 2. User A sends invitation to User B (Selective sharing + PENDING consent)
        invite_res = self.client.post("/api/v1/cabinets/shares/invite", json={
            "grantor_user_id": "user-A",
            "grantee_user_id": "user-B",
            "cabinet_id": cab_id,
            "can_manage": False,
            "notify_missed_dose": True
        })
        self.assertEqual(invite_res.status_code, 201)
        share_data = invite_res.json()
        share_id = share_data["share_id"]
        self.assertEqual(share_data["status"], "PENDING")

        # 3. User B should NOT see cabinet before ACCEPTing
        shared_before = self.client.get("/api/v1/cabinets/shared-with-me?user_id=user-B").json()
        self.assertEqual(len(shared_before), 0)

        # 4. User B gets pending invitation list
        pending_list = self.client.get("/api/v1/cabinets/shares/pending?user_id=user-B").json()
        self.assertEqual(len(pending_list), 1)

        # 5. User B accepts the invitation
        respond_res = self.client.post(f"/api/v1/cabinets/shares/{share_id}/respond", json={"response": "ACCEPT"})
        self.assertEqual(respond_res.status_code, 200)
        self.assertEqual(respond_res.json()["status"], "ACCEPTED")

        # 6. User B now sees the shared cabinet!
        shared_after = self.client.get("/api/v1/cabinets/shared-with-me?user_id=user-B").json()
        self.assertEqual(len(shared_after), 1)
        self.assertEqual(shared_after[0]["status"], "ACCEPTED")

    def test_08_missed_dose_alert_for_caregiver(self):
        # Setup: Bố (User A) has a prescription medicine 'Amlodipin'
        cab_res = self.client.post("/api/v1/cabinets", json={
            "cabinet_type": "PERSONAL",
            "cabinet_name": "Tủ thuốc Bố",
            "owner_user_id": "user-A-patient"
        })
        cab_id = cab_res.json()["cabinet_id"]

        self.client.post(f"/api/v1/cabinets/{cab_id}/items", json={
            "drug_name": "Amlodipin 5mg",
            "type": "PRESCRIPTION",
            "quantity": 30
        })

        # User A invites User B (caregiver) and accepts
        invite_res = self.client.post("/api/v1/cabinets/shares/invite", json={
            "grantor_user_id": "user-A-patient",
            "grantee_user_id": "user-B-caregiver",
            "cabinet_id": cab_id,
            "notify_missed_dose": True
        })
        share_id = invite_res.json()["share_id"]
        self.client.post(f"/api/v1/cabinets/shares/{share_id}/respond", json={"response": "ACCEPT"})

        # User B queries missed dose alerts (Bố hasn't confirmed taking medicine today)
        alerts_res = self.client.get("/api/v1/cabinets/shared/missed-doses?caregiver_user_id=user-B-caregiver")
        self.assertEqual(alerts_res.status_code, 200)
        alerts = alerts_res.json()
        self.assertEqual(len(alerts), 1)
        self.assertIn("CHƯA UỐNG THUỐC", alerts[0]["alert_message"])


if __name__ == "__main__":
    unittest.main()
