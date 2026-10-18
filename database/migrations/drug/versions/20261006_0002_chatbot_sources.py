"""Expose reference provenance to the read-only chatbot role."""

from alembic import op


revision = "drug_0002"
down_revision = "drug_0001"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""
        CREATE VIEW drug_core.reference_sources AS
        SELECT id, code, name, base_uri, license_name, trust_level, active
        FROM ingest.sources;
        GRANT SELECT ON drug_core.reference_sources TO meditwin_drug_reader;
        GRANT USAGE ON SCHEMA maintenance TO meditwin_drug_reader;
        GRANT EXECUTE ON FUNCTION maintenance.normalize_text(text) TO meditwin_drug_reader;
    """)


def downgrade() -> None:
    op.execute("DROP VIEW drug_core.reference_sources")
