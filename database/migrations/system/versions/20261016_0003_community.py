"""Add the canonical community forum and private consultation schema."""
from pathlib import Path

from alembic import op

revision = "system_0003"
down_revision = "system_0002"
branch_labels = None
depends_on = None


def _execute(filename):
    sql_path = Path(__file__).resolve().parents[3] / "sql" / "system" / filename
    with op.get_bind().connection.driver_connection.cursor() as cursor:
        cursor.execute(sql_path.read_text(encoding="utf-8"))


def upgrade():
    _execute("003_community.sql")


def downgrade():
    _execute("003_community.down.sql")
