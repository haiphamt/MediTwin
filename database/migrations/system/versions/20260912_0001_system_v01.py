"""Create the MediTwin System DB v0.1 schema."""

from pathlib import Path

from alembic import op


revision = "system_0001"
down_revision = None
branch_labels = None
depends_on = None


def _execute(filename: str) -> None:
    sql_path = Path(__file__).resolve().parents[3] / "sql" / "system" / filename
    connection = op.get_bind().connection.driver_connection
    with connection.cursor() as cursor:
        cursor.execute(sql_path.read_text(encoding="utf-8"))


def upgrade() -> None:
    _execute("001_initial.sql")


def downgrade() -> None:
    _execute("001_initial.down.sql")

