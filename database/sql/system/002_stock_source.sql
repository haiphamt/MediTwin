ALTER TABLE inventory.stock_lots
    ADD COLUMN source_type text;

UPDATE inventory.stock_lots
SET source_type = CASE
    WHEN prescription_item_id IS NULL THEN 'self_purchased'
    ELSE 'prescription'
END;

ALTER TABLE inventory.stock_lots
    ALTER COLUMN source_type SET DEFAULT 'self_purchased',
    ALTER COLUMN source_type SET NOT NULL,
    ADD CONSTRAINT ck_stock_lots_source_type
        CHECK (source_type IN ('prescription', 'self_purchased')),
    ADD CONSTRAINT ck_stock_lots_source_link
        CHECK (
            (source_type = 'prescription' AND prescription_item_id IS NOT NULL)
            OR
            (source_type = 'self_purchased' AND prescription_item_id IS NULL)
        );

CREATE INDEX idx_stock_lots_source
    ON inventory.stock_lots(cabinet_id, source_type, prescription_item_id)
    WHERE deleted_at IS NULL;

CREATE OR REPLACE VIEW inventory.current_stock WITH (security_invoker = true) AS
SELECT
    l.id AS stock_lot_id,
    l.cabinet_id,
    l.profile_id,
    l.drug_id,
    l.drug_name_snapshot,
    l.unit,
    l.expires_on,
    greatest(coalesce(sum(m.quantity_delta), 0), 0)::numeric(12,3) AS quantity,
    l.source_type,
    l.prescription_item_id
FROM inventory.stock_lots l
LEFT JOIN inventory.stock_movements m ON m.stock_lot_id = l.id
WHERE l.deleted_at IS NULL
GROUP BY l.id;

GRANT SELECT ON inventory.current_stock TO meditwin_system_app, meditwin_system_worker;

COMMENT ON COLUMN inventory.stock_lots.source_type IS
    'Inventory origin: prescription links to prescription_item_id; self_purchased must not link to a prescription item.';
