"""Copy DRUG/INDICATION rows from the old standalone chatbot DB into drug_references."""

import sqlite3
import sys

from app.core.database import Base, SessionLocal, engine
from app.modules.chatbot.reference import DrugReference


def main(path: str) -> None:
    Base.metadata.create_all(bind=engine)
    source = sqlite3.connect(path)
    rows = source.execute(
        "SELECT d.BrandName, i.Content FROM DRUG d JOIN INDICATION i ON i.DrugID = d.DrugID"
    ).fetchall()
    with SessionLocal() as db:
        known = {(r.drug_name, r.content) for r in db.query(DrugReference)}
        new = [DrugReference(drug_name=n, topic="indication", content=c, note="clinic chatbot DB")
               for n, c in rows if (n, c) not in known]
        db.add_all(new)
        db.commit()
    print(f"Seeded {len(new)} rows ({len(rows) - len(new)} already present).")


if __name__ == "__main__":
    main(sys.argv[1])
