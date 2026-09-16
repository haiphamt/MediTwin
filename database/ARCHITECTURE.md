# Database architecture v0.1

## Ownership boundary

The architecture has three physical stores and no cross-database foreign key.

| Data | System PostgreSQL | Drug PostgreSQL | Local SQLite |
| --- | --- | --- | --- |
| Accounts, profiles and sharing | Authoritative | No | Authorized offline projection |
| Prescriptions, schedules and intake | Authoritative | No | Offline projection + mutation source |
| Inventory | Authoritative ledger | No | Offline projection + mutation source |
| Drug terminology and clinical claims | Logical IDs and immutable snapshots only | Authoritative | Versioned cache only |
| Audit | Authoritative server audit | ETL/release provenance | Local mutation history only |

The System DB stores a logical `drug_id`, the Drug DB release ID and a display
snapshot. It never assumes that the current Drug DB description is identical to
what the patient saw when a prescription was recorded.

## System PostgreSQL

Schemas:

- `identity`: users, devices and hashed refresh-token records.
- `sharing`: families, invitations, caregiver grants and explicit profile shares.
- `health`: profiles, medical documents, OCR staging and 24-hour AI consent.
- `medication`: prescriptions, recurrence rules, materialized dose occurrences
  and append-only intake events.
- `inventory`: cabinets, expiry/lot-aware stock and append-only stock movements.
- `notification`: transactional notification outbox.
- `sync`: idempotent client mutations, monotonic change feed and conflicts.
- `audit`: immutable row-level audit trail.

The `medication.record_intake` function is the only application entry point for
recording a taken/skipped dose. It validates actor/device context, classifies the
time window, inserts an idempotent intake event, updates the occurrence and
creates the stock movement in one transaction.

Inventory is separated by acquisition source at the lot level. A
`prescription` lot must reference the exact `medication.prescription_items` row;
a `self_purchased` lot must not reference one. Quantities remain per
`stock_lot_id`, so identical `drug_id` values from these two sources are never
implicitly merged. A prescribed intake defaults to a lot whose
`prescription_item_id` matches its schedule.

Application transactions must set `app.user_id`, `app.device_id` and
`app.request_id` with `SET LOCAL`. RLS uses this context as defense in depth.

## Drug PostgreSQL

Schemas follow the data lifecycle:

```text
ingest → drug_core / clinical / evidence → search → release
```

- Every raw row retains source, external ID, batch, payload and SHA-256.
- Product identity is stable; changing content creates a non-overlapping SCD2
  `product_version`.
- A deferred constraint requires every clinical claim to have an exact evidence
  span before commit.
- Search uses normalized Vietnamese-safe text and real trigram similarity.
- RAG chunks record document version, optional exact evidence span, content hash,
  embedding model and vector.
- Published releases and their membership are immutable.

The repository owned by Kthy is an upstream candidate source only. Importing its
schema or changing that repository requires owner approval. An adapter should map
an approved, provenance-verified release into these canonical tables; its legacy
`public.*` tables must not be copied into the System DB.

## Local SQLite

The local schema mirrors only data required for offline medication workflows. A
write trigger creates a full-record mutation with the current `base_version`, then
increments the local `row_version`. A remote pull sets
`sync_runtime.suppress_outbox = 1` inside the apply transaction so it cannot echo
changes back to the server.

`stock_lots.source_type` is included in every local outbox payload. SQLite
validation triggers enforce the same prescription-link invariant as PostgreSQL.

Intake and stock rows are append-only. An intake is queued as the
`medication.record_intake` command, allowing the server to update intake and stock
atomically and idempotently.

Tokens are deliberately absent from SQLite. The Flutter application must keep
refresh tokens in OS-backed secure storage.

## Trigger and worker boundary

| Rule | Mechanism |
| --- | --- |
| Positive dose, valid state and exclusive owner fields | `CHECK`, FK and unique indexes |
| `updated_at` and `row_version` | `BEFORE UPDATE` trigger |
| Audit and server change feed | `AFTER` triggers |
| Intake + inventory deduction | Idempotent database function |
| SCD2 version rotation | Locked database function + exclusion constraint |
| Clinical claim provenance | Deferred constraint trigger |
| Missed-dose transition after 120 minutes | Background worker |
| Invite expiry after seven days | Query semantics/background worker |
| Reminder, snooze and caregiver alert cooldown | Device scheduler + server worker |
| Cross-database drug lookup | FastAPI Drug DB client, batched by ID |

## Sync protocol

Push request:

```json
{
  "device_id": "uuid",
  "mutations": [
    {
      "mutation_id": "uuid",
      "entity_type": "medication.schedule_rules",
      "entity_id": "uuid",
      "operation": "update",
      "base_version": 4,
      "payload": {},
      "occurred_at": "RFC3339"
    }
  ]
}
```

The server inserts `(device_id, mutation_id)` once. A repeated request returns the
stored result. Mutable entities use optimistic concurrency:

```sql
UPDATE ...
SET ..., row_version = row_version + 1
WHERE id = :id AND row_version = :base_version;
```

Zero updated rows produce a `sync.conflicts` record. Intake/stock events use
append-only idempotency instead of field merging.

Pull uses `server_seq > cursor`, constrained by RLS/profile/family access. The
client advances the cursor only after all rows have been applied successfully.

## Deferred beyond v0.1

Vaccination, laboratory history, public forum, doctor verification and full chat
storage remain outside the first executable migration. They should be added in
separate migrations after the medication/offline flow is integrated end to end.
This prevents the original broad draft schema from becoming an untestable big-bang
deployment.
