# Database Design & Synchronization Schema - MediTwin

> [!NOTE]
> This document outlines the multi-tier database schemas (PostgreSQL System DB, PostgreSQL Drug DB, and SQLite Local DB) and explains the offline synchronization log structures.

---

## 1. Database Tier Overview

MediTwin employs a three-tier database strategy to support high performance, search speed, and offline-first availability:

1.  **System DB (PostgreSQL - Backend)**: Dynamic system store containing 36 tables (users, health profile details, prescriptions, schedules, family trees, notifications, AI consents, chats). Refer to [system-db.sql](file:///d:/AISC26/docs/system-db.sql) for SQL structures.
2.  **Drug DB (PostgreSQL - Backend)**: Static national drug catalog containing 7 tables. Employed to perform OCR fuzzy matching using trigram indexes. Refer to [drug-db.sql](file:///d:/AISC26/docs/drug-db.sql) for details.
3.  **Local DB (SQLite - Client)**: Caches 22 core tables locally on mobile clients (including offline cache & local AI consent state). Refer to [local-sqlite.sql](file:///d:/AISC26/docs/local-sqlite.sql) for SQLite structures.

---

## 2. Key Database Tables

### 2.1. Core System Entities
*   `USER`: Stores main user attributes and status (`active`, `disabled`).
*   `HEALTH_PROFILE`: Patient profile details linked to a manager user. Supports dependents.
*   `PRESCRIPTION`: Stores medical prescription meta data. Contains OCR Job ID references.
*   `MEDICATION_SCHEDULE` & `SCHEDULE_TIME`: Store schedules, dosages, and drug intake timings.
*   `INTAKE_LOG`: Tracks whether the user took their pills (`taken`, `taken_late`, `missed`, `skipped`).
*   `PROFILE_SHARE`: Grants specific viewing permissions to family members or doctors.
*   `AI_CONSENT`: Manages 24-hour session consent tokens (`session_id`, `scope_*`, `expires_at = granted_at + 24h`) for privacy-controlled RAG queries.

### 2.2. Clinical Consultation & Community Entities
*   `DOCTOR_VERIFICATION`: Professional vetting requests (`license_number`, `specialty`, `workplace`, `evidence_file_id`, `status`, `reject_reason`).
*   `CONSULTATION_CONVERSATION`: Chats mapped with `SourceType` (`forum` or `direct_request`) and status (`pending`, `active`, `rejected`).
*   `CONSULTATION_MESSAGE`: Chat transcripts supporting file attachments and read status tracking.
*   `TOPIC`, `POST`, `COMMENT`: Community medical Q&A forum with doctor verification badges.

---

## 2. Database Isolation & Reference Architecture

### 2.1. Physical Database Decoupling
To enforce strict patient PII safety and optimize catalog query performance, the **System Database** and the **Drug Database** are completely physically decoupled at the backend:
*   No database-level Foreign Keys exist between tables in the System DB and the Drug DB.
*   The System DB tables (e.g. `CABINET_ITEM` or `PRESCRIPTION_ITEM`) store a logical `drug_id` field as a text reference.
*   **Hydration Pattern**: When the client requests prescription details or cabinet lists, the Backend API layer performs the join operation programmatically:
    1.  Fetches user prescription items from the System DB.
    2.  Collects the set of `drug_id` values.
    3.  Queries the Drug DB catalog to fetch brand names, active ingredients, and shapes for these IDs.
    4.  Hydrates (merges) the static details into the user JSON response payload returned to the client.

### 2.2. Slowly Changing Dimensions (SCD Type 2) in Drug DB
*   Drug references change when manufacturers update formulas or packaging configurations.
*   Instead of overwriting rows, the Drug DB implements **SCD Type 2** to keep historical versioning:
    ```sql
    ALTER TABLE DRUG ADD COLUMN ValidFrom TIMESTAMP;
    ALTER TABLE DRUG ADD COLUMN ValidTo TIMESTAMP;
    ALTER TABLE DRUG ADD COLUMN IsCurrent BOOLEAN DEFAULT TRUE;
    ```
    This allows looking up historical prescription items with the exact catalog properties that were active at the time of prescription creation.

---

## 3. Offline Caching & Synchronization Log

To sync local SQLite mutations with the FastAPI System DB, the database enforces the following tracking structure:

### 3.1. Change Log Table (`CHANGE_LOG`)
Every mutation (CREATE, UPDATE, DELETE) executed offline writes to SQLite and appends a row to the `CHANGE_LOG` table:

```sql
CREATE TABLE CHANGE_LOG (
    ChangeID TEXT PRIMARY KEY,
    UserID TEXT NOT NULL,
    DeviceID TEXT NOT NULL,
    TableName TEXT NOT NULL,
    RecordID TEXT NOT NULL,
    FieldName TEXT,
    OldValue TEXT,
    NewValue TEXT,
    ChangedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    SyncStatus TEXT DEFAULT 'pending' -- 'pending', 'syncing', 'synced', 'conflict'
);
```

### 3.2. Batch Synchronization Steps
1.  **Local Write**: Data is written directly to local SQLite tables (e.g. `INTAKE_LOG`) and logged into `CHANGE_LOG`.
2.  **Batch Push & Pull (Two-Way Sync)**:
    *   **Push**: Client reads all `pending` log records, packages them in chronological order, and pushes them in batch payloads to `/api/sync/push`.
    *   **Pull**: Client pulls new modifications made from other devices since the `Last Sync Version` timestamp by querying `/api/sync/pull?since={timestamp}`.
3.  **Conflict Validation**:
    *   Backend checks `updated_at` timestamps. If the field is newer on the backend than the client's `OldValue`, a conflict is raised.
    *   If no conflicts, backend updates the PostgreSQL records, and sends a success status. Client deletes or marks the logs as `synced`.
    *   If a conflict occurs, backend returns a conflict code (HTTP 409). The sync queue for that record is paused, and client UI displays the comparison dialog.
