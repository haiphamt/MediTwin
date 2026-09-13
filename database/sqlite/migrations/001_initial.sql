PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

CREATE TABLE sync_runtime (
    singleton_id INTEGER PRIMARY KEY CHECK (singleton_id = 1),
    suppress_outbox INTEGER NOT NULL DEFAULT 0 CHECK (suppress_outbox IN (0, 1))
);
INSERT INTO sync_runtime(singleton_id, suppress_outbox) VALUES (1, 0);

CREATE TABLE app_identity (
    singleton_id INTEGER PRIMARY KEY CHECK (singleton_id = 1),
    user_id TEXT NOT NULL,
    device_id TEXT NOT NULL,
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE sync_cursor (
    stream TEXT PRIMARY KEY,
    server_seq INTEGER NOT NULL DEFAULT 0 CHECK (server_seq >= 0),
    pulled_at TEXT
);
INSERT INTO sync_cursor(stream, server_seq) VALUES ('system', 0);

CREATE TABLE mutation_queue (
    mutation_id TEXT PRIMARY KEY,
    device_id TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id TEXT NOT NULL,
    operation TEXT NOT NULL CHECK (operation IN ('insert', 'update', 'delete', 'command')),
    base_version INTEGER CHECK (base_version IS NULL OR base_version >= 0),
    payload TEXT NOT NULL CHECK (json_valid(payload)),
    occurred_at TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'sending', 'applied', 'conflict', 'rejected')),
    attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    last_error TEXT
);
CREATE INDEX idx_mutation_queue_pending ON mutation_queue(occurred_at)
    WHERE status IN ('pending', 'sending');

CREATE TABLE sync_conflicts (
    id TEXT PRIMARY KEY,
    mutation_id TEXT NOT NULL REFERENCES mutation_queue(mutation_id),
    entity_type TEXT NOT NULL,
    entity_id TEXT NOT NULL,
    server_version INTEGER,
    server_record TEXT NOT NULL CHECK (json_valid(server_record)),
    resolution TEXT CHECK (resolution IN ('client', 'server', 'merged', 'rejected')),
    created_at TEXT NOT NULL,
    resolved_at TEXT
);

CREATE TABLE profiles (
    id TEXT PRIMARY KEY,
    owner_user_id TEXT,
    family_id TEXT,
    profile_type TEXT NOT NULL CHECK (profile_type IN ('self', 'dependent')),
    display_name TEXT NOT NULL CHECK (trim(display_name) <> ''),
    date_of_birth TEXT,
    sex_at_birth TEXT CHECK (sex_at_birth IN ('female', 'male', 'intersex', 'unknown')),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK (
        (profile_type = 'self' AND owner_user_id IS NOT NULL AND family_id IS NULL)
        OR (profile_type = 'dependent' AND family_id IS NOT NULL)
    )
);

CREATE TABLE prescriptions (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    source_document_id TEXT,
    prescriber_name TEXT,
    diagnosis TEXT,
    prescribed_on TEXT,
    status TEXT NOT NULL CHECK (status IN ('draft', 'active', 'completed', 'archived')),
    verified_at TEXT,
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK (status = 'draft' OR verified_at IS NOT NULL)
);
CREATE INDEX idx_prescriptions_profile ON prescriptions(profile_id, updated_at);

CREATE TABLE prescription_items (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    prescription_id TEXT NOT NULL REFERENCES prescriptions(id),
    drug_id TEXT,
    drug_release_id TEXT,
    is_custom_drug INTEGER NOT NULL DEFAULT 0 CHECK (is_custom_drug IN (0, 1)),
    drug_name_snapshot TEXT NOT NULL CHECK (trim(drug_name_snapshot) <> ''),
    strength_snapshot TEXT,
    dosage_form_snapshot TEXT,
    dose_amount REAL NOT NULL CHECK (dose_amount > 0),
    dose_unit TEXT NOT NULL CHECK (trim(dose_unit) <> ''),
    instructions TEXT,
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK ((is_custom_drug = 1 AND drug_id IS NULL) OR (is_custom_drug = 0 AND drug_id IS NOT NULL))
);

CREATE TABLE schedule_rules (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    prescription_item_id TEXT REFERENCES prescription_items(id),
    drug_id TEXT,
    drug_release_id TEXT,
    drug_name_snapshot TEXT NOT NULL CHECK (trim(drug_name_snapshot) <> ''),
    dose_amount REAL NOT NULL CHECK (dose_amount > 0),
    dose_unit TEXT NOT NULL CHECK (trim(dose_unit) <> ''),
    recurrence_type TEXT NOT NULL CHECK (recurrence_type IN ('daily', 'interval_days', 'weekdays')),
    interval_days INTEGER CHECK (interval_days IS NULL OR interval_days > 0),
    weekdays_json TEXT CHECK (weekdays_json IS NULL OR json_valid(weekdays_json)),
    meal_relation TEXT NOT NULL CHECK (meal_relation IN ('before', 'during', 'after', 'independent')),
    start_date TEXT NOT NULL,
    end_date TEXT,
    timezone TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active', 'paused', 'completed', 'cancelled')),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK (end_date IS NULL OR end_date >= start_date),
    CHECK ((recurrence_type = 'interval_days') = (interval_days IS NOT NULL)),
    CHECK ((recurrence_type = 'weekdays') = (weekdays_json IS NOT NULL))
);

CREATE TABLE schedule_times (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    schedule_id TEXT NOT NULL REFERENCES schedule_rules(id),
    local_time TEXT NOT NULL CHECK (local_time GLOB '[0-2][0-9]:[0-5][0-9]*'),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT
);
CREATE UNIQUE INDEX uq_schedule_times_active ON schedule_times(schedule_id, local_time)
    WHERE deleted_at IS NULL;

CREATE TABLE dose_occurrences (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    schedule_id TEXT NOT NULL REFERENCES schedule_rules(id),
    scheduled_for TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('scheduled', 'taken', 'taken_late', 'missed', 'skipped', 'cancelled')),
    snooze_count INTEGER NOT NULL DEFAULT 0 CHECK (snooze_count BETWEEN 0 AND 3),
    last_snoozed_at TEXT,
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT
);
CREATE UNIQUE INDEX uq_dose_occurrence_active ON dose_occurrences(schedule_id, scheduled_for)
    WHERE deleted_at IS NULL;
CREATE INDEX idx_dose_occurrences_due ON dose_occurrences(scheduled_for)
    WHERE status = 'scheduled' AND deleted_at IS NULL;

CREATE TABLE intake_events (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    occurrence_id TEXT NOT NULL REFERENCES dose_occurrences(id),
    event_type TEXT NOT NULL CHECK (event_type IN ('taken', 'taken_late', 'skipped', 'void')),
    actual_at TEXT,
    reason TEXT,
    recorded_by_user_id TEXT NOT NULL,
    device_id TEXT NOT NULL,
    mutation_id TEXT NOT NULL,
    supersedes_event_id TEXT REFERENCES intake_events(id),
    created_at TEXT NOT NULL,
    CHECK (event_type NOT IN ('taken', 'taken_late') OR actual_at IS NOT NULL),
    CHECK (event_type <> 'skipped' OR trim(coalesce(reason, '')) <> ''),
    CHECK (event_type <> 'void' OR supersedes_event_id IS NOT NULL),
    UNIQUE (device_id, mutation_id)
);

CREATE TABLE cabinets (
    id TEXT PRIMARY KEY,
    profile_id TEXT,
    family_id TEXT,
    name TEXT NOT NULL CHECK (trim(name) <> ''),
    cabinet_type TEXT NOT NULL CHECK (cabinet_type IN ('personal', 'family')),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK (
        (cabinet_type = 'personal' AND profile_id IS NOT NULL AND family_id IS NULL)
        OR (cabinet_type = 'family' AND family_id IS NOT NULL AND profile_id IS NULL)
    )
);

CREATE TABLE stock_lots (
    id TEXT PRIMARY KEY,
    profile_id TEXT,
    cabinet_id TEXT NOT NULL REFERENCES cabinets(id),
    prescription_item_id TEXT REFERENCES prescription_items(id),
    drug_id TEXT,
    drug_release_id TEXT,
    is_custom_drug INTEGER NOT NULL DEFAULT 0 CHECK (is_custom_drug IN (0, 1)),
    drug_name_snapshot TEXT NOT NULL CHECK (trim(drug_name_snapshot) <> ''),
    strength_snapshot TEXT,
    unit TEXT NOT NULL CHECK (trim(unit) <> ''),
    lot_number TEXT,
    expires_on TEXT,
    tracking_enabled INTEGER NOT NULL DEFAULT 1 CHECK (tracking_enabled IN (0, 1)),
    low_stock_threshold REAL NOT NULL DEFAULT 5 CHECK (low_stock_threshold >= 0),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK ((is_custom_drug = 1 AND drug_id IS NULL) OR (is_custom_drug = 0 AND drug_id IS NOT NULL))
);

CREATE TABLE stock_movements (
    id TEXT PRIMARY KEY,
    profile_id TEXT,
    stock_lot_id TEXT NOT NULL REFERENCES stock_lots(id),
    movement_type TEXT NOT NULL CHECK (movement_type IN ('receive', 'consume', 'restore', 'adjust', 'expire')),
    quantity_delta REAL NOT NULL CHECK (quantity_delta <> 0),
    intake_event_id TEXT REFERENCES intake_events(id),
    recorded_by_user_id TEXT,
    device_id TEXT,
    mutation_id TEXT,
    reason TEXT,
    created_at TEXT NOT NULL,
    CHECK (
        (movement_type IN ('receive', 'restore') AND quantity_delta > 0)
        OR (movement_type IN ('consume', 'expire') AND quantity_delta < 0)
        OR movement_type = 'adjust'
    )
);
CREATE UNIQUE INDEX uq_stock_movement_mutation ON stock_movements(device_id, mutation_id)
    WHERE mutation_id IS NOT NULL;

CREATE VIEW current_stock AS
SELECT
    l.id AS stock_lot_id,
    l.cabinet_id,
    l.profile_id,
    l.drug_id,
    l.drug_name_snapshot,
    l.unit,
    l.expires_on,
    max(coalesce(sum(m.quantity_delta), 0), 0) AS quantity
FROM stock_lots l
LEFT JOIN stock_movements m ON m.stock_lot_id = l.id
WHERE l.deleted_at IS NULL
GROUP BY l.id;

CREATE TABLE drug_cache (
    drug_id TEXT NOT NULL,
    drug_release_id TEXT NOT NULL,
    brand_name TEXT NOT NULL,
    generic_name TEXT,
    strength TEXT,
    dosage_form TEXT,
    normalized_search TEXT NOT NULL,
    cached_at TEXT NOT NULL,
    PRIMARY KEY (drug_id, drug_release_id)
);
CREATE INDEX idx_drug_cache_search ON drug_cache(normalized_search);

CREATE TABLE upload_queue (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    local_path TEXT NOT NULL,
    content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
    media_type TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'uploading', 'uploaded', 'failed')),
    remote_object_key TEXT,
    attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);
