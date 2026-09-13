from __future__ import annotations

import argparse
import os
import sqlite3
from pathlib import Path

from alembic import command
from alembic.config import Config
from sqlalchemy import create_engine


ROOT = Path(__file__).resolve().parent
DEFAULT_URLS = {
    "system": "postgresql+psycopg://meditwin:meditwin_dev@localhost:55432/meditwin_system",
    "drug": "postgresql+psycopg://meditwin:meditwin_dev@localhost:55433/meditwin_drug",
}


def alembic_config(target: str) -> Config:
    config = Config(str(ROOT / f"alembic-{target}.ini"))
    env_key = f"{target.upper()}_DB_URL"
    config.set_main_option("sqlalchemy.url", os.getenv(env_key, DEFAULT_URLS[target]))
    return config


def migrate_sqlite(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(path)
    try:
        connection.execute("PRAGMA foreign_keys = ON")
        connection.execute(
            "CREATE TABLE IF NOT EXISTS local_schema_migrations "
            "(version TEXT PRIMARY KEY, applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
        )
        for migration in sorted((ROOT / "sqlite" / "migrations").glob("*.sql")):
            applied = connection.execute(
                "SELECT 1 FROM local_schema_migrations WHERE version = ?", (migration.name,)
            ).fetchone()
            if applied:
                continue
            connection.executescript(migration.read_text(encoding="utf-8"))
            connection.execute(
                "INSERT INTO local_schema_migrations(version) VALUES (?)", (migration.name,)
            )
            connection.commit()
            print(f"Applied SQLite migration {migration.name}")
    finally:
        connection.close()


def execute_postgres_sql(target: str, filename: str) -> None:
    url = os.getenv(f"{target.upper()}_DB_URL", DEFAULT_URLS[target])
    engine = create_engine(url)
    raw_connection = engine.raw_connection()
    try:
        with raw_connection.cursor() as cursor:
            cursor.execute((ROOT / "seed" / filename).read_text(encoding="utf-8"))
        raw_connection.commit()
        print(f"Seeded {target} database")
    finally:
        raw_connection.close()
        engine.dispose()


def seed_sqlite(path: Path) -> None:
    if not path.exists():
        migrate_sqlite(path)
    with sqlite3.connect(path) as connection:
        connection.execute("PRAGMA foreign_keys = ON")
        connection.executescript((ROOT / "seed" / "local_demo.sql").read_text(encoding="utf-8"))
    print(f"Seeded SQLite database at {path}")


def main() -> None:
    parser = argparse.ArgumentParser(description="MediTwin database migration manager")
    parser.add_argument("action", choices=("upgrade", "current", "downgrade", "seed"))
    parser.add_argument("target", choices=("system", "drug", "local", "all"))
    parser.add_argument("--sqlite-path", type=Path, default=ROOT / ".local" / "meditwin.db")
    args = parser.parse_args()

    targets = ("system", "drug", "local") if args.target == "all" else (args.target,)
    for target in targets:
        if target == "local":
            if args.action == "upgrade":
                migrate_sqlite(args.sqlite_path)
            elif args.action == "seed":
                seed_sqlite(args.sqlite_path)
            elif args.action == "current":
                if not args.sqlite_path.exists():
                    print("SQLite: not initialized")
                else:
                    with sqlite3.connect(args.sqlite_path) as connection:
                        rows = connection.execute(
                            "SELECT version, applied_at FROM local_schema_migrations ORDER BY version"
                        ).fetchall()
                    print(f"SQLite: {rows}")
            else:
                raise SystemExit("SQLite downgrade is intentionally not automatic; restore from backup.")
            continue

        config = alembic_config(target)
        if args.action == "seed":
            execute_postgres_sql(target, f"{target}_demo.sql")
        elif args.action == "upgrade":
            command.upgrade(config, "head")
        elif args.action == "current":
            command.current(config)
        else:
            command.downgrade(config, "-1")


if __name__ == "__main__":
    main()
