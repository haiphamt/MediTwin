-- ============================================================================
-- MediTwin – LOCAL DB (SQLite trên thiết bị Flutter, dùng qua drift/sqflite)
--
-- Vai trò: bản sao OFFLINE của dữ liệu y tế thuộc các hồ sơ mà người dùng
-- đang đăng nhập quản lý / được chia sẻ, + hàng đợi thay đổi (change_log)
-- + cache từ điển thuốc để tra cứu không mạng.
--
-- Quy ước ánh xạ kiểu so với PostgreSQL (System DB):
--   uuid        -> TEXT (chuỗi uuid, client tự sinh khi offline)
--   timestamptz -> TEXT ISO-8601 UTC, vd '2026-07-16T08:30:00Z'
--   date        -> TEXT 'YYYY-MM-DD'
--   time        -> TEXT 'HH:MM'
--   boolean     -> INTEGER 0/1
--   numeric     -> REAL
--
-- Các cột *_user_id giữ nguyên giá trị uuid từ server nhưng KHÔNG có FK
-- (SQLite cục bộ không mirror bảng users). PRAGMA foreign_keys = ON
-- phải được bật cho mỗi connection.
--
-- Nguyên tắc đồng bộ (Sync Engine):
--   1) Tầng data của app (drift) ghi mọi INSERT/UPDATE/DELETE của người dùng
--      vào change_log TRONG CÙNG transaction với thao tác chính.
--   2) DELETE của người dùng = xóa mềm (set deleted_at) + 1 dòng change_log
--      op='delete'; bản ghi chỉ bị xóa vật lý sau khi sync thành công.
--   3) Có mạng: đẩy change_log sync_status='pending' lên /sync (theo lô),
--      server áp theo trường; trùng trường -> server trả 'conflict' kèm giá
--      trị phía server -> app lưu vào conflict_server_value và hỏi người dùng.
--   4) Kéo thay đổi mới từ server theo con trỏ sync_meta.last_pulled_at
--      của từng bảng, áp vào các bảng dữ liệu (không ghi change_log cho
--      thay đổi đến từ server).
-- ============================================================================

PRAGMA foreign_keys = ON;

-- ============================================================
-- 1. PHIÊN ĐĂNG NHẬP & TRẠNG THÁI ĐỒNG BỘ (chỉ có ở local)
-- ============================================================

-- 1 dòng duy nhất: người dùng hiện tại + token.
CREATE TABLE app_session (
    id             INTEGER PRIMARY KEY CHECK (id = 1),
    user_id        TEXT NOT NULL,
    full_name      TEXT,
    email          TEXT,
    role           TEXT,
    access_token   TEXT,
    refresh_token  TEXT,
    device_id      TEXT,                -- uuid thiết bị đã đăng ký với server
    logged_in_at   TEXT
);

-- Con trỏ kéo dữ liệu theo từng bảng.
CREATE TABLE sync_meta (
    table_name      TEXT PRIMARY KEY,
    last_pulled_at  TEXT                 -- ISO-8601; NULL = chưa kéo lần nào
);

-- Hàng đợi thay đổi phát sinh offline (đối ứng change_log trên System DB).
CREATE TABLE change_log (
    id                     TEXT PRIMARY KEY,
    table_name             TEXT NOT NULL,
    record_id              TEXT NOT NULL,
    op                     TEXT NOT NULL DEFAULT 'update'
                           CHECK (op IN ('insert', 'update', 'delete')),
    field_name             TEXT,        -- NULL với op insert/delete
    old_value              TEXT,
    new_value              TEXT,
    changed_at             TEXT NOT NULL,
    sync_status            TEXT NOT NULL DEFAULT 'pending'
                           CHECK (sync_status IN ('pending', 'synced', 'conflict')),
    conflict_server_value  TEXT         -- giá trị phía server khi xung đột, chờ người dùng chọn
);
CREATE INDEX idx_change_log_pending ON change_log (changed_at) WHERE sync_status = 'pending';
CREATE INDEX idx_change_log_record  ON change_log (table_name, record_id);

-- Ánh xạ tệp server <-> tệp cục bộ (ảnh đơn thuốc chụp offline chờ upload...).
CREATE TABLE file_map (
    id           TEXT PRIMARY KEY,      -- uuid; trùng uploaded_files.id sau khi upload
    local_path   TEXT NOT NULL,
    purpose      TEXT,
    uploaded     INTEGER NOT NULL DEFAULT 0,   -- 0 = chờ upload khi có mạng
    created_at   TEXT NOT NULL
);

-- ============================================================
-- 2. HỒ SƠ SỨC KHỎE (mirror System DB)
-- ============================================================

CREATE TABLE health_profiles (
    id               TEXT PRIMARY KEY,
    manager_user_id  TEXT NOT NULL,
    linked_user_id   TEXT,
    full_name        TEXT NOT NULL,
    date_of_birth    TEXT,
    gender           TEXT,
    height_cm        REAL,
    weight_kg        REAL,
    blood_type       TEXT,
    health_notes     TEXT,
    created_at       TEXT NOT NULL,
    updated_at       TEXT NOT NULL,
    deleted_at       TEXT
);

CREATE TABLE allergies (
    id             TEXT PRIMARY KEY,
    profile_id     TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    allergen_name  TEXT NOT NULL,
    severity       TEXT CHECK (severity IN ('mild', 'moderate', 'severe')),
    notes          TEXT,
    deleted_at     TEXT
);
CREATE INDEX idx_allergies_profile ON allergies (profile_id);

CREATE TABLE chronic_conditions (
    id              TEXT PRIMARY KEY,
    profile_id      TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    condition_name  TEXT NOT NULL,
    diagnosed_date  TEXT,
    notes           TEXT,
    deleted_at      TEXT
);
CREATE INDEX idx_conditions_profile ON chronic_conditions (profile_id);

-- ============================================================
-- 3. KHÁM BỆNH & DỮ LIỆU Y TẾ (mirror System DB)
-- ============================================================

CREATE TABLE medical_visits (
    id              TEXT PRIMARY KEY,
    profile_id      TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_date      TEXT NOT NULL,
    facility_name   TEXT,
    doctor_name     TEXT,
    symptoms        TEXT,
    diagnosis       TEXT,
    follow_up_date  TEXT,
    notes           TEXT,
    created_at      TEXT NOT NULL,
    deleted_at      TEXT
);
CREATE INDEX idx_visits_profile ON medical_visits (profile_id, visit_date DESC);

CREATE TABLE prescriptions (
    id               TEXT PRIMARY KEY,
    profile_id       TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_id         TEXT REFERENCES medical_visits(id) ON DELETE SET NULL,
    prescribed_date  TEXT,
    prescriber_name  TEXT,
    facility_name    TEXT,
    diagnosis        TEXT,
    image_file_id    TEXT,               -- -> file_map.id (ảnh cục bộ/đã upload)
    ocr_job_id       TEXT,               -- uuid job trên server (nếu có)
    source           TEXT NOT NULL DEFAULT 'manual' CHECK (source IN ('ocr', 'manual')),
    notes            TEXT,
    created_at       TEXT NOT NULL,
    deleted_at       TEXT
);
CREATE INDEX idx_prescriptions_profile ON prescriptions (profile_id, prescribed_date DESC);

CREATE TABLE prescription_items (
    id                  TEXT PRIMARY KEY,
    prescription_id     TEXT NOT NULL REFERENCES prescriptions(id) ON DELETE CASCADE,
    drug_id             TEXT,            -- uuid bên Drug DB (tham chiếu logic)
    drug_name_on_paper  TEXT NOT NULL,
    strength            TEXT,
    quantity            INTEGER,
    unit                TEXT,
    times_per_day       INTEGER,
    intake_timing       TEXT,
    duration_days       INTEGER,
    instructions        TEXT,
    deleted_at          TEXT
);
CREATE INDEX idx_presc_items_presc ON prescription_items (prescription_id);

CREATE TABLE medication_schedules (
    id                    TEXT PRIMARY KEY,
    profile_id            TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    prescription_item_id  TEXT REFERENCES prescription_items(id) ON DELETE SET NULL,
    drug_name             TEXT NOT NULL,
    start_date            TEXT NOT NULL,
    end_date              TEXT,
    status                TEXT NOT NULL DEFAULT 'active'
                          CHECK (status IN ('active', 'paused', 'finished')),
    created_by_user_id    TEXT,
    notes                 TEXT,
    deleted_at            TEXT
);
CREATE INDEX idx_schedules_profile ON medication_schedules (profile_id, status);

CREATE TABLE schedule_times (
    id           TEXT PRIMARY KEY,
    schedule_id  TEXT NOT NULL REFERENCES medication_schedules(id) ON DELETE CASCADE,
    intake_time  TEXT NOT NULL,          -- 'HH:MM' — nguồn đặt local notification
    dose_amount  TEXT,
    notes        TEXT,
    deleted_at   TEXT
);
CREATE INDEX idx_schedule_times_schedule ON schedule_times (schedule_id);

-- Sinh cục bộ khi đến giờ nhắc (kể cả offline), sync 2 chiều với server.
CREATE TABLE intake_logs (
    id                    TEXT PRIMARY KEY,
    schedule_time_id      TEXT NOT NULL REFERENCES schedule_times(id) ON DELETE CASCADE,
    scheduled_at          TEXT NOT NULL,
    status                TEXT NOT NULL DEFAULT 'pending'
                          CHECK (status IN ('pending', 'taken', 'missed', 'skipped')),
    confirmed_at          TEXT,
    confirmed_by_user_id  TEXT,
    notes                 TEXT,
    UNIQUE (schedule_time_id, scheduled_at)
);
CREATE INDEX idx_intake_logs_pending ON intake_logs (scheduled_at) WHERE status = 'pending';

CREATE TABLE vaccinations (
    id              TEXT PRIMARY KEY,
    profile_id      TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    vaccine_name    TEXT NOT NULL,
    dose_number     INTEGER,
    scheduled_date  TEXT,
    actual_date     TEXT,
    facility_name   TEXT,
    lot_number      TEXT,
    status          TEXT NOT NULL DEFAULT 'upcoming'
                    CHECK (status IN ('upcoming', 'done', 'missed')),
    notes           TEXT,
    deleted_at      TEXT
);
CREATE INDEX idx_vaccinations_profile ON vaccinations (profile_id, scheduled_date);

CREATE TABLE lab_results (
    id              TEXT PRIMARY KEY,
    profile_id      TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_id        TEXT REFERENCES medical_visits(id) ON DELETE SET NULL,
    test_date       TEXT,
    facility_name   TEXT,
    test_type       TEXT,
    result_file_id  TEXT,                -- -> file_map.id
    ocr_job_id      TEXT,
    source          TEXT NOT NULL DEFAULT 'manual' CHECK (source IN ('ocr', 'manual')),
    notes           TEXT,
    created_at      TEXT NOT NULL,
    deleted_at      TEXT
);
CREATE INDEX idx_lab_results_profile ON lab_results (profile_id, test_date DESC);

CREATE TABLE lab_indicators (
    id               TEXT PRIMARY KEY,
    lab_result_id    TEXT NOT NULL REFERENCES lab_results(id) ON DELETE CASCADE,
    indicator_name   TEXT NOT NULL,
    value            TEXT,
    unit             TEXT,
    reference_range  TEXT,
    evaluation       TEXT CHECK (evaluation IN ('normal', 'high', 'low')),
    deleted_at       TEXT
);
CREATE INDEX idx_lab_indicators_result ON lab_indicators (lab_result_id);

CREATE TABLE health_metrics (
    id           TEXT PRIMARY KEY,
    profile_id   TEXT NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    metric_type  TEXT NOT NULL,
    value        REAL NOT NULL,
    unit         TEXT,
    measured_at  TEXT NOT NULL,
    source       TEXT NOT NULL DEFAULT 'manual' CHECK (source IN ('manual', 'device', 'lab')),
    notes        TEXT,
    deleted_at   TEXT
);
CREATE INDEX idx_metrics_profile_type ON health_metrics (profile_id, metric_type, measured_at DESC);

-- ============================================================
-- 4. TỦ THUỐC (mirror System DB — tủ cá nhân + các tủ gia đình đã tham gia)
-- ============================================================

CREATE TABLE medicine_cabinets (
    id               TEXT PRIMARY KEY,
    cabinet_type     TEXT NOT NULL CHECK (cabinet_type IN ('personal', 'family')),
    owner_user_id    TEXT,
    owner_family_id  TEXT,
    cabinet_name     TEXT,
    created_at       TEXT NOT NULL
);

CREATE TABLE cabinet_items (
    id                TEXT PRIMARY KEY,
    cabinet_id        TEXT NOT NULL REFERENCES medicine_cabinets(id) ON DELETE CASCADE,
    drug_id           TEXT,              -- uuid bên Drug DB (tham chiếu logic)
    drug_name         TEXT NOT NULL,
    quantity          INTEGER,
    unit              TEXT,
    expiry_date       TEXT,              -- app quét cảnh báo sắp hết hạn (offline được)
    added_by_user_id  TEXT,
    notes             TEXT,
    updated_at        TEXT NOT NULL,
    deleted_at        TEXT
);
CREATE INDEX idx_cabinet_items_cabinet ON cabinet_items (cabinet_id);
CREATE INDEX idx_cabinet_items_expiry  ON cabinet_items (expiry_date);

-- ============================================================
-- 5. CACHE TỪ ĐIỂN THUỐC (bản rút gọn của Drug DB, chỉ đọc)
--    Nạp/làm mới khi có mạng; phục vụ tra cứu thuốc offline.
-- ============================================================

CREATE TABLE drug_cache (
    id                     TEXT PRIMARY KEY,   -- = drugs.id bên Drug DB
    brand_name             TEXT NOT NULL,
    brand_name_norm        TEXT NOT NULL,      -- thường + bỏ dấu, để tìm offline
    ingredients_text       TEXT,               -- vd 'paracetamol 500mg; caffeine 65mg'
    dosage_form            TEXT,
    usage_route            TEXT,
    dosage_guide           TEXT,
    indications_text       TEXT,               -- công dụng (gộp)
    contraindications_text TEXT,
    side_effects_text      TEXT,
    image_url              TEXT,
    cached_at              TEXT NOT NULL
);
CREATE INDEX idx_drug_cache_name ON drug_cache (brand_name_norm);

-- ============================================================
-- 6. THÔNG BÁO ĐÃ NHẬN (lịch sử hiển thị trong app, kể cả local notification)
-- ============================================================

CREATE TABLE notifications (
    id                 TEXT PRIMARY KEY,
    notification_type  TEXT NOT NULL,
    title              TEXT NOT NULL,
    content            TEXT,
    ref_table          TEXT,
    ref_id             TEXT,
    channel            TEXT NOT NULL DEFAULT 'local' CHECK (channel IN ('local', 'push')),
    is_read            INTEGER NOT NULL DEFAULT 0,
    sent_at            TEXT NOT NULL
);
CREATE INDEX idx_notifications_unread ON notifications (is_read, sent_at DESC);

-- ============================================================
-- 7. QUYỀN TRUY CẬP AI THEO PHIÊN 24H (Cache cục bộ)
-- ============================================================

CREATE TABLE ai_consents (
    id                     TEXT PRIMARY KEY,
    user_id                TEXT NOT NULL,
    session_id             TEXT NOT NULL,
    scope_medicines        INTEGER NOT NULL DEFAULT 0,
    scope_prescriptions    INTEGER NOT NULL DEFAULT 0,
    scope_lab_results      INTEGER NOT NULL DEFAULT 0,
    scope_conditions       INTEGER NOT NULL DEFAULT 0,
    scope_allergies        INTEGER NOT NULL DEFAULT 0,
    status                 TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'revoked', 'expired')),
    granted_at             TEXT NOT NULL,
    expires_at             TEXT NOT NULL
);
CREATE INDEX idx_local_ai_consents ON ai_consents (user_id, session_id, status);

