"""Answer stock/expiry questions from the asking user's own cabinets only."""

import re
from datetime import date

from sqlalchemy import or_, select
from sqlalchemy.orm import Session, selectinload

from app.modules.inventory.models import StockLot as CabinetItem, Cabinet as MedicineCabinet
from app.modules.sharing.models import FamilyMember
from app.modules.health.models import Profile
from app.modules.chatbot.normalizer import find_best_drug_match, normalize

EXPIRY_PHRASES = (r"han su dung|han dung|het han|con han|\bhsd\b|ton kho|con bao nhieu|"
                  r"bao lau|\bcon\b|\bcua\b|\bthuoc\b|\bkhong\b|\bchua\b|\bla\b|\bco\b")
SOON_DAYS = 30


def _own_items(db: Session, user_id: str) -> list[CabinetItem]:
    families = select(FamilyMember.family_id).where(FamilyMember.user_id == user_id, FamilyMember.left_at.is_(None))
    profiles = select(Profile.id).where(Profile.owner_user_id == user_id, Profile.deleted_at.is_(None))
    stmt = (
        select(CabinetItem)
        .join(MedicineCabinet, MedicineCabinet.cabinet_id == CabinetItem.cabinet_id)
        .where(CabinetItem.deleted_at.is_(None), MedicineCabinet.deleted_at.is_(None),
               or_(MedicineCabinet.profile_id.in_(profiles), MedicineCabinet.family_id.in_(families)))
        .options(selectinload(CabinetItem.movements))
        .order_by(CabinetItem.expires_on.asc().nulls_last())
    )
    return list(db.scalars(stmt))


def find_stock(db: Session, user_id: str, message: str) -> list[CabinetItem]:
    """Items of the best-matching medicine in the user's cabinets (all lots)."""
    items = _own_items(db, user_id)
    query = re.sub(EXPIRY_PHRASES, " ", normalize(message))
    best = find_best_drug_match(query, [{"brand_name": item.drug_name} for item in items])
    if best is None:
        return []
    name = normalize(best["brand_name"])
    return [item for item in items if normalize(item.drug_name) == name]


def _status(expiry: date | None, language: str) -> str:
    vi = language != "en"
    if expiry is None:
        return "chưa ghi hạn dùng" if vi else "no expiry recorded"
    days = (expiry - date.today()).days
    if days < 0:
        return "ĐÃ HẾT HẠN" if vi else "EXPIRED"
    if days <= SOON_DAYS:
        return f"sắp hết hạn (còn {days} ngày)" if vi else f"expires soon ({days} days left)"
    return "còn hạn" if vi else "in date"


def format_stock(items: list[CabinetItem], language: str) -> str:
    vi = language != "en"
    if not items:
        return ("Tôi không tìm thấy thuốc này trong tủ thuốc của bạn. Hãy nhập tên thuốc như đã lưu trong Tủ thuốc."
                if vi else "I could not find this medicine in your cabinet. Enter the name as saved in your Medicine Cabinet.")
    lines = [(f"Tủ thuốc của bạn — {items[0].drug_name} (hạn gần nhất trước):" if vi
              else f"Your cabinet — {items[0].drug_name} (earliest expiry first):")]
    for item in items:
        when = item.expires_on.strftime("%d/%m/%Y") if item.expires_on else "—"
        lines.append(f"- {item.quantity:g} {item.unit}, {'HSD' if vi else 'expiry'} {when}: {_status(item.expires_on, language)}")
    lines.append("Hạn dùng lấy từ dữ liệu bạn đã nhập; hãy đối chiếu với bao bì thực tế." if vi
                 else "Expiry comes from what you entered; check it against the actual package.")
    return "\n".join(lines)
