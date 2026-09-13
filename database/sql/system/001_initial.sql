CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE SCHEMA IF NOT EXISTS identity;
CREATE SCHEMA IF NOT EXISTS sharing;
CREATE SCHEMA IF NOT EXISTS health;
CREATE SCHEMA IF NOT EXISTS medication;
CREATE SCHEMA IF NOT EXISTS inventory;
CREATE SCHEMA IF NOT EXISTS notification;
CREATE SCHEMA IF NOT EXISTS sync;
CREATE SCHEMA IF NOT EXISTS audit;
CREATE SCHEMA IF NOT EXISTS maintenance;

DO $roles$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_system_app') THEN
        CREATE ROLE meditwin_system_app NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_system_worker') THEN
        CREATE ROLE meditwin_system_worker NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_system_auditor') THEN
        CREATE ROLE meditwin_system_auditor NOLOGIN;
    END IF;
END
$roles$;

CREATE TABLE identity.users (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email text NOT NULL,
    display_name text NOT NULL CHECK (btrim(display_name) <> ''),
    role text NOT NULL DEFAULT 'patient'
        CHECK (role IN ('patient', 'doctor', 'admin')),
    status text NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'suspended', 'deleted')),
    timezone text NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (email = btrim(email) AND position('@' IN email) > 1),
    CHECK ((status = 'deleted') = (deleted_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_users_email_active
    ON identity.users (lower(email)) WHERE deleted_at IS NULL;

CREATE TABLE identity.devices (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES identity.users(id),
    platform text NOT NULL CHECK (platform IN ('android', 'ios', 'web')),
    device_name text,
    push_token_hash text,
    last_seen_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE INDEX idx_devices_user_active ON identity.devices(user_id) WHERE revoked_at IS NULL;

CREATE TABLE identity.refresh_tokens (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES identity.users(id),
    device_id uuid NOT NULL REFERENCES identity.devices(id),
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    revoked_at timestamptz,
    CHECK (expires_at > created_at)
);

CREATE TABLE sharing.families (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL CHECK (btrim(name) <> ''),
    created_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);

CREATE TABLE sharing.family_members (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    family_id uuid NOT NULL REFERENCES sharing.families(id),
    user_id uuid NOT NULL REFERENCES identity.users(id),
    member_role text NOT NULL DEFAULT 'member'
        CHECK (member_role IN ('manager', 'member', 'caregiver')),
    joined_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    left_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (left_at IS NULL OR left_at >= joined_at)
);
CREATE UNIQUE INDEX uq_family_member_active
    ON sharing.family_members(family_id, user_id) WHERE left_at IS NULL;

CREATE TABLE sharing.family_invitations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    family_id uuid NOT NULL REFERENCES sharing.families(id),
    invited_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    invitee_email text,
    invite_code_hash text NOT NULL UNIQUE,
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'accepted', 'declined', 'expired', 'revoked')),
    expires_at timestamptz NOT NULL DEFAULT (clock_timestamp() + interval '7 days'),
    accepted_by_user_id uuid REFERENCES identity.users(id),
    accepted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (expires_at > created_at),
    CHECK ((status = 'accepted') = (accepted_at IS NOT NULL)),
    CHECK (accepted_at IS NULL OR accepted_by_user_id IS NOT NULL)
);

CREATE TABLE health.profiles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_user_id uuid REFERENCES identity.users(id),
    family_id uuid REFERENCES sharing.families(id),
    profile_type text NOT NULL DEFAULT 'self'
        CHECK (profile_type IN ('self', 'dependent')),
    display_name text NOT NULL CHECK (btrim(display_name) <> ''),
    date_of_birth date,
    sex_at_birth text CHECK (sex_at_birth IN ('female', 'male', 'intersex', 'unknown')),
    blood_type text CHECK (blood_type IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'unknown')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (
        (profile_type = 'self' AND owner_user_id IS NOT NULL AND family_id IS NULL)
        OR (profile_type = 'dependent' AND family_id IS NOT NULL)
    )
);
CREATE UNIQUE INDEX uq_self_profile_per_user
    ON health.profiles(owner_user_id) WHERE profile_type = 'self' AND deleted_at IS NULL;

CREATE TABLE sharing.caregiver_grants (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    caregiver_user_id uuid NOT NULL REFERENCES identity.users(id),
    can_manage boolean NOT NULL DEFAULT true,
    granted_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    revoked_at timestamptz
);
CREATE UNIQUE INDEX uq_caregiver_grant_active
    ON sharing.caregiver_grants(profile_id, caregiver_user_id) WHERE revoked_at IS NULL;

CREATE TABLE sharing.profile_shares (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    grantee_user_id uuid REFERENCES identity.users(id),
    grantee_family_id uuid REFERENCES sharing.families(id),
    can_view boolean NOT NULL DEFAULT true,
    can_manage boolean NOT NULL DEFAULT false,
    expires_at timestamptz,
    created_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    revoked_at timestamptz,
    CHECK ((grantee_user_id IS NOT NULL)::integer + (grantee_family_id IS NOT NULL)::integer = 1),
    CHECK (NOT can_manage OR can_view)
);
CREATE UNIQUE INDEX uq_profile_share_user_active
    ON sharing.profile_shares(profile_id, grantee_user_id)
    WHERE grantee_user_id IS NOT NULL AND revoked_at IS NULL;
CREATE UNIQUE INDEX uq_profile_share_family_active
    ON sharing.profile_shares(profile_id, grantee_family_id)
    WHERE grantee_family_id IS NOT NULL AND revoked_at IS NULL;

CREATE TABLE health.allergies (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    substance text NOT NULL CHECK (btrim(substance) <> ''),
    reaction text,
    severity text CHECK (severity IN ('mild', 'moderate', 'severe', 'unknown')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);

CREATE TABLE health.chronic_conditions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    condition_name text NOT NULL CHECK (btrim(condition_name) <> ''),
    diagnosed_on date,
    notes text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);

CREATE TABLE health.medical_documents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    object_key text NOT NULL UNIQUE,
    content_sha256 text NOT NULL CHECK (content_sha256 ~ '^[0-9a-f]{64}$'),
    media_type text NOT NULL,
    captured_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);

CREATE TABLE health.ocr_jobs (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    document_id uuid NOT NULL REFERENCES health.medical_documents(id),
    status text NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'processing', 'needs_review', 'confirmed', 'failed')),
    engine_name text,
    engine_version text,
    error_code text,
    started_at timestamptz,
    finished_at timestamptz,
    confirmed_by_user_id uuid REFERENCES identity.users(id),
    confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK ((status = 'confirmed') = (confirmed_at IS NOT NULL)),
    CHECK (confirmed_at IS NULL OR confirmed_by_user_id IS NOT NULL),
    CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
);

CREATE TABLE health.ocr_candidates (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    ocr_job_id uuid NOT NULL REFERENCES health.ocr_jobs(id),
    field_path text NOT NULL,
    raw_text text NOT NULL,
    normalized_text text,
    drug_id uuid,
    drug_release_id uuid,
    match_score numeric(5,4) CHECK (match_score BETWEEN 0 AND 1),
    page_number integer CHECK (page_number IS NULL OR page_number > 0),
    bounding_box jsonb,
    user_value text,
    review_status text NOT NULL DEFAULT 'pending'
        CHECK (review_status IN ('pending', 'accepted', 'edited', 'rejected')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (ocr_job_id, field_path, page_number, raw_text)
);

CREATE TABLE health.ai_consents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    conversation_id uuid NOT NULL,
    granted_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    scopes text[] NOT NULL,
    granted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    CHECK (cardinality(scopes) > 0),
    CHECK (scopes <@ ARRAY['cabinet', 'prescriptions']::text[]),
    CHECK (expires_at = granted_at + interval '24 hours'),
    CHECK (revoked_at IS NULL OR revoked_at >= granted_at),
    UNIQUE (conversation_id)
);

CREATE TABLE medication.prescriptions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    source_document_id uuid REFERENCES health.medical_documents(id),
    ocr_job_id uuid REFERENCES health.ocr_jobs(id),
    prescriber_name text,
    diagnosis text,
    prescribed_on date,
    status text NOT NULL DEFAULT 'active'
        CHECK (status IN ('draft', 'active', 'completed', 'archived')),
    verified_by_user_id uuid REFERENCES identity.users(id),
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK ((status = 'draft') OR verified_at IS NOT NULL),
    CHECK (verified_at IS NULL OR verified_by_user_id IS NOT NULL)
);

CREATE TABLE medication.prescription_items (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    prescription_id uuid NOT NULL REFERENCES medication.prescriptions(id),
    drug_id uuid,
    drug_release_id uuid,
    is_custom_drug boolean NOT NULL DEFAULT false,
    drug_name_snapshot text NOT NULL CHECK (btrim(drug_name_snapshot) <> ''),
    strength_snapshot text,
    dosage_form_snapshot text,
    dose_amount numeric(12,3) NOT NULL CHECK (dose_amount > 0),
    dose_unit text NOT NULL CHECK (btrim(dose_unit) <> ''),
    instructions text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK ((is_custom_drug AND drug_id IS NULL) OR (NOT is_custom_drug AND drug_id IS NOT NULL))
);

CREATE TABLE medication.schedule_rules (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    prescription_item_id uuid REFERENCES medication.prescription_items(id),
    drug_id uuid,
    drug_release_id uuid,
    drug_name_snapshot text NOT NULL CHECK (btrim(drug_name_snapshot) <> ''),
    dose_amount numeric(12,3) NOT NULL CHECK (dose_amount > 0),
    dose_unit text NOT NULL CHECK (btrim(dose_unit) <> ''),
    recurrence_type text NOT NULL
        CHECK (recurrence_type IN ('daily', 'interval_days', 'weekdays')),
    interval_days integer CHECK (interval_days IS NULL OR interval_days > 0),
    weekdays smallint[],
    meal_relation text NOT NULL DEFAULT 'independent'
        CHECK (meal_relation IN ('before', 'during', 'after', 'independent')),
    start_date date NOT NULL,
    end_date date,
    timezone text NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
    status text NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'paused', 'completed', 'cancelled')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (end_date IS NULL OR end_date >= start_date),
    CHECK ((recurrence_type = 'interval_days') = (interval_days IS NOT NULL)),
    CHECK ((recurrence_type = 'weekdays') = (weekdays IS NOT NULL)),
    CHECK (weekdays IS NULL OR weekdays <@ ARRAY[1,2,3,4,5,6,7]::smallint[])
);

CREATE TABLE medication.schedule_times (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    schedule_id uuid NOT NULL REFERENCES medication.schedule_rules(id),
    local_time time NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE UNIQUE INDEX uq_schedule_time_active
    ON medication.schedule_times(schedule_id, local_time) WHERE deleted_at IS NULL;

CREATE TABLE medication.dose_occurrences (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    schedule_id uuid NOT NULL REFERENCES medication.schedule_rules(id),
    scheduled_for timestamptz NOT NULL,
    status text NOT NULL DEFAULT 'scheduled'
        CHECK (status IN ('scheduled', 'taken', 'taken_late', 'missed', 'skipped', 'cancelled')),
    snooze_count smallint NOT NULL DEFAULT 0 CHECK (snooze_count BETWEEN 0 AND 3),
    last_snoozed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE UNIQUE INDEX uq_dose_occurrence_active
    ON medication.dose_occurrences(schedule_id, scheduled_for) WHERE deleted_at IS NULL;
CREATE INDEX idx_due_dose_occurrences
    ON medication.dose_occurrences(scheduled_for)
    WHERE status = 'scheduled' AND deleted_at IS NULL;

CREATE TABLE medication.intake_events (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    occurrence_id uuid NOT NULL REFERENCES medication.dose_occurrences(id),
    event_type text NOT NULL
        CHECK (event_type IN ('taken', 'taken_late', 'skipped', 'void')),
    actual_at timestamptz,
    reason text,
    recorded_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    device_id uuid REFERENCES identity.devices(id),
    mutation_id uuid NOT NULL,
    supersedes_event_id uuid REFERENCES medication.intake_events(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (event_type NOT IN ('taken', 'taken_late') OR actual_at IS NOT NULL),
    CHECK (event_type <> 'skipped' OR btrim(coalesce(reason, '')) <> ''),
    CHECK (event_type <> 'void' OR supersedes_event_id IS NOT NULL),
    UNIQUE (device_id, mutation_id)
);

CREATE TABLE inventory.cabinets (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid REFERENCES health.profiles(id),
    family_id uuid REFERENCES sharing.families(id),
    name text NOT NULL CHECK (btrim(name) <> ''),
    cabinet_type text NOT NULL CHECK (cabinet_type IN ('personal', 'family')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (
        (cabinet_type = 'personal' AND profile_id IS NOT NULL AND family_id IS NULL)
        OR (cabinet_type = 'family' AND family_id IS NOT NULL AND profile_id IS NULL)
    )
);
CREATE UNIQUE INDEX uq_personal_cabinet_active
    ON inventory.cabinets(profile_id) WHERE cabinet_type = 'personal' AND deleted_at IS NULL;

CREATE TABLE inventory.stock_lots (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid REFERENCES health.profiles(id),
    cabinet_id uuid NOT NULL REFERENCES inventory.cabinets(id),
    prescription_item_id uuid REFERENCES medication.prescription_items(id),
    drug_id uuid,
    drug_release_id uuid,
    is_custom_drug boolean NOT NULL DEFAULT false,
    drug_name_snapshot text NOT NULL CHECK (btrim(drug_name_snapshot) <> ''),
    strength_snapshot text,
    unit text NOT NULL CHECK (btrim(unit) <> ''),
    lot_number text,
    expires_on date,
    tracking_enabled boolean NOT NULL DEFAULT true,
    low_stock_threshold numeric(12,3) NOT NULL DEFAULT 5 CHECK (low_stock_threshold >= 0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK ((is_custom_drug AND drug_id IS NULL) OR (NOT is_custom_drug AND drug_id IS NOT NULL))
);
CREATE INDEX idx_stock_lot_expiry ON inventory.stock_lots(expires_on)
    WHERE deleted_at IS NULL AND expires_on IS NOT NULL;

CREATE TABLE inventory.stock_movements (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid REFERENCES health.profiles(id),
    stock_lot_id uuid NOT NULL REFERENCES inventory.stock_lots(id),
    movement_type text NOT NULL
        CHECK (movement_type IN ('receive', 'consume', 'restore', 'adjust', 'expire')),
    quantity_delta numeric(12,3) NOT NULL CHECK (quantity_delta <> 0),
    intake_event_id uuid REFERENCES medication.intake_events(id),
    recorded_by_user_id uuid REFERENCES identity.users(id),
    device_id uuid REFERENCES identity.devices(id),
    mutation_id uuid,
    reason text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (
        (movement_type IN ('receive', 'restore') AND quantity_delta > 0)
        OR (movement_type IN ('consume', 'expire') AND quantity_delta < 0)
        OR movement_type = 'adjust'
    )
);
CREATE UNIQUE INDEX uq_stock_movement_mutation
    ON inventory.stock_movements(device_id, mutation_id) WHERE mutation_id IS NOT NULL;

CREATE VIEW inventory.current_stock WITH (security_invoker = true) AS
SELECT
    l.id AS stock_lot_id,
    l.cabinet_id,
    l.profile_id,
    l.drug_id,
    l.drug_name_snapshot,
    l.unit,
    l.expires_on,
    greatest(coalesce(sum(m.quantity_delta), 0), 0)::numeric(12,3) AS quantity
FROM inventory.stock_lots l
LEFT JOIN inventory.stock_movements m ON m.stock_lot_id = l.id
WHERE l.deleted_at IS NULL
GROUP BY l.id;

CREATE TABLE notification.outbox (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_user_id uuid NOT NULL REFERENCES identity.users(id),
    profile_id uuid REFERENCES health.profiles(id),
    notification_type text NOT NULL,
    deduplication_key text NOT NULL UNIQUE,
    payload jsonb NOT NULL,
    available_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
    sent_at timestamptz,
    last_error text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX idx_notification_pending
    ON notification.outbox(available_at) WHERE sent_at IS NULL;

CREATE TABLE sync.client_mutations (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id uuid NOT NULL REFERENCES identity.devices(id),
    mutation_id uuid NOT NULL,
    actor_user_id uuid NOT NULL REFERENCES identity.users(id),
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    operation text NOT NULL CHECK (operation IN ('insert', 'update', 'delete', 'command')),
    base_version bigint CHECK (base_version IS NULL OR base_version >= 0),
    patch jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at timestamptz NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_at timestamptz,
    result_version bigint,
    status text NOT NULL DEFAULT 'received'
        CHECK (status IN ('received', 'applied', 'conflict', 'rejected')),
    error_code text,
    UNIQUE (device_id, mutation_id)
);

CREATE TABLE sync.change_feed (
    server_seq bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profile_id uuid,
    family_id uuid,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    operation text NOT NULL CHECK (operation IN ('insert', 'update', 'delete')),
    row_version bigint,
    payload jsonb NOT NULL,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    actor_user_id uuid,
    device_id uuid,
    request_id text
);
CREATE INDEX idx_change_feed_profile_seq ON sync.change_feed(profile_id, server_seq);

CREATE TABLE sync.conflicts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_mutation_id bigint NOT NULL REFERENCES sync.client_mutations(id),
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    base_version bigint,
    server_version bigint,
    client_patch jsonb NOT NULL,
    server_record jsonb NOT NULL,
    resolution text CHECK (resolution IN ('client', 'server', 'merged', 'rejected')),
    resolved_by_user_id uuid REFERENCES identity.users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    resolved_at timestamptz,
    CHECK ((resolution IS NULL) = (resolved_at IS NULL))
);

CREATE TABLE audit.events (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    occurred_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    actor_user_id uuid,
    device_id uuid,
    request_id text,
    schema_name text NOT NULL,
    table_name text NOT NULL,
    record_id uuid,
    operation text NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    old_record jsonb,
    new_record jsonb
);
CREATE INDEX idx_audit_record ON audit.events(schema_name, table_name, record_id, occurred_at DESC);

CREATE FUNCTION audit.context_uuid(setting_name text)
RETURNS uuid
LANGUAGE plpgsql
STABLE
AS $function$
DECLARE
    value text;
BEGIN
    value := current_setting(setting_name, true);
    IF value IS NULL OR value = '' THEN
        RETURN NULL;
    END IF;
    RETURN value::uuid;
EXCEPTION WHEN invalid_text_representation THEN
    RETURN NULL;
END
$function$;

CREATE FUNCTION maintenance.touch_row()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at := clock_timestamp();
    NEW.row_version := OLD.row_version + 1;
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prevent_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    RAISE EXCEPTION '%.% is append-only; write a compensating event instead', TG_TABLE_SCHEMA, TG_TABLE_NAME
        USING ERRCODE = '55000';
END
$function$;

CREATE FUNCTION audit.capture_row()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, audit
AS $function$
DECLARE
    before_row jsonb;
    after_row jsonb;
    target_id uuid;
BEGIN
    before_row := CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) END;
    after_row := CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) END;
    target_id := coalesce((after_row ->> 'id')::uuid, (before_row ->> 'id')::uuid);
    INSERT INTO audit.events(
        actor_user_id, device_id, request_id, schema_name, table_name,
        record_id, operation, old_record, new_record
    ) VALUES (
        audit.context_uuid('app.user_id'), audit.context_uuid('app.device_id'),
        current_setting('app.request_id', true), TG_TABLE_SCHEMA, TG_TABLE_NAME,
        target_id, TG_OP, before_row, after_row
    );
    RETURN coalesce(NEW, OLD);
END
$function$;

CREATE FUNCTION sync.capture_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, sync, audit
AS $function$
DECLARE
    record jsonb;
    scope_profile_id uuid;
    scope_family_id uuid;
BEGIN
    record := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
    scope_profile_id := nullif(record ->> 'profile_id', '')::uuid;
    scope_family_id := nullif(record ->> 'family_id', '')::uuid;
    IF TG_TABLE_SCHEMA = 'inventory' AND TG_TABLE_NAME = 'stock_lots' THEN
        SELECT c.profile_id, c.family_id INTO scope_profile_id, scope_family_id
        FROM inventory.cabinets c WHERE c.id = (record ->> 'cabinet_id')::uuid;
    ELSIF TG_TABLE_SCHEMA = 'inventory' AND TG_TABLE_NAME = 'stock_movements' THEN
        SELECT c.profile_id, c.family_id INTO scope_profile_id, scope_family_id
        FROM inventory.stock_lots l
        JOIN inventory.cabinets c ON c.id = l.cabinet_id
        WHERE l.id = (record ->> 'stock_lot_id')::uuid;
    END IF;
    INSERT INTO sync.change_feed(
        profile_id, family_id, entity_type, entity_id, operation, row_version, payload,
        actor_user_id, device_id, request_id
    ) VALUES (
        scope_profile_id,
        scope_family_id,
        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
        (record ->> 'id')::uuid,
        lower(TG_OP),
        nullif(record ->> 'row_version', '')::bigint,
        record,
        audit.context_uuid('app.user_id'),
        audit.context_uuid('app.device_id'),
        current_setting('app.request_id', true)
    );
    RETURN coalesce(NEW, OLD);
END
$function$;

DO $triggers$
DECLARE
    target text;
    schema_name text;
    table_name text;
BEGIN
    FOREACH target IN ARRAY ARRAY[
        'identity.users', 'identity.devices',
        'sharing.families', 'sharing.family_members', 'sharing.family_invitations',
        'health.profiles', 'health.allergies', 'health.chronic_conditions',
        'health.medical_documents', 'health.ocr_jobs', 'health.ocr_candidates',
        'medication.prescriptions', 'medication.prescription_items',
        'medication.schedule_rules', 'medication.schedule_times',
        'medication.dose_occurrences', 'inventory.cabinets', 'inventory.stock_lots'
    ] LOOP
        schema_name := split_part(target, '.', 1);
        table_name := split_part(target, '.', 2);
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE ON %I.%I FOR EACH ROW EXECUTE FUNCTION maintenance.touch_row()',
            'trg_' || table_name || '_touch', schema_name, table_name
        );
    END LOOP;

    FOREACH target IN ARRAY ARRAY[
        'health.profiles', 'health.allergies', 'health.chronic_conditions',
        'health.medical_documents', 'health.ocr_jobs', 'health.ocr_candidates',
        'health.ai_consents', 'medication.prescriptions', 'medication.prescription_items',
        'medication.schedule_rules', 'medication.schedule_times',
        'medication.dose_occurrences', 'medication.intake_events',
        'inventory.cabinets', 'inventory.stock_lots', 'inventory.stock_movements',
        'sharing.families', 'sharing.family_members', 'sharing.family_invitations',
        'sharing.caregiver_grants', 'sharing.profile_shares'
    ] LOOP
        schema_name := split_part(target, '.', 1);
        table_name := split_part(target, '.', 2);
        EXECUTE format(
            'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I.%I FOR EACH ROW EXECUTE FUNCTION audit.capture_row()',
            'trg_' || table_name || '_audit', schema_name, table_name
        );
    END LOOP;

    FOREACH target IN ARRAY ARRAY[
        'health.profiles', 'health.allergies', 'health.chronic_conditions',
        'health.medical_documents', 'health.ocr_jobs', 'health.ocr_candidates',
        'medication.prescriptions', 'medication.prescription_items',
        'medication.schedule_rules', 'medication.schedule_times',
        'medication.dose_occurrences', 'medication.intake_events',
        'inventory.cabinets', 'inventory.stock_lots', 'inventory.stock_movements'
    ] LOOP
        schema_name := split_part(target, '.', 1);
        table_name := split_part(target, '.', 2);
        EXECUTE format(
            'CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I.%I FOR EACH ROW EXECUTE FUNCTION sync.capture_change()',
            'trg_' || table_name || '_change_feed', schema_name, table_name
        );
    END LOOP;
END
$triggers$;

CREATE TRIGGER trg_intake_events_immutable
    BEFORE UPDATE OR DELETE ON medication.intake_events
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();
CREATE TRIGGER trg_stock_movements_immutable
    BEFORE UPDATE OR DELETE ON inventory.stock_movements
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();
CREATE TRIGGER trg_audit_events_immutable
    BEFORE UPDATE OR DELETE ON audit.events
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();
CREATE TRIGGER trg_change_feed_immutable
    BEFORE UPDATE OR DELETE ON sync.change_feed
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();

CREATE FUNCTION sharing.can_access_profile(p_profile_id uuid, p_manage boolean DEFAULT false)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, identity, sharing, health
AS $function$
    SELECT EXISTS (
        SELECT 1
        FROM health.profiles p
        WHERE p.id = p_profile_id
          AND p.deleted_at IS NULL
          AND (
              p.owner_user_id = audit.context_uuid('app.user_id')
              OR EXISTS (
                  SELECT 1 FROM sharing.caregiver_grants cg
                  WHERE cg.profile_id = p.id
                    AND cg.caregiver_user_id = audit.context_uuid('app.user_id')
                    AND cg.revoked_at IS NULL
                    AND (NOT p_manage OR cg.can_manage)
              )
              OR EXISTS (
                  SELECT 1 FROM sharing.profile_shares ps
                  WHERE ps.profile_id = p.id
                    AND ps.revoked_at IS NULL
                    AND (ps.expires_at IS NULL OR ps.expires_at > clock_timestamp())
                    AND (NOT p_manage OR ps.can_manage)
                    AND (
                        ps.grantee_user_id = audit.context_uuid('app.user_id')
                        OR EXISTS (
                            SELECT 1 FROM sharing.family_members fm
                            WHERE fm.family_id = ps.grantee_family_id
                              AND fm.user_id = audit.context_uuid('app.user_id')
                              AND fm.left_at IS NULL
                        )
                    )
              )
              OR (
                  p.profile_type = 'dependent'
                  AND EXISTS (
                      SELECT 1 FROM sharing.family_members fm
                      WHERE fm.family_id = p.family_id
                        AND fm.user_id = audit.context_uuid('app.user_id')
                        AND fm.left_at IS NULL
                        AND (NOT p_manage OR fm.member_role IN ('manager', 'caregiver'))
                  )
              )
          )
    )
$function$;

CREATE FUNCTION medication.record_intake(
    p_occurrence_id uuid,
    p_action text,
    p_actual_at timestamptz,
    p_reason text,
    p_actor_user_id uuid,
    p_device_id uuid,
    p_mutation_id uuid,
    p_stock_lot_id uuid DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, medication, inventory, sharing, identity, audit
AS $function$
DECLARE
    occurrence medication.dose_occurrences%ROWTYPE;
    schedule medication.schedule_rules%ROWTYPE;
    event_id uuid;
    event_type text;
    available numeric(12,3);
    consume_quantity numeric(12,3);
BEGIN
    IF p_actor_user_id IS DISTINCT FROM audit.context_uuid('app.user_id') THEN
        RAISE EXCEPTION 'Actor does not match transaction context' USING ERRCODE = '42501';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM identity.devices
        WHERE id = p_device_id AND user_id = p_actor_user_id AND revoked_at IS NULL
    ) THEN
        RAISE EXCEPTION 'Device is not active for actor' USING ERRCODE = '42501';
    END IF;

    SELECT id INTO event_id
    FROM medication.intake_events
    WHERE device_id = p_device_id AND mutation_id = p_mutation_id;
    IF event_id IS NOT NULL THEN
        RETURN event_id;
    END IF;

    SELECT * INTO occurrence
    FROM medication.dose_occurrences
    WHERE id = p_occurrence_id AND deleted_at IS NULL
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Dose occurrence not found';
    END IF;
    IF NOT sharing.can_access_profile(occurrence.profile_id, true) THEN
        RAISE EXCEPTION 'Profile access denied' USING ERRCODE = '42501';
    END IF;

    SELECT * INTO schedule FROM medication.schedule_rules WHERE id = occurrence.schedule_id;
    IF p_action = 'skipped' THEN
        IF btrim(coalesce(p_reason, '')) = '' THEN
            RAISE EXCEPTION 'A skip reason is required';
        END IF;
        event_type := 'skipped';
    ELSIF p_action = 'taken' THEN
        IF p_actual_at IS NULL THEN
            RAISE EXCEPTION 'actual_at is required for a taken dose';
        END IF;
        IF p_actual_at < occurrence.scheduled_for - interval '30 minutes' THEN
            RAISE EXCEPTION 'Dose cannot be confirmed more than 30 minutes early';
        ELSIF p_actual_at <= occurrence.scheduled_for + interval '30 minutes' THEN
            event_type := 'taken';
        ELSIF p_actual_at <= occurrence.scheduled_for + interval '48 hours' THEN
            event_type := 'taken_late';
        ELSE
            RAISE EXCEPTION 'Dose history cannot be changed after 48 hours';
        END IF;
    ELSE
        RAISE EXCEPTION 'Unsupported intake action: %', p_action;
    END IF;

    INSERT INTO medication.intake_events(
        profile_id, occurrence_id, event_type, actual_at, reason,
        recorded_by_user_id, device_id, mutation_id
    ) VALUES (
        occurrence.profile_id, occurrence.id, event_type, p_actual_at, p_reason,
        p_actor_user_id, p_device_id, p_mutation_id
    ) RETURNING id INTO event_id;

    UPDATE medication.dose_occurrences SET status = event_type WHERE id = occurrence.id;

    IF event_type IN ('taken', 'taken_late') AND p_stock_lot_id IS NOT NULL THEN
        SELECT quantity INTO available
        FROM inventory.current_stock
        WHERE stock_lot_id = p_stock_lot_id;
        consume_quantity := least(schedule.dose_amount, coalesce(available, 0));
        IF consume_quantity > 0 THEN
            INSERT INTO inventory.stock_movements(
                profile_id, stock_lot_id, movement_type, quantity_delta,
                intake_event_id, recorded_by_user_id, device_id, mutation_id
            ) VALUES (
                occurrence.profile_id, p_stock_lot_id, 'consume', -consume_quantity,
                event_id, p_actor_user_id, p_device_id, p_mutation_id
            );
        END IF;
    END IF;
    RETURN event_id;
END
$function$;

ALTER TABLE health.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY profiles_select ON health.profiles FOR SELECT TO meditwin_system_app
    USING (sharing.can_access_profile(id, false));
CREATE POLICY profiles_update ON health.profiles FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_profile(id, true))
    WITH CHECK (sharing.can_access_profile(id, true));
CREATE POLICY profiles_insert ON health.profiles FOR INSERT TO meditwin_system_app
    WITH CHECK (
        owner_user_id = audit.context_uuid('app.user_id')
        OR EXISTS (
            SELECT 1 FROM sharing.family_members fm
            WHERE fm.family_id = family_id
              AND fm.user_id = audit.context_uuid('app.user_id')
              AND fm.member_role = 'manager' AND fm.left_at IS NULL
        )
    );

DO $rls$
DECLARE
    target text;
    schema_name text;
    table_name text;
BEGIN
    FOREACH target IN ARRAY ARRAY[
        'health.allergies', 'health.chronic_conditions', 'health.medical_documents',
        'health.ocr_jobs', 'health.ocr_candidates', 'health.ai_consents',
        'medication.prescriptions', 'medication.prescription_items',
        'medication.schedule_rules', 'medication.schedule_times',
        'medication.dose_occurrences', 'medication.intake_events'
    ] LOOP
        schema_name := split_part(target, '.', 1);
        table_name := split_part(target, '.', 2);
        EXECUTE format('ALTER TABLE %I.%I ENABLE ROW LEVEL SECURITY', schema_name, table_name);
        EXECUTE format(
            'CREATE POLICY %I ON %I.%I FOR SELECT TO meditwin_system_app USING (sharing.can_access_profile(profile_id, false))',
            table_name || '_select', schema_name, table_name
        );
        EXECUTE format(
            'CREATE POLICY %I ON %I.%I FOR INSERT TO meditwin_system_app WITH CHECK (sharing.can_access_profile(profile_id, true))',
            table_name || '_insert', schema_name, table_name
        );
        EXECUTE format(
            'CREATE POLICY %I ON %I.%I FOR UPDATE TO meditwin_system_app USING (sharing.can_access_profile(profile_id, true)) WITH CHECK (sharing.can_access_profile(profile_id, true))',
            table_name || '_update', schema_name, table_name
        );
    END LOOP;
END
$rls$;

CREATE FUNCTION sharing.can_access_cabinet(p_cabinet_id uuid, p_manage boolean DEFAULT false)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, identity, sharing, health, inventory
AS $function$
    SELECT EXISTS (
        SELECT 1 FROM inventory.cabinets c
        WHERE c.id = p_cabinet_id
          AND c.deleted_at IS NULL
          AND (
              (c.profile_id IS NOT NULL AND sharing.can_access_profile(c.profile_id, p_manage))
              OR EXISTS (
                  SELECT 1 FROM sharing.family_members fm
                  WHERE fm.family_id = c.family_id
                    AND fm.user_id = audit.context_uuid('app.user_id')
                    AND fm.left_at IS NULL
              )
          )
    )
$function$;

ALTER TABLE inventory.cabinets ENABLE ROW LEVEL SECURITY;
CREATE POLICY cabinets_select ON inventory.cabinets FOR SELECT TO meditwin_system_app
    USING (sharing.can_access_cabinet(id, false));
CREATE POLICY cabinets_insert ON inventory.cabinets FOR INSERT TO meditwin_system_app
    WITH CHECK (
        (profile_id IS NOT NULL AND sharing.can_access_profile(profile_id, true))
        OR EXISTS (
            SELECT 1 FROM sharing.family_members fm
            WHERE fm.family_id = family_id
              AND fm.user_id = audit.context_uuid('app.user_id')
              AND fm.left_at IS NULL
        )
    );
CREATE POLICY cabinets_update ON inventory.cabinets FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_cabinet(id, true))
    WITH CHECK (sharing.can_access_cabinet(id, true));

ALTER TABLE inventory.stock_lots ENABLE ROW LEVEL SECURITY;
CREATE POLICY stock_lots_select ON inventory.stock_lots FOR SELECT TO meditwin_system_app
    USING (sharing.can_access_cabinet(cabinet_id, false));
CREATE POLICY stock_lots_insert ON inventory.stock_lots FOR INSERT TO meditwin_system_app
    WITH CHECK (sharing.can_access_cabinet(cabinet_id, true));
CREATE POLICY stock_lots_update ON inventory.stock_lots FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_cabinet(cabinet_id, true))
    WITH CHECK (sharing.can_access_cabinet(cabinet_id, true));

ALTER TABLE inventory.stock_movements ENABLE ROW LEVEL SECURITY;
CREATE POLICY stock_movements_select ON inventory.stock_movements FOR SELECT TO meditwin_system_app
    USING (EXISTS (
        SELECT 1 FROM inventory.stock_lots l
        WHERE l.id = stock_lot_id AND sharing.can_access_cabinet(l.cabinet_id, false)
    ));

CREATE FUNCTION sharing.can_access_family(p_family_id uuid, p_manage boolean DEFAULT false)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, identity, sharing
AS $function$
    SELECT EXISTS (
        SELECT 1 FROM sharing.families f
        WHERE f.id = p_family_id
          AND f.deleted_at IS NULL
          AND (
              f.created_by_user_id = audit.context_uuid('app.user_id')
              OR EXISTS (
                  SELECT 1 FROM sharing.family_members fm
                  WHERE fm.family_id = f.id
                    AND fm.user_id = audit.context_uuid('app.user_id')
                    AND fm.left_at IS NULL
                    AND (NOT p_manage OR fm.member_role = 'manager')
              )
          )
    )
$function$;

ALTER TABLE identity.users ENABLE ROW LEVEL SECURITY;
CREATE POLICY users_select_own ON identity.users FOR SELECT TO meditwin_system_app
    USING (id = audit.context_uuid('app.user_id'));
CREATE POLICY users_update_own ON identity.users FOR UPDATE TO meditwin_system_app
    USING (id = audit.context_uuid('app.user_id'))
    WITH CHECK (id = audit.context_uuid('app.user_id'));

ALTER TABLE identity.devices ENABLE ROW LEVEL SECURITY;
CREATE POLICY devices_own ON identity.devices TO meditwin_system_app
    USING (user_id = audit.context_uuid('app.user_id'))
    WITH CHECK (user_id = audit.context_uuid('app.user_id'));

ALTER TABLE identity.refresh_tokens ENABLE ROW LEVEL SECURITY;
CREATE POLICY refresh_tokens_own ON identity.refresh_tokens TO meditwin_system_app
    USING (user_id = audit.context_uuid('app.user_id'))
    WITH CHECK (user_id = audit.context_uuid('app.user_id'));

ALTER TABLE sharing.families ENABLE ROW LEVEL SECURITY;
CREATE POLICY families_select ON sharing.families FOR SELECT TO meditwin_system_app
    USING (sharing.can_access_family(id, false));
CREATE POLICY families_insert ON sharing.families FOR INSERT TO meditwin_system_app
    WITH CHECK (created_by_user_id = audit.context_uuid('app.user_id'));
CREATE POLICY families_update ON sharing.families FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_family(id, true))
    WITH CHECK (sharing.can_access_family(id, true));

ALTER TABLE sharing.family_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY family_members_select ON sharing.family_members FOR SELECT TO meditwin_system_app
    USING (sharing.can_access_family(family_id, false));
CREATE POLICY family_members_insert ON sharing.family_members FOR INSERT TO meditwin_system_app
    WITH CHECK (sharing.can_access_family(family_id, true));
CREATE POLICY family_members_update ON sharing.family_members FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_family(family_id, true))
    WITH CHECK (sharing.can_access_family(family_id, true));

ALTER TABLE sharing.family_invitations ENABLE ROW LEVEL SECURITY;
CREATE POLICY family_invitations_select ON sharing.family_invitations FOR SELECT TO meditwin_system_app
    USING (
        sharing.can_access_family(family_id, true)
        OR lower(invitee_email) = (
            SELECT lower(u.email) FROM identity.users u
            WHERE u.id = audit.context_uuid('app.user_id')
        )
    );
CREATE POLICY family_invitations_insert ON sharing.family_invitations FOR INSERT TO meditwin_system_app
    WITH CHECK (
        invited_by_user_id = audit.context_uuid('app.user_id')
        AND sharing.can_access_family(family_id, true)
    );
CREATE POLICY family_invitations_update ON sharing.family_invitations FOR UPDATE TO meditwin_system_app
    USING (
        sharing.can_access_family(family_id, true)
        OR accepted_by_user_id = audit.context_uuid('app.user_id')
    );

ALTER TABLE sharing.caregiver_grants ENABLE ROW LEVEL SECURITY;
CREATE POLICY caregiver_grants_select ON sharing.caregiver_grants FOR SELECT TO meditwin_system_app
    USING (
        sharing.can_access_profile(profile_id, true)
        OR caregiver_user_id = audit.context_uuid('app.user_id')
    );
CREATE POLICY caregiver_grants_insert ON sharing.caregiver_grants FOR INSERT TO meditwin_system_app
    WITH CHECK (
        granted_by_user_id = audit.context_uuid('app.user_id')
        AND sharing.can_access_profile(profile_id, true)
    );
CREATE POLICY caregiver_grants_update ON sharing.caregiver_grants FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_profile(profile_id, true));

ALTER TABLE sharing.profile_shares ENABLE ROW LEVEL SECURITY;
CREATE POLICY profile_shares_select ON sharing.profile_shares FOR SELECT TO meditwin_system_app
    USING (
        sharing.can_access_profile(profile_id, true)
        OR grantee_user_id = audit.context_uuid('app.user_id')
        OR sharing.can_access_family(grantee_family_id, false)
    );
CREATE POLICY profile_shares_insert ON sharing.profile_shares FOR INSERT TO meditwin_system_app
    WITH CHECK (
        created_by_user_id = audit.context_uuid('app.user_id')
        AND sharing.can_access_profile(profile_id, true)
    );
CREATE POLICY profile_shares_update ON sharing.profile_shares FOR UPDATE TO meditwin_system_app
    USING (sharing.can_access_profile(profile_id, true));

ALTER TABLE notification.outbox ENABLE ROW LEVEL SECURITY;
CREATE POLICY notification_outbox_own ON notification.outbox FOR SELECT TO meditwin_system_app
    USING (recipient_user_id = audit.context_uuid('app.user_id'));

ALTER TABLE sync.client_mutations ENABLE ROW LEVEL SECURITY;
CREATE POLICY client_mutations_own ON sync.client_mutations TO meditwin_system_app
    USING (actor_user_id = audit.context_uuid('app.user_id'))
    WITH CHECK (
        actor_user_id = audit.context_uuid('app.user_id')
        AND device_id = audit.context_uuid('app.device_id')
    );

ALTER TABLE sync.change_feed ENABLE ROW LEVEL SECURITY;
CREATE POLICY change_feed_visible ON sync.change_feed FOR SELECT TO meditwin_system_app
    USING (
        actor_user_id = audit.context_uuid('app.user_id')
        OR (profile_id IS NOT NULL AND sharing.can_access_profile(profile_id, false))
        OR (family_id IS NOT NULL AND sharing.can_access_family(family_id, false))
    );

ALTER TABLE sync.conflicts ENABLE ROW LEVEL SECURITY;
CREATE POLICY conflicts_own ON sync.conflicts FOR SELECT TO meditwin_system_app
    USING (EXISTS (
        SELECT 1 FROM sync.client_mutations m
        WHERE m.id = client_mutation_id
          AND m.actor_user_id = audit.context_uuid('app.user_id')
    ));

GRANT USAGE ON SCHEMA identity, sharing, health, medication, inventory, notification, sync TO meditwin_system_app;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA identity, sharing, health, medication, inventory, notification, sync TO meditwin_system_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA sync TO meditwin_system_app;
GRANT EXECUTE ON FUNCTION medication.record_intake(uuid, text, timestamptz, text, uuid, uuid, uuid, uuid) TO meditwin_system_app;
REVOKE INSERT, UPDATE ON medication.intake_events FROM meditwin_system_app;
REVOKE INSERT, UPDATE ON inventory.stock_movements FROM meditwin_system_app;

GRANT USAGE ON SCHEMA identity, sharing, health, medication, inventory, notification, sync TO meditwin_system_worker;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA identity, sharing, health, medication, inventory, notification, sync TO meditwin_system_worker;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA sync TO meditwin_system_worker;

REVOKE ALL ON SCHEMA audit FROM PUBLIC;
REVOKE ALL ON audit.events FROM PUBLIC;
GRANT USAGE ON SCHEMA audit TO meditwin_system_auditor;
GRANT SELECT ON audit.events TO meditwin_system_auditor;
