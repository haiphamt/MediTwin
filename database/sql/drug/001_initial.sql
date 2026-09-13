CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE SCHEMA IF NOT EXISTS ingest;
CREATE SCHEMA IF NOT EXISTS drug_core;
CREATE SCHEMA IF NOT EXISTS clinical;
CREATE SCHEMA IF NOT EXISTS evidence;
CREATE SCHEMA IF NOT EXISTS search;
CREATE SCHEMA IF NOT EXISTS release;
CREATE SCHEMA IF NOT EXISTS maintenance;

DO $roles$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_drug_reader') THEN
        CREATE ROLE meditwin_drug_reader NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_drug_etl') THEN
        CREATE ROLE meditwin_drug_etl NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_drug_publisher') THEN
        CREATE ROLE meditwin_drug_publisher NOLOGIN;
    END IF;
END
$roles$;

CREATE TABLE ingest.sources (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK (code = lower(code) AND code ~ '^[a-z0-9_-]+$'),
    name text NOT NULL CHECK (btrim(name) <> ''),
    base_uri text,
    license_name text NOT NULL,
    license_uri text,
    trust_level text NOT NULL DEFAULT 'secondary'
        CHECK (trust_level IN ('regulatory', 'primary', 'secondary', 'demo')),
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);

CREATE TABLE ingest.batches (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES ingest.sources(id),
    status text NOT NULL DEFAULT 'created'
        CHECK (status IN ('created', 'extracting', 'validating', 'ready', 'published', 'failed')),
    source_snapshot_at timestamptz,
    manifest_sha256 text CHECK (manifest_sha256 IS NULL OR manifest_sha256 ~ '^[0-9a-f]{64}$'),
    record_count bigint NOT NULL DEFAULT 0 CHECK (record_count >= 0),
    quarantine_count bigint NOT NULL DEFAULT 0 CHECK (quarantine_count >= 0),
    started_at timestamptz,
    finished_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
);

CREATE TABLE ingest.raw_records (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES ingest.sources(id),
    batch_id uuid NOT NULL REFERENCES ingest.batches(id),
    external_record_id text NOT NULL,
    payload jsonb NOT NULL,
    payload_sha256 text NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
    processing_status text NOT NULL DEFAULT 'pending'
        CHECK (processing_status IN ('pending', 'accepted', 'quarantined', 'superseded')),
    imported_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (source_id, external_record_id, payload_sha256)
);
CREATE INDEX idx_raw_records_batch_status ON ingest.raw_records(batch_id, processing_status);

CREATE TABLE ingest.quarantine (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    raw_record_id uuid NOT NULL REFERENCES ingest.raw_records(id),
    rule_code text NOT NULL,
    severity text NOT NULL CHECK (severity IN ('warning', 'error', 'fatal')),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    resolved_at timestamptz,
    resolution_note text
);

CREATE TABLE evidence.documents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES ingest.sources(id),
    external_document_id text,
    title text NOT NULL CHECK (btrim(title) <> ''),
    canonical_uri text,
    license_name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (source_id, external_document_id)
);

CREATE TABLE evidence.document_versions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    document_id uuid NOT NULL REFERENCES evidence.documents(id),
    version_label text,
    content_sha256 text NOT NULL CHECK (content_sha256 ~ '^[0-9a-f]{64}$'),
    object_key text,
    published_at timestamptz,
    imported_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (document_id, content_sha256)
);

CREATE TABLE evidence.spans (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    document_version_id uuid NOT NULL REFERENCES evidence.document_versions(id),
    page_number integer CHECK (page_number IS NULL OR page_number > 0),
    section_path text,
    start_offset integer CHECK (start_offset IS NULL OR start_offset >= 0),
    end_offset integer CHECK (end_offset IS NULL OR end_offset >= start_offset),
    quote_sha256 text NOT NULL CHECK (quote_sha256 ~ '^[0-9a-f]{64}$'),
    quote_text text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX idx_evidence_spans_document ON evidence.spans(document_version_id, page_number);

CREATE TABLE drug_core.ingredients (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preferred_name text NOT NULL CHECK (btrim(preferred_name) <> ''),
    normalized_name text NOT NULL,
    cas_number text,
    unii text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    retired_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE UNIQUE INDEX uq_ingredient_name_active
    ON drug_core.ingredients(normalized_name) WHERE retired_at IS NULL;
CREATE UNIQUE INDEX uq_ingredient_cas_active
    ON drug_core.ingredients(cas_number) WHERE cas_number IS NOT NULL AND retired_at IS NULL;

CREATE TABLE drug_core.products (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES ingest.sources(id),
    external_record_id text NOT NULL,
    registration_number text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    retired_at timestamptz,
    UNIQUE (source_id, external_record_id)
);
CREATE UNIQUE INDEX uq_product_registration_active
    ON drug_core.products(source_id, registration_number)
    WHERE registration_number IS NOT NULL AND retired_at IS NULL;

CREATE TABLE drug_core.product_versions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id uuid NOT NULL REFERENCES drug_core.products(id),
    source_raw_record_id uuid NOT NULL REFERENCES ingest.raw_records(id),
    version_number integer NOT NULL CHECK (version_number > 0),
    brand_name text NOT NULL CHECK (btrim(brand_name) <> ''),
    generic_name text,
    brand_name_normalized text NOT NULL,
    generic_name_normalized text,
    strength text,
    dosage_form text,
    route text,
    manufacturer text,
    country_code char(2),
    record_sha256 text NOT NULL CHECK (record_sha256 ~ '^[0-9a-f]{64}$'),
    effective_from timestamptz NOT NULL,
    effective_to timestamptz,
    is_current boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (effective_to IS NULL OR effective_to > effective_from),
    CHECK (is_current = (effective_to IS NULL)),
    UNIQUE (product_id, version_number),
    EXCLUDE USING gist (
        product_id WITH =,
        tstzrange(effective_from, effective_to, '[)') WITH &&
    )
);
CREATE UNIQUE INDEX uq_product_current_version
    ON drug_core.product_versions(product_id) WHERE is_current;
CREATE INDEX idx_product_brand_trgm
    ON drug_core.product_versions USING gin (brand_name_normalized gin_trgm_ops)
    WHERE is_current;
CREATE INDEX idx_product_generic_trgm
    ON drug_core.product_versions USING gin (generic_name_normalized gin_trgm_ops)
    WHERE is_current;

CREATE TABLE drug_core.product_ingredients (
    product_version_id uuid NOT NULL REFERENCES drug_core.product_versions(id),
    ingredient_id uuid NOT NULL REFERENCES drug_core.ingredients(id),
    amount numeric(14,4),
    unit text,
    role text NOT NULL DEFAULT 'active' CHECK (role IN ('active', 'excipient')),
    PRIMARY KEY (product_version_id, ingredient_id, role),
    CHECK (amount IS NULL OR amount > 0),
    CHECK ((amount IS NULL) = (unit IS NULL))
);

CREATE TABLE drug_core.aliases (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id uuid NOT NULL REFERENCES drug_core.products(id),
    alias text NOT NULL CHECK (btrim(alias) <> ''),
    normalized_alias text NOT NULL,
    alias_type text NOT NULL DEFAULT 'other'
        CHECK (alias_type IN ('brand', 'generic', 'ocr', 'abbreviation', 'other')),
    language_code text NOT NULL DEFAULT 'vi',
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (product_id, normalized_alias, alias_type)
);
CREATE INDEX idx_alias_trgm ON drug_core.aliases USING gin (normalized_alias gin_trgm_ops);

CREATE TABLE clinical.claims (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    product_version_id uuid NOT NULL REFERENCES drug_core.product_versions(id),
    claim_type text NOT NULL
        CHECK (claim_type IN ('indication', 'contraindication', 'dosage', 'interaction', 'side_effect', 'warning')),
    content text NOT NULL CHECK (btrim(content) <> ''),
    normalized_content text NOT NULL,
    severity text CHECK (severity IN ('low', 'moderate', 'high', 'critical')),
    review_status text NOT NULL DEFAULT 'unreviewed'
        CHECK (review_status IN ('unreviewed', 'verified', 'rejected')),
    reviewed_by text,
    reviewed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (
        (review_status = 'unreviewed' AND reviewed_at IS NULL AND reviewed_by IS NULL)
        OR (review_status IN ('verified', 'rejected') AND reviewed_at IS NOT NULL AND reviewed_by IS NOT NULL)
    )
);
CREATE INDEX idx_claim_content_trgm ON clinical.claims USING gin (normalized_content gin_trgm_ops);

CREATE TABLE clinical.claim_evidence (
    claim_id uuid NOT NULL REFERENCES clinical.claims(id) ON DELETE CASCADE,
    evidence_span_id uuid NOT NULL REFERENCES evidence.spans(id),
    relation text NOT NULL DEFAULT 'supports' CHECK (relation IN ('supports', 'contradicts', 'context')),
    PRIMARY KEY (claim_id, evidence_span_id)
);

CREATE TABLE search.rag_chunks (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    product_version_id uuid REFERENCES drug_core.product_versions(id),
    document_version_id uuid NOT NULL REFERENCES evidence.document_versions(id),
    evidence_span_id uuid REFERENCES evidence.spans(id),
    chunk_index integer NOT NULL CHECK (chunk_index >= 0),
    content text NOT NULL CHECK (btrim(content) <> ''),
    normalized_content text NOT NULL DEFAULT '',
    search_vector tsvector,
    embedding_model text,
    embedding vector(1536),
    content_sha256 text NOT NULL CHECK (content_sha256 ~ '^[0-9a-f]{64}$'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (document_version_id, chunk_index, content_sha256)
);
CREATE INDEX idx_rag_chunks_fts ON search.rag_chunks USING gin(search_vector);
CREATE INDEX idx_rag_chunks_trgm ON search.rag_chunks USING gin(normalized_content gin_trgm_ops);
CREATE INDEX idx_rag_chunks_embedding ON search.rag_chunks
    USING hnsw (embedding vector_cosine_ops) WHERE embedding IS NOT NULL;

CREATE TABLE release.releases (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    version text NOT NULL UNIQUE CHECK (version ~ '^[0-9]+\.[0-9]+\.[0-9]+([+-][A-Za-z0-9.-]+)?$'),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
    dataset_sha256 text CHECK (dataset_sha256 IS NULL OR dataset_sha256 ~ '^[0-9a-f]{64}$'),
    source_manifest jsonb NOT NULL DEFAULT '[]'::jsonb,
    notes text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    CHECK ((status = 'published') = (published_at IS NOT NULL))
);

CREATE TABLE release.release_items (
    release_id uuid NOT NULL REFERENCES release.releases(id),
    product_version_id uuid NOT NULL REFERENCES drug_core.product_versions(id),
    PRIMARY KEY (release_id, product_version_id)
);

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

CREATE FUNCTION maintenance.normalize_text(value text)
RETURNS text
LANGUAGE sql
STABLE
AS $function$
    SELECT lower(regexp_replace(unaccent(coalesce(value, '')), '[^[:alnum:]]+', ' ', 'g'))
$function$;

CREATE FUNCTION maintenance.prepare_product_version()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.brand_name_normalized := maintenance.normalize_text(NEW.brand_name);
    NEW.generic_name_normalized := maintenance.normalize_text(NEW.generic_name);
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prepare_ingredient()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.normalized_name := maintenance.normalize_text(NEW.preferred_name);
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prepare_alias()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.normalized_alias := maintenance.normalize_text(NEW.alias);
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prepare_claim()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.normalized_content := maintenance.normalize_text(NEW.content);
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prepare_rag_chunk()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.normalized_content := maintenance.normalize_text(NEW.content);
    NEW.search_vector := to_tsvector('simple', NEW.normalized_content);
    RETURN NEW;
END
$function$;

CREATE FUNCTION maintenance.prevent_published_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
DECLARE
    release_status text;
BEGIN
    IF TG_TABLE_SCHEMA = 'release' AND TG_TABLE_NAME = 'releases' THEN
        release_status := OLD.status;
    ELSE
        SELECT status INTO release_status
        FROM release.releases
        WHERE id = coalesce(NEW.release_id, OLD.release_id);
    END IF;
    IF release_status = 'published' THEN
        RAISE EXCEPTION 'Published Drug DB releases are immutable' USING ERRCODE = '55000';
    END IF;
    RETURN coalesce(NEW, OLD);
END
$function$;

CREATE FUNCTION maintenance.prevent_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    RAISE EXCEPTION '%.% is append-only', TG_TABLE_SCHEMA, TG_TABLE_NAME
        USING ERRCODE = '55000';
END
$function$;

CREATE FUNCTION clinical.assert_claim_has_evidence()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
DECLARE
    target_claim_id uuid;
BEGIN
    IF TG_TABLE_NAME = 'claims' THEN
        target_claim_id := coalesce(NEW.id, OLD.id);
    ELSE
        target_claim_id := coalesce(NEW.claim_id, OLD.claim_id);
    END IF;
    IF EXISTS (SELECT 1 FROM clinical.claims WHERE id = target_claim_id)
       AND NOT EXISTS (SELECT 1 FROM clinical.claim_evidence WHERE claim_id = target_claim_id) THEN
        RAISE EXCEPTION 'Clinical claim % has no evidence span', target_claim_id
            USING ERRCODE = '23514';
    END IF;
    RETURN coalesce(NEW, OLD);
END
$function$;

CREATE FUNCTION ingest.publish_product_version(
    p_product_id uuid,
    p_raw_record_id uuid,
    p_brand_name text,
    p_generic_name text,
    p_strength text,
    p_dosage_form text,
    p_route text,
    p_manufacturer text,
    p_country_code char(2),
    p_record_sha256 text,
    p_effective_from timestamptz DEFAULT clock_timestamp()
)
RETURNS uuid
LANGUAGE plpgsql
AS $function$
DECLARE
    next_version integer;
    version_id uuid;
BEGIN
    PERFORM 1 FROM drug_core.products WHERE id = p_product_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product not found';
    END IF;

    UPDATE drug_core.product_versions
    SET effective_to = p_effective_from, is_current = false
    WHERE product_id = p_product_id AND is_current;

    SELECT coalesce(max(version_number), 0) + 1 INTO next_version
    FROM drug_core.product_versions WHERE product_id = p_product_id;

    INSERT INTO drug_core.product_versions(
        product_id, source_raw_record_id, version_number, brand_name, generic_name,
        brand_name_normalized, generic_name_normalized, strength, dosage_form, route,
        manufacturer, country_code, record_sha256, effective_from, is_current
    ) VALUES (
        p_product_id, p_raw_record_id, next_version, p_brand_name, p_generic_name,
        '', '', p_strength, p_dosage_form, p_route, p_manufacturer, p_country_code,
        p_record_sha256, p_effective_from, true
    ) RETURNING id INTO version_id;
    RETURN version_id;
END
$function$;

CREATE FUNCTION search.find_products(p_query text, p_limit integer DEFAULT 20)
RETURNS TABLE(
    product_id uuid,
    product_version_id uuid,
    brand_name text,
    generic_name text,
    strength text,
    score real
)
LANGUAGE sql
STABLE
AS $function$
    WITH query AS (
        SELECT maintenance.normalize_text(p_query) AS normalized
    ), candidates AS (
        SELECT
            pv.product_id,
            pv.id,
            pv.brand_name,
            pv.generic_name,
            pv.strength,
            greatest(
                similarity(pv.brand_name_normalized, q.normalized),
                similarity(coalesce(pv.generic_name_normalized, ''), q.normalized),
                coalesce(max(similarity(a.normalized_alias, q.normalized)), 0)
            )::real AS score
        FROM drug_core.product_versions pv
        CROSS JOIN query q
        LEFT JOIN drug_core.aliases a ON a.product_id = pv.product_id
        WHERE pv.is_current
          AND (
              pv.brand_name_normalized % q.normalized
              OR coalesce(pv.generic_name_normalized, '') % q.normalized
              OR a.normalized_alias % q.normalized
          )
        GROUP BY pv.product_id, pv.id, pv.brand_name, pv.generic_name, pv.strength,
                 pv.brand_name_normalized, pv.generic_name_normalized, q.normalized
    )
    SELECT * FROM candidates ORDER BY score DESC, brand_name LIMIT greatest(1, least(p_limit, 100))
$function$;

DO $triggers$
DECLARE
    target text;
    schema_name text;
    table_name text;
BEGIN
    FOREACH target IN ARRAY ARRAY[
        'ingest.sources', 'ingest.batches', 'evidence.documents',
        'drug_core.ingredients', 'clinical.claims'
    ] LOOP
        schema_name := split_part(target, '.', 1);
        table_name := split_part(target, '.', 2);
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE ON %I.%I FOR EACH ROW EXECUTE FUNCTION maintenance.touch_row()',
            'trg_' || table_name || '_touch', schema_name, table_name
        );
    END LOOP;
END
$triggers$;

CREATE TRIGGER trg_product_version_normalize
    BEFORE INSERT OR UPDATE OF brand_name, generic_name ON drug_core.product_versions
    FOR EACH ROW EXECUTE FUNCTION maintenance.prepare_product_version();
CREATE TRIGGER trg_ingredient_normalize
    BEFORE INSERT OR UPDATE OF preferred_name ON drug_core.ingredients
    FOR EACH ROW EXECUTE FUNCTION maintenance.prepare_ingredient();
CREATE TRIGGER trg_alias_normalize
    BEFORE INSERT OR UPDATE OF alias ON drug_core.aliases
    FOR EACH ROW EXECUTE FUNCTION maintenance.prepare_alias();
CREATE TRIGGER trg_claim_normalize
    BEFORE INSERT OR UPDATE OF content ON clinical.claims
    FOR EACH ROW EXECUTE FUNCTION maintenance.prepare_claim();
CREATE TRIGGER trg_rag_chunk_prepare
    BEFORE INSERT OR UPDATE OF content ON search.rag_chunks
    FOR EACH ROW EXECUTE FUNCTION maintenance.prepare_rag_chunk();

CREATE CONSTRAINT TRIGGER trg_claim_evidence_required
    AFTER INSERT OR UPDATE ON clinical.claims
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION clinical.assert_claim_has_evidence();
CREATE CONSTRAINT TRIGGER trg_claim_evidence_delete_guard
    AFTER DELETE ON clinical.claim_evidence
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION clinical.assert_claim_has_evidence();

CREATE TRIGGER trg_release_immutable
    BEFORE UPDATE OR DELETE ON release.releases
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_published_mutation();
CREATE TRIGGER trg_release_items_immutable
    BEFORE INSERT OR UPDATE OR DELETE ON release.release_items
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_published_mutation();

CREATE TRIGGER trg_raw_records_immutable
    BEFORE UPDATE OR DELETE ON ingest.raw_records
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();
CREATE TRIGGER trg_document_versions_immutable
    BEFORE UPDATE OR DELETE ON evidence.document_versions
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();
CREATE TRIGGER trg_evidence_spans_immutable
    BEFORE UPDATE OR DELETE ON evidence.spans
    FOR EACH ROW EXECUTE FUNCTION maintenance.prevent_mutation();

GRANT USAGE ON SCHEMA drug_core, clinical, evidence, search, release TO meditwin_drug_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA drug_core, clinical, evidence, search, release TO meditwin_drug_reader;
GRANT EXECUTE ON FUNCTION search.find_products(text, integer) TO meditwin_drug_reader;

GRANT USAGE ON SCHEMA ingest, drug_core, clinical, evidence, search TO meditwin_drug_etl;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA ingest, drug_core, clinical, evidence, search TO meditwin_drug_etl;
GRANT EXECUTE ON FUNCTION ingest.publish_product_version(uuid, uuid, text, text, text, text, text, text, char, text, timestamptz) TO meditwin_drug_etl;

GRANT meditwin_drug_etl TO meditwin_drug_publisher;
GRANT USAGE ON SCHEMA release TO meditwin_drug_publisher;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA release TO meditwin_drug_publisher;
