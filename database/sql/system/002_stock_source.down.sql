DROP INDEX IF EXISTS inventory.idx_stock_lots_source;

DROP VIEW IF EXISTS inventory.current_stock;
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

GRANT SELECT ON inventory.current_stock TO meditwin_system_app, meditwin_system_worker;

ALTER TABLE inventory.stock_lots
    DROP CONSTRAINT IF EXISTS ck_stock_lots_source_link,
    DROP CONSTRAINT IF EXISTS ck_stock_lots_source_type,
    DROP COLUMN IF EXISTS source_type;
