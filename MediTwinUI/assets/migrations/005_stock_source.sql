ALTER TABLE stock_lots
    ADD COLUMN source_type TEXT NOT NULL DEFAULT 'self_purchased'
        CHECK (source_type IN ('prescription', 'self_purchased'));

UPDATE stock_lots
SET source_type = CASE
    WHEN prescription_item_id IS NULL THEN 'self_purchased'
    ELSE 'prescription'
END;

CREATE TRIGGER trg_stock_lots_source_insert
BEFORE INSERT ON stock_lots
WHEN (NEW.source_type = 'prescription' AND NEW.prescription_item_id IS NULL)
  OR (NEW.source_type = 'self_purchased' AND NEW.prescription_item_id IS NOT NULL)
BEGIN
    SELECT RAISE(ABORT, 'stock_lots source_type does not match prescription_item_id');
END;

CREATE TRIGGER trg_stock_lots_source_update
BEFORE UPDATE OF source_type, prescription_item_id ON stock_lots
WHEN (NEW.source_type = 'prescription' AND NEW.prescription_item_id IS NULL)
  OR (NEW.source_type = 'self_purchased' AND NEW.prescription_item_id IS NOT NULL)
BEGIN
    SELECT RAISE(ABORT, 'stock_lots source_type does not match prescription_item_id');
END;

CREATE INDEX idx_stock_lots_source
    ON stock_lots(cabinet_id, source_type, prescription_item_id)
    WHERE deleted_at IS NULL;

DROP VIEW current_stock;
CREATE VIEW current_stock AS
SELECT
    l.id AS stock_lot_id,
    l.cabinet_id,
    l.profile_id,
    l.drug_id,
    l.drug_name_snapshot,
    l.unit,
    l.expires_on,
    max(coalesce(sum(m.quantity_delta), 0), 0) AS quantity,
    l.source_type,
    l.prescription_item_id
FROM stock_lots l
LEFT JOIN stock_movements m ON m.stock_lot_id = l.id
WHERE l.deleted_at IS NULL
GROUP BY l.id;

DROP TRIGGER trg_stock_lots_insert_outbox;
DROP TRIGGER trg_stock_lots_update_outbox;

CREATE TRIGGER trg_stock_lots_insert_outbox AFTER INSERT ON stock_lots
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.stock_lots', NEW.id, 'insert', 0,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'cabinet_id', NEW.cabinet_id,
                    'source_type', NEW.source_type, 'prescription_item_id', NEW.prescription_item_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'is_custom_drug', NEW.is_custom_drug, 'drug_name_snapshot', NEW.drug_name_snapshot,
                    'strength_snapshot', NEW.strength_snapshot, 'unit', NEW.unit,
                    'lot_number', NEW.lot_number, 'expires_on', NEW.expires_on,
                    'tracking_enabled', NEW.tracking_enabled, 'low_stock_threshold', NEW.low_stock_threshold,
                    'row_version', NEW.row_version, 'updated_at', NEW.updated_at, 'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
END;

CREATE TRIGGER trg_stock_lots_update_outbox
AFTER UPDATE OF cabinet_id, source_type, prescription_item_id, drug_id, drug_release_id, is_custom_drug, drug_name_snapshot, strength_snapshot, unit, lot_number, expires_on, tracking_enabled, low_stock_threshold, deleted_at ON stock_lots
WHEN (SELECT suppress_outbox FROM sync_runtime WHERE singleton_id = 1) = 0
BEGIN
    INSERT INTO mutation_queue(mutation_id, device_id, entity_type, entity_id, operation, base_version, payload, occurred_at)
    VALUES (
        lower(hex(randomblob(16))), (SELECT device_id FROM app_identity WHERE singleton_id = 1),
        'inventory.stock_lots', NEW.id,
        CASE WHEN NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN 'delete' ELSE 'update' END,
        OLD.row_version,
        json_object('id', NEW.id, 'profile_id', NEW.profile_id, 'cabinet_id', NEW.cabinet_id,
                    'source_type', NEW.source_type, 'prescription_item_id', NEW.prescription_item_id,
                    'drug_id', NEW.drug_id, 'drug_release_id', NEW.drug_release_id,
                    'is_custom_drug', NEW.is_custom_drug, 'drug_name_snapshot', NEW.drug_name_snapshot,
                    'strength_snapshot', NEW.strength_snapshot, 'unit', NEW.unit,
                    'lot_number', NEW.lot_number, 'expires_on', NEW.expires_on,
                    'tracking_enabled', NEW.tracking_enabled, 'low_stock_threshold', NEW.low_stock_threshold,
                    'row_version', OLD.row_version + 1, 'updated_at', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'),
                    'deleted_at', NEW.deleted_at),
        strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
    );
    UPDATE stock_lots SET row_version = OLD.row_version + 1,
        updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = NEW.id;
END;
