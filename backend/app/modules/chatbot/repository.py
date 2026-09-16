from sqlalchemy import select
from sqlalchemy.orm import Session

from app.modules.cabinet.models import CabinetItem


def get_drug_candidates(db: Session) -> list[dict]:
    """Use the live MediTwin cabinet as the chatbot's drug vocabulary."""
    rows = db.execute(
        select(CabinetItem.drug_id, CabinetItem.drug_name)
        .where(CabinetItem.is_deleted.is_(False))
        .distinct()
    ).all()
    return [
        {"drug_id": drug_id, "brand_name": drug_name}
        for drug_id, drug_name in rows
        if drug_name
    ]
