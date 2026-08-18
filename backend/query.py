"""
query.py — Module truy vấn database

Cung cấp các hàm để:
  1. Lấy danh sách thuốc (dùng cho fuzzy matching tên)
  2. Lấy hạn sử dụng các lô thuốc trong kho phòng khám
  3. Lấy công dụng của thuốc

Quy tắc quan trọng:
  - Tất cả hàm trả về list hoặc None — KHÔNG raise exception
  - Nếu không có dữ liệu, trả về list rỗng [] hoặc None
  - Tầng trên (response_builder.py) chịu trách nhiệm xử lý trường hợp rỗng
"""

from sqlalchemy.orm import Session
from sqlalchemy import select, and_
from models import Drug, ActiveIngredient, DrugIngredient, Indication, MedicineCabinet, CabinetItem


def get_all_drug_candidates(db: Session) -> list[dict]:
    """
    Lấy toàn bộ thuốc + hoạt chất từ DB để phục vụ fuzzy matching.
    
    Returns:
        List[dict] với keys: drug_id, brand_name, ingredient_name, inn_name
    """
    results = []
    
    # Query DRUG join DRUG_INGREDIENT join ACTIVE_INGREDIENT (LEFT JOIN để lấy cả thuốc chưa có hoạt chất)
    stmt = (
        select(
            Drug.DrugID,
            Drug.BrandName,
            ActiveIngredient.IngredientName,
            ActiveIngredient.INNName
        )
        .outerjoin(DrugIngredient, Drug.DrugID == DrugIngredient.DrugID)
        .outerjoin(ActiveIngredient, DrugIngredient.IngredientID == ActiveIngredient.IngredientID)
    )
    
    rows = db.execute(stmt).fetchall()
    
    seen_drug_ids = set()
    for row in rows:
        drug_id, brand_name, ingredient_name, inn_name = row
        
        # Nếu thuốc này chưa có trong kết quả, thêm mới
        if drug_id not in seen_drug_ids:
            results.append({
                "drug_id": drug_id,
                "brand_name": brand_name,
                "ingredient_name": ingredient_name,
                "inn_name": inn_name,
            })
            seen_drug_ids.add(drug_id)
        else:
            # Thuốc đã có, cập nhật thêm tên hoạt chất (nếu chưa có)
            for r in results:
                if r["drug_id"] == drug_id:
                    if not r.get("ingredient_name") and ingredient_name:
                        r["ingredient_name"] = ingredient_name
                    if not r.get("inn_name") and inn_name:
                        r["inn_name"] = inn_name
                    break
    
    return results


def get_clinic_cabinet_id(db: Session) -> int | None:
    """
    Lấy CabinetID của kho thuốc phòng khám (CabinetType = 'clinic').
    
    Returns:
        CabinetID nếu tồn tại, None nếu chưa có kho phòng khám.
    """
    stmt = select(MedicineCabinet.CabinetID).where(
        MedicineCabinet.CabinetType == "clinic"
    ).limit(1)
    
    result = db.execute(stmt).scalar_one_or_none()
    return result


def get_drug_expiry(drug_id: int, db: Session) -> list[dict]:
    """
    Lấy danh sách các lô thuốc còn tồn kho của phòng khám,
    sắp xếp theo ExpiryDate tăng dần (lô sắp hết hạn nhất đứng đầu).
    
    Args:
        drug_id: ID của thuốc cần tra cứu
        db: SQLAlchemy Session
    
    Returns:
        List[dict] với keys: lot_number, quantity, unit, expiry_date, notes
        Trả về [] nếu không có dữ liệu (không raise exception).
    """
    cabinet_id = get_clinic_cabinet_id(db)
    if cabinet_id is None:
        return []  # Kho phòng khám chưa được tạo
    
    stmt = (
        select(
            CabinetItem.LotNumber,
            CabinetItem.Quantity,
            CabinetItem.Unit,
            CabinetItem.ExpiryDate,
            CabinetItem.Notes,
            CabinetItem.DrugName
        )
        .where(
            and_(
                CabinetItem.CabinetID == cabinet_id,
                CabinetItem.DrugID == drug_id
            )
        )
        .order_by(CabinetItem.ExpiryDate.asc())  # Lô gần hết hạn nhất đứng đầu
    )
    
    rows = db.execute(stmt).fetchall()
    
    results = []
    for row in rows:
        lot_number, quantity, unit, expiry_date, notes, drug_name = row
        results.append({
            "lot_number": lot_number,
            "quantity": quantity,
            "unit": unit,
            "expiry_date": expiry_date,
            "notes": notes,
            "drug_name": drug_name,
        })
    
    return results


def get_drug_usage(drug_id: int, db: Session) -> list[str]:
    """
    Lấy danh sách nội dung công dụng (Content) từ bảng INDICATION.
    
    Args:
        drug_id: ID của thuốc cần tra cứu
        db: SQLAlchemy Session
    
    Returns:
        List[str] chứa các chuỗi mô tả công dụng.
        Trả về [] nếu không có dữ liệu (không raise exception).
    """
    stmt = (
        select(Indication.Content)
        .where(Indication.DrugID == drug_id)
    )
    
    rows = db.execute(stmt).fetchall()
    return [row[0] for row in rows]


def get_drug_by_id(drug_id: int, db: Session) -> dict | None:
    """
    Lấy thông tin cơ bản của thuốc theo ID.
    
    Returns:
        dict với keys: drug_id, brand_name, dosage_form, manufacturer
        Hoặc None nếu không tìm thấy.
    """
    stmt = select(
        Drug.DrugID,
        Drug.BrandName,
        Drug.DosageForm,
        Drug.Manufacturer,
        Drug.Unit,
    ).where(Drug.DrugID == drug_id)
    
    row = db.execute(stmt).fetchone()
    if row is None:
        return None
    
    return {
        "drug_id": row[0],
        "brand_name": row[1],
        "dosage_form": row[2],
        "manufacturer": row[3],
        "unit": row[4],
    }
