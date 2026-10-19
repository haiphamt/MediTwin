"""Real reports, topic lifecycle and doctor evidence with administrator RLS."""
from pathlib import Path
from alembic import op

revision = "system_0005"
down_revision = "system_0004"
branch_labels = None
depends_on = None


def execute(filename):
    path = Path(__file__).resolve().parents[3] / "sql" / "system" / filename
    with op.get_bind().connection.driver_connection.cursor() as cursor:
        cursor.execute(path.read_text(encoding="utf-8"))


def upgrade():
    execute("005_forum_moderation.sql")


def downgrade():
    execute("005_forum_moderation.down.sql")
