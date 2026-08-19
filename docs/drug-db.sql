-- ============================================================================
-- MediTwin – DRUG DB (PostgreSQL 2) – "CSDL Cứng" (độc lập, chủ yếu chỉ đọc)
-- Từ điển thuốc Quốc gia: biệt dược, hoạt chất, công dụng (chỉ định),
-- chống chỉ định, liều dùng, tác dụng phụ.
--
-- Database này tách riêng khỏi System DB:
--   * Nội dung do admin/ETL nạp, người dùng KHÔNG ghi vào đây.
--   * System DB tham chiếu bằng uuid (tham chiếu logic, không FK chéo DB).
--   * Phục vụ 2 truy vấn chính:
--       (1) Tra cứu thuốc cho người dùng (theo tên, không dấu, gần đúng).
--       (2) Khớp text OCR bóc tách được với danh mục (fuzzy match).
--
-- Yêu cầu extension: pg_trgm (so khớp gần đúng), unaccent (bỏ dấu tiếng Việt).
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;

BEGIN;

CREATE TABLE drugs (
    id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    brand_name           varchar(200) NOT NULL,          -- tên biệt dược (Panadol Extra)
    brand_name_norm      varchar(200) NOT NULL,          -- tên chuẩn hóa: thường + bỏ dấu
                                                         -- (backend/ETL sinh khi nạp liệu)
    registration_number  varchar(50),                    -- số đăng ký lưu hành (duy nhất nếu có)
    manufacturer         varchar(200),
    dosage_form          varchar(100),                   -- viên nén, siro, thuốc tiêm...
    unit                 varchar(50),
    usage_route          varchar(100),                   -- đường dùng: uống, tiêm, bôi...
    dosage_guide         text,                           -- liều dùng khuyến cáo
    description          text,
    image_url            text,
    UNIQUE (registration_number)
);

CREATE TABLE active_ingredients (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    ingredient_name  varchar(200) NOT NULL,              -- tên tiếng Việt (paracetamol)
    inn_name         varchar(200),                       -- tên quốc tế (INN)
    description      text
);

-- Một thuốc chứa nhiều hoạt chất; một hoạt chất có trong nhiều thuốc.
CREATE TABLE drug_ingredients (
    drug_id        uuid NOT NULL REFERENCES drugs(id) ON DELETE CASCADE,
    ingredient_id  uuid NOT NULL REFERENCES active_ingredients(id) ON DELETE CASCADE,
    strength       varchar(50),                          -- hàm lượng: 500mg
    PRIMARY KEY (drug_id, ingredient_id)
);

-- Tên gọi khác / cách viết thường gặp của thuốc (kể cả cách viết sai phổ biến,
-- tên không dấu, tên viết tắt trên đơn) — tăng tỉ lệ khớp khi OCR.
CREATE TABLE drug_aliases (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    drug_id     uuid NOT NULL REFERENCES drugs(id) ON DELETE CASCADE,
    alias       varchar(200) NOT NULL,
    alias_norm  varchar(200) NOT NULL                    -- thường + bỏ dấu
);

CREATE TABLE indications (
    id       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    drug_id  uuid NOT NULL REFERENCES drugs(id) ON DELETE CASCADE,
    content  text NOT NULL                               -- công dụng / trường hợp dùng
);

CREATE TABLE contraindications (
    id       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    drug_id  uuid NOT NULL REFERENCES drugs(id) ON DELETE CASCADE,
    content  text NOT NULL                               -- trường hợp không được dùng
);

CREATE TABLE side_effects (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    drug_id    uuid NOT NULL REFERENCES drugs(id) ON DELETE CASCADE,
    content    text NOT NULL,
    frequency  varchar(10) CHECK (frequency IN ('common', 'uncommon', 'rare'))
);

-- ============================================================
-- INDEX TRA CỨU & FUZZY MATCH
-- ============================================================

-- Tra cứu chính xác/tiền tố theo tên chuẩn hóa
CREATE INDEX idx_drugs_brand_norm       ON drugs (brand_name_norm);
CREATE INDEX idx_aliases_norm           ON drug_aliases (alias_norm);
CREATE INDEX idx_ingredients_name       ON active_ingredients (lower(ingredient_name));

-- GIN trigram: tìm gần đúng (similarity) cho text OCR nhiễu
CREATE INDEX idx_drugs_brand_trgm       ON drugs USING gin (brand_name_norm gin_trgm_ops);
CREATE INDEX idx_aliases_trgm           ON drug_aliases USING gin (alias_norm gin_trgm_ops);
CREATE INDEX idx_ingredients_trgm       ON active_ingredients USING gin (lower(ingredient_name) gin_trgm_ops);

CREATE INDEX idx_drug_ingredients_ing   ON drug_ingredients (ingredient_id);
CREATE INDEX idx_indications_drug       ON indications (drug_id);
CREATE INDEX idx_contraindications_drug ON contraindications (drug_id);
CREATE INDEX idx_side_effects_drug      ON side_effects (drug_id);

COMMIT;

-- ============================================================================
-- THAM KHẢO: truy vấn khớp tên thuốc từ text OCR (dùng trong FastAPI Worker)
-- ============================================================================
-- Chuẩn hóa chuỗi OCR ở backend (lower + bỏ dấu) rồi chạy:
--
--   SELECT d.id, d.brand_name,
--          greatest(similarity(d.brand_name_norm, :ocr_text_norm),
--                   coalesce(max(similarity(a.alias_norm, :ocr_text_norm)), 0)
--          ) AS score
--   FROM drugs d
--   LEFT JOIN drug_aliases a ON a.drug_id = d.id
--   WHERE d.brand_name_norm % :ocr_text_norm     -- toán tử % của pg_trgm
--      OR a.alias_norm % :ocr_text_norm
--   GROUP BY d.id, d.brand_name
--   ORDER BY score DESC
--   LIMIT 5;
--
-- Trả top-5 ứng viên kèm score để người dùng xác nhận (lưu vào
-- ocr_jobs.extracted_data bên System DB). Ngưỡng gợi ý: score >= 0.35;
-- điều chỉnh bằng SET pg_trgm.similarity_threshold khi cần.
-- ============================================================================
