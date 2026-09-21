CREATE TABLE medical_documents (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    local_path TEXT,
    remote_object_key TEXT,
    content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
    media_type TEXT NOT NULL,
    captured_at TEXT,
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    deleted_at TEXT,
    CHECK (local_path IS NOT NULL OR remote_object_key IS NOT NULL)
);

CREATE TABLE ocr_jobs (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    document_id TEXT NOT NULL REFERENCES medical_documents(id),
    status TEXT NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'processing', 'needs_review', 'confirmed', 'failed')),
    engine_name TEXT,
    engine_version TEXT,
    error_code TEXT,
    started_at TEXT,
    finished_at TEXT,
    confirmed_at TEXT,
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL,
    CHECK ((status = 'confirmed') = (confirmed_at IS NOT NULL))
);

CREATE TABLE ocr_candidates (
    id TEXT PRIMARY KEY,
    profile_id TEXT NOT NULL REFERENCES profiles(id),
    ocr_job_id TEXT NOT NULL REFERENCES ocr_jobs(id),
    field_path TEXT NOT NULL,
    raw_text TEXT NOT NULL,
    normalized_text TEXT,
    drug_id TEXT,
    drug_release_id TEXT,
    match_score REAL CHECK (match_score BETWEEN 0 AND 1),
    page_number INTEGER CHECK (page_number IS NULL OR page_number > 0),
    bounding_box_json TEXT CHECK (bounding_box_json IS NULL OR json_valid(bounding_box_json)),
    user_value TEXT,
    review_status TEXT NOT NULL DEFAULT 'pending'
        CHECK (review_status IN ('pending', 'accepted', 'edited', 'rejected')),
    row_version INTEGER NOT NULL DEFAULT 1 CHECK (row_version > 0),
    updated_at TEXT NOT NULL
);
CREATE INDEX idx_ocr_candidates_job ON ocr_candidates(ocr_job_id, field_path);

CREATE TRIGGER trg_medical_documents_insert_outbox AFTER INSERT ON medical_documents
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.medical_documents', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id,
                    'object_key', NEW.remote_object_key, 'content_sha256', NEW.content_sha256,
                    'media_type', NEW.media_type, 'captured_at', NEW.captured_at,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_medical_documents_update_outbox
AFTER UPDATE OF remote_object_key, captured_at, deleted_at ON medical_documents
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.medical_documents', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id,
                    'object_key', NEW.remote_object_key, 'content_sha256', NEW.content_sha256,
                    'media_type', NEW.media_type, 'captured_at', NEW.captured_at,
                    'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE medical_documents SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_ocr_jobs_insert_outbox AFTER INSERT ON ocr_jobs
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.ocr_jobs', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'document_id', NEW.document_id,
                    'status', NEW.status, 'engine_name', NEW.engine_name, 'engine_version', NEW.engine_version,
                    'error_code', NEW.error_code, 'started_at', NEW.started_at, 'finished_at', NEW.finished_at,
                    'confirmed_at', NEW.confirmed_at, 'row_version', NEW.row_version, 'updated_at', NEW.updated_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_ocr_jobs_update_outbox
AFTER UPDATE OF status, confirmed_at ON ocr_jobs
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.ocr_jobs', NEW.id, 'update', OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'document_id', NEW.document_id,
                    'status', NEW.status, 'engine_name', NEW.engine_name, 'engine_version', NEW.engine_version,
                    'error_code', NEW.error_code, 'started_at', NEW.started_at, 'finished_at', NEW.finished_at,
                    'confirmed_at', NEW.confirmed_at, 'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE ocr_jobs SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_ocr_candidates_review_outbox
AFTER UPDATE OF user_value, review_status ON ocr_candidates
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.ocr_candidates', NEW.id, 'update', OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'ocr_job_id', NEW.ocr_job_id,
                    'field_path', NEW.field_path, 'raw_text', NEW.raw_text,
                    'normalized_text', NEW.normalized_text, 'drug_id', NEW.drug_id,
                    'drug_release_id', NEW.drug_release_id, 'match_score', NEW.match_score,
                    'page_number', NEW.page_number, 'bounding_box', NEW.bounding_box_json,
                    'user_value', NEW.user_value, 'review_status', NEW.review_status,
                    'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE ocr_candidates SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_medical_documents_no_hard_delete BEFORE DELETE ON medical_documents
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'medical_documents requires soft delete'); END;
