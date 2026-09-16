# MediTwin database package

This directory is the executable source of truth for MediTwin's three databases.
The older SQL files under `docs/` remain design references only.

## Documentation

Read [`DATABASE_DOCUMENTATION.md`](DATABASE_DOCUMENTATION.md) for the complete
database document: ownership boundaries, all three schemas, triggers, RLS,
offline sync, Kthy ETL adapter, provenance/evidence rules, migration, testing and
operations. The focused references remain available here:

- [`ARCHITECTURE.md`](ARCHITECTURE.md) — design boundaries and sync protocol
- [`OPERATIONS.md`](OPERATIONS.md) — deployment, backup/restore, roles and incident runbook

## Databases

| Database | Technology | Purpose |
| --- | --- | --- |
| System DB | PostgreSQL 16 | Accounts, health profiles, prescriptions, schedules, intake, inventory, sharing, sync and audit |
| Drug DB | PostgreSQL 16 + pgvector | Versioned reference drugs, evidence, search and release metadata |
| Local DB | SQLite 3 | Offline subset, mutation queue and monotonic sync cursor |

## Quick start

Copy `.env.example` to `.env`, then run from this directory:

```powershell
docker compose up -d system-db drug-db
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
.\.venv\Scripts\python manage.py upgrade all
.\.venv\Scripts\python manage.py seed all
.\.venv\Scripts\python -m unittest discover -s tests -v
```

To run the PostgreSQL integration tests as well:

```powershell
$env:RUN_POSTGRES_TESTS = "1"
.\.venv\Scripts\python -m unittest discover -s tests -v
```

Use `python manage.py current all` to inspect migration versions and
`python manage.py downgrade <system|drug>` to roll a database back one revision.
Production deployment, backup/restore drills, role separation, and monitoring are
covered in [`OPERATIONS.md`](OPERATIONS.md) and summarized in
[`DATABASE_DOCUMENTATION.md`](DATABASE_DOCUMENTATION.md).

## Design rules

- Alembic migrations are authoritative for both PostgreSQL databases.
- SQLite migrations are applied in filename order and recorded in
  `local_schema_migrations`.
- All syncable records use UUID identifiers, `row_version`, `updated_at` and
  `deleted_at`.
- Inventory lots use `source_type` to keep prescription stock separate from
  self-purchased stock. A prescription lot must reference its exact
  `prescription_item_id`; self-purchased stock must not reference one.
- The client pushes idempotent mutations identified by `(device_id, mutation_id)`.
- The server pull cursor is `sync.change_feed.server_seq`, never a timestamp.
- Medical intake and stock movements are append-only. Corrections are new events.
- Triggers maintain technical invariants, audit trails and sync feeds. Scheduled
  work such as reminders, invitation expiry and missed-dose classification belongs
  to workers, not triggers.
- System DB never creates a cross-database foreign key to Drug DB. User-facing
  records retain a drug name/strength snapshot plus the Drug DB release ID.

Implementation details and the backend/UI contract are recorded in
[`reports/2026-09-16-stock-source-separation.md`](reports/2026-09-16-stock-source-separation.md).

## Drug data import boundary

The companion `medi-drug-database` repository contains the guarded
`meditwin-v01-adapter`. Its target contract is the `drug_0001` migration here. The
adapter may write only through an ETL credential and follows this promotion path:

```text
reviewed source manifest -> ingest.raw_records -> quarantine or drug_core
clinical text -> evidence document version + exact span -> clinical.claims
reviewed release -> release.release_items
```

Source rows without verified licensing/provenance, fixture-looking rows, and
clinical statements without exact evidence spans must not be published. A successful
ingest batch is still not a public release; publishing a release is a separate
reviewed operation.

## Request context

Before a System DB transaction, the API should set transaction-local context:

```sql
SET LOCAL app.user_id = '00000000-0000-0000-0000-000000000000';
SET LOCAL app.device_id = '00000000-0000-0000-0000-000000000000';
SET LOCAL app.request_id = 'request-or-trace-id';
```

Audit and sync triggers read this context. The API must connect as a login role
that inherits `meditwin_system_app`; migration and worker credentials must be
separate.

## SQLite remote apply

The mobile app must bracket a server pull in one transaction:

```sql
UPDATE sync_runtime SET suppress_outbox = 1 WHERE singleton_id = 1;
-- apply remote rows with their server row_version
UPDATE sync_runtime SET suppress_outbox = 0 WHERE singleton_id = 1;
```

On application startup, reset `suppress_outbox` to zero. Authentication tokens are
not stored in SQLite; use Android Keystore/iOS Keychain via secure storage.
