UPDATE sync_runtime SET suppress_outbox = 1 WHERE singleton_id = 1;

INSERT OR IGNORE INTO app_identity(singleton_id, user_id, device_id)
VALUES (
    1,
    '10000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001'
);

INSERT OR IGNORE INTO profiles(
    id, owner_user_id, profile_type, display_name, row_version, updated_at
) VALUES (
    '30000000-0000-0000-0000-000000000001',
    '10000000-0000-0000-0000-000000000001',
    'self', 'Bệnh nhân Demo', 1, '2026-09-12T00:00:00.000Z'
);

INSERT OR IGNORE INTO drug_cache(
    drug_id, drug_release_id, brand_name, generic_name, strength,
    dosage_form, normalized_search, cached_at
) VALUES (
    'd0000000-0000-0000-0000-000000000001',
    'f0000000-0000-0000-0000-000000000001',
    'Paracetamol Demo 500 mg', 'Paracetamol', '500 mg', 'tablet',
    'paracetamol demo 500 mg paracetamol', '2026-09-12T00:00:00.000Z'
);

UPDATE sync_runtime SET suppress_outbox = 0 WHERE singleton_id = 1;
