"""Grant the notification worker access to its runtime tables."""

from pathlib import Path

from alembic import op

revision = 'system_0006'
down_revision = 'system_0005'
branch_labels = None
depends_on = None


def execute(filename):
    path = Path(__file__).resolve().parents[3] / 'sql' / 'system' / filename
    with op.get_bind().connection.driver_connection.cursor() as cursor:
        cursor.execute(path.read_text(encoding='utf-8'))


def upgrade():
    execute('006_notification_worker.sql')


def downgrade():
    execute('006_notification_worker.down.sql')
