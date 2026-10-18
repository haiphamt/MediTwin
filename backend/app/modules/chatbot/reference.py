"""Clinic-maintained drug notes: a fallback tier below the verified Drug DB.

Rows here are NOT evidence-reviewed; the chatbot always labels them as such.
Seed with `python -m app.modules.chatbot.seed_reference <old clinic_chatbot.db>`.
"""

from sqlalchemy import Column, Integer, String, Text, select
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.core.database import Base
from app.modules.chatbot.normalizer import find_best_drug_match, normalize


class DrugReference(Base):
    __tablename__ = "drug_references"

    id = Column(Integer, primary_key=True, autoincrement=True)
    drug_name = Column(String(255), nullable=False)
    topic = Column(String(30), nullable=False, default="indication")  # keys of service.TOPICS
    content = Column(Text, nullable=False)
    note = Column(String(255), nullable=True)


def find_reference(db: Session, entity: str, topics: list[str]) -> list[DrugReference]:
    try:
        rows = list(db.scalars(select(DrugReference).where(DrugReference.topic.in_(topics))))
    except SQLAlchemyError:  # table absent (e.g. PostgreSQL System DB not migrated)
        db.rollback()
        return []
    # Brand word first ("Panadol 500mg" -> the single "Panadol ..." entry); fuzzy match otherwise.
    head = normalize(entity).split()[:1]
    names = {normalize(row.drug_name) for row in rows if normalize(row.drug_name).split()[:1] == head}
    if len(names) == 1:
        name = names.pop()
    else:
        best = find_best_drug_match(entity, [{"brand_name": row.drug_name} for row in rows])
        if best is None:
            return []
        name = normalize(best["brand_name"])
    return [row for row in rows if normalize(row.drug_name) == name]
