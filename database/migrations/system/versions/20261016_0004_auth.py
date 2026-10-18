"""Persistent password credentials and dedicated server-only authentication role."""
from pathlib import Path

from alembic import op

revision = "system_0004"
down_revision = "system_0003"
branch_labels = None
depends_on = None


def _execute(filename):
    path = Path(__file__).resolve().parents[3] / "sql" / "system" / filename
    with op.get_bind().connection.driver_connection.cursor() as cursor:
        cursor.execute(path.read_text(encoding="utf-8"))


def upgrade():
    _execute("004_auth.sql")


def downgrade():
    _execute("004_auth.down.sql")
