# Database operations runbook

This runbook covers the System PostgreSQL database, Drug PostgreSQL database,
and mobile SQLite database introduced in contract v0.1.

## Deployment order

1. Back up both PostgreSQL databases and record the backup SHA-256.
2. Apply the Drug DB migration, then run its contract tests.
3. Apply the System DB migration, then run its contract tests.
4. Deploy API code that understands the new schema.
5. Ship SQLite migrations with the mobile application. The client applies them in
   numeric filename order inside a transaction before opening normal screens.
6. Enable workers only after their schema and API version are healthy.

Never publish a Drug DB release in the same step as ingestion. Inspect quarantine,
evidence coverage, and release membership first.

## Backup and restore

Use custom-format PostgreSQL backups so individual schemas/tables can be inspected:

```powershell
pg_dump --format=custom --no-owner --file system-db.dump $env:SYSTEM_DATABASE_URL
pg_dump --format=custom --no-owner --file drug-db.dump $env:DRUG_DATABASE_URL
Get-FileHash system-db.dump,drug-db.dump -Algorithm SHA256
```

Restore into newly created drill databases, never over a running production DB:

```powershell
createdb $env:SYSTEM_RESTORE_DATABASE
pg_restore --exit-on-error --no-owner --dbname $env:SYSTEM_RESTORE_DATABASE system-db.dump
createdb $env:DRUG_RESTORE_DATABASE
pg_restore --exit-on-error --no-owner --dbname $env:DRUG_RESTORE_DATABASE drug-db.dump
```

After restore, run `python manage.py current all`, contract tests, row-count
reconciliation, and a sample search/intake transaction. Record recovery time and
recovery point; an untested backup is not a recovery plan.

SQLite is user/offline state, not a server backup. Let the app finish pushing its
mutation queue before device migration. Authentication secrets remain in OS secure
storage and must not enter SQLite backups.

## Least-privilege roles

- API login inherits `meditwin_system_app`; it does not own schemas.
- background worker login inherits `meditwin_system_worker`.
- Drug read API inherits `meditwin_drug_reader`.
- ETL login inherits `meditwin_drug_etl`.
- release automation inherits `meditwin_drug_publisher` only during a reviewed
  publication job.
- migration credentials are stored separately and are never used by the app.

Rotate credentials after demonstrations that used shared development secrets.

## Health and reconciliation queries

```sql
-- System DB: sync lag and failed notifications
SELECT max(server_seq) AS latest_server_seq FROM sync.change_feed;
SELECT status, count(*) FROM notification.outbox GROUP BY status;
SELECT count(*) AS unresolved_conflicts FROM sync.conflicts WHERE resolved_at IS NULL;

-- Drug DB: ingest quality and evidence gate
SELECT status, count(*) FROM ingest.batches GROUP BY status;
SELECT rule_code, severity, count(*)
FROM ingest.quarantine WHERE resolved_at IS NULL
GROUP BY rule_code, severity ORDER BY severity, rule_code;
SELECT count(*) AS claims_without_evidence
FROM clinical.claims c
WHERE NOT EXISTS (
  SELECT 1 FROM clinical.claim_evidence ce WHERE ce.claim_id = c.id
);
```

Alert on a growing notification failure count, unresolved sync conflicts, failed
ingest batches, or any committed claim without evidence. Track database size,
connection saturation, replication/backup freshness, slow queries, lock waits, and
autovacuum health through the PostgreSQL monitoring stack used by the deployment.

## Incident rules

- Preserve append-only intake, stock, audit, and raw-ingest evidence. Correct with a
  compensating event; do not edit history.
- Pause Drug DB publication if provenance or licensing is disputed. Existing
  published releases remain immutable while a corrected release is prepared.
- If a bad client mutation repeats, retain the `(device_id, mutation_id)` result so
  retries stay idempotent.
- If a migration fails, stop rollout, capture logs, restore into a new database, and
  diagnose before retrying. Do not use an improvised destructive rollback.
