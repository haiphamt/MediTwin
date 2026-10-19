-- Local writes produce idempotent full-record mutations. Server-applied writes
-- set sync_runtime.suppress_outbox = 1 and retain the server row_version.

CREATE TRIGGER trg_profiles_insert_outbox AFTER INSERT ON profiles
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.profiles', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'owner_user_id', NEW.owner_user_id, 'family_id', NEW.family_id,
                    'profile_type', NEW.profile_type, 'display_name', NEW.display_name,
                    'date_of_birth', NEW.date_of_birth, 'sex_at_birth', NEW.sex_at_birth,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_profiles_update_outbox
AFTER UPDATE OF owner_user_id, family_id, profile_type, display_name, date_of_birth, sex_at_birth, deleted_at ON profiles
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'health.profiles', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'owner_user_id', NEW.owner_user_id, 'family_id', NEW.family_id,
                    'profile_type', NEW.profile_type, 'display_name', NEW.display_name,
                    'date_of_birth', NEW.date_of_birth, 'sex_at_birth', NEW.sex_at_birth,
                    'row_version', OLD.row_version + 1, 'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
                    'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE profiles SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_prescriptions_insert_outbox AFTER INSERT ON prescriptions
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.prescriptions', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'source_document_id', NEW.source_document_id,
                    'prescriber_name', NEW.prescriber_name, 'diagnosis', NEW.diagnosis,
                    'prescribed_on', NEW.prescribed_on, 'status', NEW.status, 'verified_at', NEW.verified_at,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_prescriptions_update_outbox
AFTER UPDATE OF source_document_id, prescriber_name, diagnosis, prescribed_on, status, verified_at, deleted_at ON prescriptions
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.prescriptions', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'source_document_id', NEW.source_document_id,
                    'prescriber_name', NEW.prescriber_name, 'diagnosis', NEW.diagnosis,
                    'prescribed_on', NEW.prescribed_on, 'status', NEW.status, 'verified_at', NEW.verified_at,
                    'row_version', OLD.row_version + 1, 'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
                    'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE prescriptions SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_prescription_items_insert_outbox AFTER INSERT ON prescription_items
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.prescription_items', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'prescription_id', NEW.prescription_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'is_custom_drug', NEW.is_custom_drug, 'drug_name_snapshot', NEW.drug_name_snapshot,
                    'strength_snapshot', NEW.strength_snapshot, 'dosage_form_snapshot', NEW.dosage_form_snapshot,
                    'dose_amount', NEW.dose_amount, 'dose_unit', NEW.dose_unit, 'instructions', NEW.instructions,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_prescription_items_update_outbox
AFTER UPDATE OF drug_id, drug_release_id, is_custom_drug, drug_name_snapshot, strength_snapshot, dosage_form_snapshot, dose_amount, dose_unit, instructions, deleted_at ON prescription_items
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.prescription_items', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'prescription_id', NEW.prescription_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'is_custom_drug', NEW.is_custom_drug, 'drug_name_snapshot', NEW.drug_name_snapshot,
                    'strength_snapshot', NEW.strength_snapshot, 'dosage_form_snapshot', NEW.dosage_form_snapshot,
                    'dose_amount', NEW.dose_amount, 'dose_unit', NEW.dose_unit, 'instructions', NEW.instructions,
                    'row_version', OLD.row_version + 1, 'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
                    'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE prescription_items SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_schedule_rules_insert_outbox AFTER INSERT ON schedule_rules
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.schedule_rules', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'prescription_item_id', NEW.prescription_item_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'drug_name_snapshot', NEW.drug_name_snapshot, 'dose_amount', NEW.dose_amount,
                    'dose_unit', NEW.dose_unit, 'recurrence_type', NEW.recurrence_type,
                    'interval_days', NEW.interval_days, 'weekdays_json', NEW.weekdays_json,
                    'meal_relation', NEW.meal_relation, 'start_date', NEW.start_date, 'end_date', NEW.end_date,
                    'timezone', NEW.timezone, 'status', NEW.status, 'row_version', NEW.row_version,
                    'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_schedule_rules_update_outbox
AFTER UPDATE OF prescription_item_id, drug_id, drug_release_id, drug_name_snapshot, dose_amount, dose_unit, recurrence_type, interval_days, weekdays_json, meal_relation, start_date, end_date, timezone, status, deleted_at ON schedule_rules
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.schedule_rules', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'prescription_item_id', NEW.prescription_item_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'drug_name_snapshot', NEW.drug_name_snapshot, 'dose_amount', NEW.dose_amount,
                    'dose_unit', NEW.dose_unit, 'recurrence_type', NEW.recurrence_type,
                    'interval_days', NEW.interval_days, 'weekdays_json', NEW.weekdays_json,
                    'meal_relation', NEW.meal_relation, 'start_date', NEW.start_date, 'end_date', NEW.end_date,
                    'timezone', NEW.timezone, 'status', NEW.status, 'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE schedule_rules SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_schedule_times_insert_outbox AFTER INSERT ON schedule_times
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.schedule_times', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'schedule_id', NEW.schedule_id,
                    'local_time', NEW.local_time, 'row_version', NEW.row_version,
                    'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_schedule_times_update_outbox
AFTER UPDATE OF local_time, deleted_at ON schedule_times
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.schedule_times', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'schedule_id', NEW.schedule_id,
                    'local_time', NEW.local_time, 'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE schedule_times SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_dose_occurrences_insert_outbox AFTER INSERT ON dose_occurrences
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.dose_occurrences', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'schedule_id', NEW.schedule_id,
                    'scheduled_for', NEW.scheduled_for, 'status', NEW.status, 'snooze_count', NEW.snooze_count,
                    'last_snoozed_at', NEW.last_snoozed_at, 'row_version', NEW.row_version,
                    'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_dose_occurrences_update_outbox
AFTER UPDATE OF scheduled_for, status, snooze_count, last_snoozed_at, deleted_at ON dose_occurrences
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'medication.dose_occurrences', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'schedule_id', NEW.schedule_id,
                    'scheduled_for', NEW.scheduled_for, 'status', NEW.status, 'snooze_count', NEW.snooze_count,
                    'last_snoozed_at', NEW.last_snoozed_at, 'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE dose_occurrences SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_cabinets_insert_outbox AFTER INSERT ON cabinets
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.cabinets', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'family_id', NEW.family_id,
                    'name', NEW.name, 'cabinet_type', NEW.cabinet_type, 'row_version', NEW.row_version,
                    'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_cabinets_update_outbox
AFTER UPDATE OF profile_id, family_id, name, cabinet_type, deleted_at ON cabinets
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.cabinets', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'family_id', NEW.family_id,
                    'name', NEW.name, 'cabinet_type', NEW.cabinet_type, 'row_version', OLD.row_version + 1,
                    'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE cabinets SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;

CREATE TRIGGER trg_stock_lots_insert_outbox AFTER INSERT ON stock_lots
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.stock_lots', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'cabinet_id', NEW.cabinet_id,
                    'prescription_item_id', NEW.prescription_item_id, 'drug_id', NEW.drug_id,
                    'drug_release_id', NEW.drug_release_id, 'is_custom_drug', NEW.is_custom_drug,
                    'drug_name_snapshot', NEW.drug_name_snapshot, 'strength_snapshot', NEW.strength_snapshot,
                    'unit', NEW.unit, 'lot_number', NEW.lot_number, 'expires_on', NEW.expires_on,
                    'tracking_enabled', NEW.tracking_enabled, 'low_stock_threshold', NEW.low_stock_threshold,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_stock_lots_update_outbox
AFTER UPDATE OF cabinet_id, prescription_item_id, drug_id, drug_release_id, is_custom_drug, drug_name_snapshot, strength_snapshot, unit, lot_number, expires_on, tracking_enabled, low_stock_threshold, deleted_at ON stock_lots
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.stock_lots', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'cabinet_id', NEW.cabinet_id,
                    'prescription_item_id', NEW.prescription_item_id, 'drug_id', NEW.drug_id,
                    'drug_release_id', NEW.drug_release_id, 'is_custom_drug', NEW.is_custom_drug,
                    'drug_name_snapshot', NEW.drug_name_snapshot, 'strength_snapshot', NEW.strength_snapshot,
                    'unit', NEW.unit, 'lot_number', NEW.lot_number, 'expires_on', NEW.expires_on,
                    'tracking_enabled', NEW.tracking_enabled, 'low_stock_threshold', NEW.low_stock_threshold,
                    'row_version', OLD.row_version + 1, 'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
                    'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE stock_lots SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;
