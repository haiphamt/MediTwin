"""Let family members grant, and lose on exit, caregiver access."""

from pathlib import Path

from alembic import op

revision = 'system_0008'
down_revision = 'system_0007'
branch_labels = None
depends_on = None


def execute(filename):
    path = Path(__file__).resolve().parents[3] / 'sql' / 'system' / filename
    with op.get_bind().connection.driver_connection.cursor() as cursor:
        cursor.execute(path.read_text(encoding='utf-8'))


def upgrade():
    execute('008_family_caregivers.sql')


def downgrade():
    execute('008_family_caregivers.down.sql')
