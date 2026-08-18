"""
test_query.py — Test module truy vấn database (query.py)
"""

import pytest
from query import get_drug_expiry, get_drug_usage, get_drug_by_id, get_all_drug_candidates


class TestGetDrugExpiry:
    """Test hàm get_drug_expiry."""

    def test_drug_with_two_lots_returns_nearest_expiry_first(self, db_session):
        """
        Test case 6: Thuốc có nhiều lô → trả về đúng lô sắp hết hạn nhất.
        Panadol (DrugID=1) có 2 lô: PN-LOT-A hết hạn 30/6/2025, PN-LOT-B hết hạn 31/12/2026.
        Phải trả lô A trước vì hạn sớm hơn.
        """
        db = db_session()
        try:
            lots = get_drug_expiry(drug_id=1, db=db)
            assert len(lots) == 2, "Phải có đúng 2 lô Panadol"
            # Lô đầu tiên phải là lô gần hết hạn nhất
            assert lots[0]["lot_number"] == "PN-LOT-A", "Lô A phải đứng đầu (hạn sớm hơn)"
            assert lots[1]["lot_number"] == "PN-LOT-B"
        finally:
            db.close()

    def test_drug_not_in_stock_returns_empty_list(self, db_session):
        """
        Test case: Thuốc không có tồn kho → trả về list rỗng (không lỗi).
        Losec (DrugID=4) không có dòng nào trong CABINET_ITEM.
        """
        db = db_session()
        try:
            lots = get_drug_expiry(drug_id=4, db=db)
            assert lots == [], "Phải trả về list rỗng khi không có tồn kho"
        finally:
            db.close()

    def test_nonexistent_drug_id_returns_empty_list(self, db_session):
        """Test case 2 (query layer): DrugID không tồn tại → list rỗng, không raise exception."""
        db = db_session()
        try:
            lots = get_drug_expiry(drug_id=9999, db=db)
            assert lots == []
        finally:
            db.close()

    def test_single_lot_drug(self, db_session):
        """Thuốc có đúng 1 lô → trả về list có 1 phần tử."""
        db = db_session()
        try:
            lots = get_drug_expiry(drug_id=2, db=db)  # Amoxil
            assert len(lots) == 1
            assert lots[0]["lot_number"] == "AX-001"
            assert lots[0]["quantity"] == 120
        finally:
            db.close()


class TestGetDrugUsage:
    """Test hàm get_drug_usage."""

    def test_drug_with_usages_returns_all(self, db_session):
        """Test case 1 (usage): Thuốc có công dụng → trả về danh sách đúng."""
        db = db_session()
        try:
            usages = get_drug_usage(drug_id=1, db=db)  # Panadol có 2 công dụng
            assert len(usages) == 2
            assert all(isinstance(u, str) for u in usages)
        finally:
            db.close()

    def test_nonexistent_drug_returns_empty_list(self, db_session):
        """Test case 2 (usage): DrugID không tồn tại → list rỗng."""
        db = db_session()
        try:
            usages = get_drug_usage(drug_id=9999, db=db)
            assert usages == []
        finally:
            db.close()


class TestGetAllDrugCandidates:
    """Test hàm lấy danh sách thuốc để fuzzy match."""

    def test_returns_all_drugs(self, db_session):
        """Phải trả về đúng số lượng thuốc đã seed."""
        db = db_session()
        try:
            candidates = get_all_drug_candidates(db)
            assert len(candidates) == 5, "Phải có 5 thuốc mẫu"
        finally:
            db.close()

    def test_each_candidate_has_required_keys(self, db_session):
        """Mỗi candidate phải có đủ các key cần thiết."""
        db = db_session()
        try:
            candidates = get_all_drug_candidates(db)
            for c in candidates:
                assert "drug_id" in c
                assert "brand_name" in c
        finally:
            db.close()
