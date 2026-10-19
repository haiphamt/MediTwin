ALTER TABLE intake_events ADD COLUMN stock_lot_id TEXT;
ALTER TABLE intake_events ADD COLUMN dose_quantity REAL CHECK (dose_quantity IS NULL OR dose_quantity > 0);

CREATE TRIGGER trg_intake_events_insert_outbox AFTER INSERT ON intake_events
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        NEW.mutation_id, NEW.device_id, 'medication.record_intake', NEW.id, 'command', NULL,
        json_object('intake_event_id', NEW.id, 'profile_id', NEW.profile_id,
                    'occurrence_id', NEW.occurrence_id, 'action',
                    CASE WHEN NEW.event_type = 'skipped' THEN 'skipped' ELSE 'taken' END,
                    'actual_at', NEW.actual_at, 'reason', NEW.reason,
                    'actor_user_id', NEW.recorded_by_user_id, 'device_id', NEW.device_id,
                    'mutation_id', NEW.mutation_id, 'stock_lot_id', NEW.stock_lot_id,
                    'dose_quantity', NEW.dose_quantity),
        NEW.created_at
    );
END;

CREATE TRIGGER trg_intake_events_no_update
BEFORE UPDATE ON intake_events
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    SELECT RAISE(ABORT, 'intake_events is append-only; create a correction event');
END;

CREATE TRIGGER trg_intake_events_no_delete
BEFORE DELETE ON intake_events
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    SELECT RAISE(ABORT, 'intake_events is append-only; create a correction event');
END;

CREATE TRIGGER trg_stock_movements_insert_outbox AFTER INSERT ON stock_movements
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
 AND NEW.intake_event_id IS NULL
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        coalesce(NEW.mutation_id, lower(hex(randomblob(16)))),
        coalesce(NEW.device_id, (SELECT device_id FROM app_identity WHERE singleton_id = 1)),
        'inventory.stock_movements', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'stock_lot_id', NEW.stock_lot_id,
                    'movement_type', NEW.movement_type, 'quantity_delta', NEW.quantity_delta,
                    'intake_event_id', NEW.intake_event_id, 'recorded_by_user_id', NEW.recorded_by_user_id,
                    'device_id', NEW.device_id, 'mutation_id', NEW.mutation_id,
                    'reason', NEW.reason, 'created_at', NEW.created_at),
        NEW.created_at
    );
END;

CREATE TRIGGER trg_stock_movements_no_update
BEFORE UPDATE ON stock_movements
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    SELECT RAISE(ABORT, 'stock_movements is append-only; create a compensating movement');
END;

CREATE TRIGGER trg_stock_movements_no_delete
BEFORE DELETE ON stock_movements
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    SELECT RAISE(ABORT, 'stock_movements is append-only; create a compensating movement');
END;

CREATE TRIGGER trg_profiles_no_hard_delete BEFORE DELETE ON profiles
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'profiles requires soft delete'); END;

CREATE TRIGGER trg_prescriptions_no_hard_delete BEFORE DELETE ON prescriptions
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'prescriptions requires soft delete'); END;

CREATE TRIGGER trg_prescription_items_no_hard_delete BEFORE DELETE ON prescription_items
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'prescription_items requires soft delete'); END;

CREATE TRIGGER trg_schedule_rules_no_hard_delete BEFORE DELETE ON schedule_rules
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'schedule_rules requires soft delete'); END;

CREATE TRIGGER trg_schedule_times_no_hard_delete BEFORE DELETE ON schedule_times
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'schedule_times requires soft delete'); END;

CREATE TRIGGER trg_dose_occurrences_no_hard_delete BEFORE DELETE ON dose_occurrences
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'dose_occurrences requires soft delete'); END;

CREATE TRIGGER trg_cabinets_no_hard_delete BEFORE DELETE ON cabinets
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'cabinets requires soft delete'); END;

CREATE TRIGGER trg_stock_lots_no_hard_delete BEFORE DELETE ON stock_lots
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN SELECT RAISE(ABORT, 'stock_lots requires soft delete'); END;
