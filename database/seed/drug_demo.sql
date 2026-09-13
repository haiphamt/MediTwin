INSERT INTO ingest.sources(
    id, code, name, base_uri, license_name, trust_level
) VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'meditwin_demo', 'MediTwin synthetic demo source',
    'https://example.invalid/meditwin-demo', 'Synthetic demo data — not for medical use', 'demo'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO ingest.batches(id, source_id, status, manifest_sha256, record_count)
VALUES (
    'a1000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001',
    'ready', repeat('1', 64), 1
) ON CONFLICT (id) DO NOTHING;

INSERT INTO ingest.raw_records(
    id, source_id, batch_id, external_record_id, payload, payload_sha256, processing_status
) VALUES (
    'a2000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001',
    'a1000000-0000-0000-0000-000000000001',
    'DEMO-DRUG-1', '{"demo": true, "name": "Paracetamol Demo 500 mg"}',
    repeat('2', 64), 'accepted'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO drug_core.products(id, source_id, external_record_id, registration_number)
VALUES (
    'd0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001',
    'DEMO-DRUG-1', 'DEMO-NOT-REGULATORY'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO drug_core.product_versions(
    id, product_id, source_raw_record_id, version_number, brand_name, generic_name,
    brand_name_normalized, generic_name_normalized, strength, dosage_form, route,
    manufacturer, country_code, record_sha256, effective_from
) VALUES (
    'd1000000-0000-0000-0000-000000000001',
    'd0000000-0000-0000-0000-000000000001',
    'a2000000-0000-0000-0000-000000000001',
    1, 'Paracetamol Demo 500 mg', 'Paracetamol', '', '', '500 mg', 'tablet',
    'oral', 'Synthetic Demo Manufacturer', 'VN', repeat('3', 64),
    '2026-01-01T00:00:00Z'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO evidence.documents(
    id, source_id, external_document_id, title, canonical_uri, license_name
) VALUES (
    'e0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001',
    'DEMO-LEAFLET-1', 'Synthetic demonstration leaflet',
    'https://example.invalid/demo-leaflet', 'Synthetic demo data — not for medical use'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO evidence.document_versions(id, document_id, content_sha256)
VALUES (
    'e1000000-0000-0000-0000-000000000001',
    'e0000000-0000-0000-0000-000000000001', repeat('4', 64)
) ON CONFLICT (id) DO NOTHING;

INSERT INTO evidence.spans(
    id, document_version_id, page_number, section_path, quote_sha256, quote_text
) VALUES (
    'e2000000-0000-0000-0000-000000000001',
    'e1000000-0000-0000-0000-000000000001', 1, 'Demo section', repeat('5', 64),
    'Synthetic evidence for database demonstration only.'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO clinical.claims(
    id, product_version_id, claim_type, content, normalized_content
) VALUES (
    'c0000000-0000-0000-0000-000000000001',
    'd1000000-0000-0000-0000-000000000001',
    'warning', 'Dữ liệu tổng hợp chỉ dùng để trình diễn, không dùng cho quyết định y tế.', ''
) ON CONFLICT (id) DO NOTHING;

INSERT INTO clinical.claim_evidence(claim_id, evidence_span_id)
VALUES (
    'c0000000-0000-0000-0000-000000000001',
    'e2000000-0000-0000-0000-000000000001'
) ON CONFLICT DO NOTHING;

INSERT INTO release.releases(
    id, version, status, dataset_sha256, source_manifest, notes, published_at
) VALUES (
    'f0000000-0000-0000-0000-000000000001',
    '0.1.0-demo', 'draft', repeat('6', 64),
    '[{"source":"meditwin_demo","records":1}]',
    'Synthetic demonstration release; not for medical decisions.', NULL
) ON CONFLICT (id) DO NOTHING;

INSERT INTO release.release_items(release_id, product_version_id)
SELECT
    'f0000000-0000-0000-0000-000000000001',
    'd1000000-0000-0000-0000-000000000001'
WHERE EXISTS (
    SELECT 1 FROM release.releases
    WHERE id = 'f0000000-0000-0000-0000-000000000001' AND status = 'draft'
)
ON CONFLICT DO NOTHING;

UPDATE release.releases
SET status = 'published', published_at = clock_timestamp()
WHERE id = 'f0000000-0000-0000-0000-000000000001' AND status = 'draft';
