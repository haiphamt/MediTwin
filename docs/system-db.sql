-- ============================================================================
-- MediTwin – SYSTEM DB (PostgreSQL 1) – "CSDL Động"
-- Chứa: tài khoản & phiên đăng nhập, hồ sơ sức khỏe (EMR), khám bệnh/tái khám,
--       đơn thuốc, lịch uống, lịch tiêm, xét nghiệm, chỉ số sức khỏe,
--       gia đình + chia sẻ hồ sơ + tủ thuốc, OCR job, hội thoại AI,
--       forum + chat realtime, xác minh bác sĩ, thông báo, đồng bộ offline.
--
-- KHÔNG chứa từ điển thuốc: từ điển nằm ở DRUG DB (PostgreSQL 2, file
-- drug-db.sql). Vì 2 database tách biệt nên các cột drug_id ở đây
-- là THAM CHIẾU LOGIC (không có FOREIGN KEY chéo DB) — backend chịu trách
-- nhiệm kiểm tra khi ghi.
--
-- Quy ước chung:
--   * PK uuid, client sinh được khi offline; server mặc định gen_random_uuid()
--     (PostgreSQL >= 13).
--   * timestamptz cho thời điểm; date cho ngày; time cho giờ trong ngày.
--   * Phân loại dùng CHECK (dễ mở rộng hơn ENUM).
--   * deleted_at = xóa mềm (tombstone) cho dữ liệu người dùng sửa được,
--     phục vụ đồng bộ thao tác xóa giữa các thiết bị.
-- ============================================================================

BEGIN;

-- ============================================================
-- 1. TÀI KHOẢN, THIẾT BỊ, PHIÊN ĐĂNG NHẬP, TỆP TẢI LÊN
-- ============================================================

CREATE TABLE users (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name      varchar(150) NOT NULL,
    email          varchar(255) NOT NULL UNIQUE,
    phone_number   varchar(20),
    password_hash  varchar(255) NOT NULL,
    avatar_url     text,
    role           varchar(10)  NOT NULL DEFAULT 'user'
                   CHECK (role IN ('user', 'doctor', 'admin')),
    status         varchar(10)  NOT NULL DEFAULT 'active'
                   CHECK (status IN ('active', 'locked')),
    created_at     timestamptz  NOT NULL DEFAULT now()
);

-- Thiết bị đăng nhập: giữ FCM token cho Firebase Push + mốc đồng bộ cuối.
CREATE TABLE devices (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    device_name   varchar(150),
    platform      varchar(10) CHECK (platform IN ('android', 'ios', 'web')),
    fcm_token     text,                                  -- Firebase push token
    last_sync_at  timestamptz,
    created_at    timestamptz NOT NULL DEFAULT now()
);

-- Refresh token cho JWT (access token ngắn hạn không lưu DB).
-- Lưu HASH của token, không lưu token gốc.
CREATE TABLE refresh_tokens (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    device_id   uuid REFERENCES devices(id) ON DELETE CASCADE,
    token_hash  varchar(255) NOT NULL UNIQUE,
    expires_at  timestamptz NOT NULL,
    revoked_at  timestamptz,                             -- NULL = còn hiệu lực
    created_at  timestamptz NOT NULL DEFAULT now()
);

-- Sổ đăng ký tệp trên server tĩnh (ảnh đơn thuốc, kết quả XN, ghi âm, đính kèm...).
CREATE TABLE uploaded_files (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_user_id  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    file_path      text NOT NULL,                        -- đường dẫn trên server tĩnh
    original_name  varchar(255),
    mime_type      varchar(100),
    size_bytes     bigint,
    purpose        varchar(20) NOT NULL CHECK (purpose IN
                   ('prescription', 'lab_result', 'drug_label', 'avatar',
                    'forum', 'chat', 'audio_query', 'audio_reply', 'other')),
    created_at     timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- 2. OCR JOB (bóc tách đơn thuốc / vỏ thuốc / kết quả xét nghiệm)
--    Đặt trước vì prescriptions/lab_results tham chiếu đến.
-- ============================================================

CREATE TABLE ocr_jobs (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    file_id         uuid NOT NULL REFERENCES uploaded_files(id),
    document_type   varchar(20) NOT NULL CHECK (document_type IN
                    ('prescription', 'lab_result', 'drug_label')),
    status          varchar(10) NOT NULL DEFAULT 'pending'
                    CHECK (status IN ('pending', 'processing', 'done', 'failed')),
    raw_text        text,                                -- text thô từ OpenCV/Tesseract
    extracted_data  jsonb,        -- kết quả bóc tách có cấu trúc (tên thuốc, liều...)
                                  -- kèm ứng viên khớp Drug DB để người dùng xác nhận
    error_message   text,
    created_at      timestamptz NOT NULL DEFAULT now(),
    completed_at    timestamptz
);

-- ============================================================
-- 3. HỒ SƠ SỨC KHỎE (tách Account/Profile — hỗ trợ người phụ thuộc)
-- ============================================================

-- linked_user_id NULL = người phụ thuộc chưa có tài khoản, do manager_user_id
-- (người thân) tạo & quản lý. Mọi dữ liệu y tế trỏ về hồ sơ, không trỏ về user.
CREATE TABLE health_profiles (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    manager_user_id  uuid NOT NULL REFERENCES users(id),
    linked_user_id   uuid UNIQUE REFERENCES users(id),
    full_name        varchar(150) NOT NULL,
    date_of_birth    date,
    gender           varchar(10),
    height_cm        numeric(5,1),
    weight_kg        numeric(5,1),
    blood_type       varchar(5),
    health_notes     text,
    created_at       timestamptz NOT NULL DEFAULT now(),
    updated_at       timestamptz NOT NULL DEFAULT now(),
    deleted_at       timestamptz
);

CREATE TABLE allergies (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id     uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    allergen_name  varchar(200) NOT NULL,
    severity       varchar(10) CHECK (severity IN ('mild', 'moderate', 'severe')),
    notes          text,
    deleted_at     timestamptz
);

CREATE TABLE chronic_conditions (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id      uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    condition_name  varchar(200) NOT NULL,
    diagnosed_date  date,
    notes           text,
    deleted_at      timestamptz
);

-- ============================================================
-- 4. KHÁM BỆNH & DỮ LIỆU Y TẾ
-- ============================================================

-- Lần khám bệnh; follow_up_date là căn cứ Celery Beat quét nhắc TÁI KHÁM.
CREATE TABLE medical_visits (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id      uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_date      date NOT NULL,
    facility_name   varchar(200),
    doctor_name     varchar(150),
    symptoms        text,
    diagnosis       text,
    follow_up_date  date,                                -- NULL = không hẹn tái khám
    notes           text,
    created_at      timestamptz NOT NULL DEFAULT now(),
    deleted_at      timestamptz
);

CREATE TABLE prescriptions (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id       uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_id         uuid REFERENCES medical_visits(id) ON DELETE SET NULL,
    prescribed_date  date,
    prescriber_name  varchar(150),
    facility_name    varchar(200),
    diagnosis        text,
    image_file_id    uuid REFERENCES uploaded_files(id), -- ảnh đơn gốc
    ocr_job_id       uuid REFERENCES ocr_jobs(id),       -- NULL = nhập tay
    source           varchar(10) NOT NULL DEFAULT 'manual'
                     CHECK (source IN ('ocr', 'manual')),
    notes            text,
    created_at       timestamptz NOT NULL DEFAULT now(),
    deleted_at       timestamptz
);

-- drug_id: THAM CHIẾU LOGIC sang Drug DB (drugs.id) — không FK chéo database.
CREATE TABLE prescription_items (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    prescription_id     uuid NOT NULL REFERENCES prescriptions(id) ON DELETE CASCADE,
    drug_id             uuid,                            -- -> Drug DB, NULL = chưa khớp
    drug_name_on_paper  varchar(200) NOT NULL,           -- nguyên văn trên đơn
    strength            varchar(50),
    quantity            integer,
    unit                varchar(50),
    times_per_day       integer,
    intake_timing       varchar(100),
    duration_days       integer,
    instructions        text,
    deleted_at          timestamptz
);

CREATE TABLE medication_schedules (
    id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id            uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    prescription_item_id  uuid REFERENCES prescription_items(id) ON DELETE SET NULL,
    drug_name             varchar(200) NOT NULL,
    start_date            date NOT NULL,
    end_date              date,
    status                varchar(10) NOT NULL DEFAULT 'active'
                          CHECK (status IN ('active', 'paused', 'finished')),
    created_by_user_id    uuid REFERENCES users(id) ON DELETE SET NULL,
    notes                 text,
    deleted_at            timestamptz
);

CREATE TABLE schedule_times (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    schedule_id  uuid NOT NULL REFERENCES medication_schedules(id) ON DELETE CASCADE,
    intake_time  time NOT NULL,
    dose_amount  varchar(50),
    notes        varchar(200),
    deleted_at   timestamptz
);

-- Mỗi lần nhắc uống một dòng — Celery Beat quét bảng này để bắn Push.
CREATE TABLE intake_logs (
    id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    schedule_time_id      uuid NOT NULL REFERENCES schedule_times(id) ON DELETE CASCADE,
    scheduled_at          timestamptz NOT NULL,
    status                varchar(10) NOT NULL DEFAULT 'pending'
                          CHECK (status IN ('pending', 'taken', 'missed', 'skipped')),
    confirmed_at          timestamptz,
    confirmed_by_user_id  uuid REFERENCES users(id) ON DELETE SET NULL,
    notes                 text,
    UNIQUE (schedule_time_id, scheduled_at)
);

CREATE TABLE vaccinations (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id      uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    vaccine_name    varchar(200) NOT NULL,
    dose_number     integer,
    scheduled_date  date,
    actual_date     date,
    facility_name   varchar(200),
    lot_number      varchar(50),
    status          varchar(10) NOT NULL DEFAULT 'upcoming'
                    CHECK (status IN ('upcoming', 'done', 'missed')),
    notes           text,
    deleted_at      timestamptz
);

CREATE TABLE lab_results (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id      uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    visit_id        uuid REFERENCES medical_visits(id) ON DELETE SET NULL,
    test_date       date,
    facility_name   varchar(200),
    test_type       varchar(200),
    result_file_id  uuid REFERENCES uploaded_files(id),
    ocr_job_id      uuid REFERENCES ocr_jobs(id),
    source          varchar(10) NOT NULL DEFAULT 'manual'
                    CHECK (source IN ('ocr', 'manual')),
    notes           text,
    created_at      timestamptz NOT NULL DEFAULT now(),
    deleted_at      timestamptz
);

CREATE TABLE lab_indicators (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    lab_result_id    uuid NOT NULL REFERENCES lab_results(id) ON DELETE CASCADE,
    indicator_name   varchar(200) NOT NULL,
    value            varchar(50),
    unit             varchar(50),
    reference_range  varchar(100),
    evaluation       varchar(10) CHECK (evaluation IN ('normal', 'high', 'low')),
    deleted_at       timestamptz
);

-- Chỉ số sức khỏe theo thời gian (huyết áp, đường huyết, cân nặng, SpO2...)
-- do người dùng tự đo/nhập — dữ liệu đầu vào cho Module dự báo (ML).
CREATE TABLE health_metrics (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id   uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    metric_type  varchar(30) NOT NULL,  -- vd: blood_glucose, bp_systolic, bp_diastolic,
                                        --     heart_rate, weight, spo2, temperature
    value        numeric(10,2) NOT NULL,
    unit         varchar(20),
    measured_at  timestamptz NOT NULL,
    source       varchar(10) NOT NULL DEFAULT 'manual'
                 CHECK (source IN ('manual', 'device', 'lab')),
    notes        text,
    deleted_at   timestamptz
);

-- ============================================================
-- 5. GIA ĐÌNH, CHIA SẺ HỒ SƠ, TỦ THUỐC
-- ============================================================

CREATE TABLE families (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    family_name         varchar(150) NOT NULL,
    created_by_user_id  uuid NOT NULL REFERENCES users(id),
    created_at          timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE family_members (
    family_id       uuid NOT NULL REFERENCES families(id) ON DELETE CASCADE,
    user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_in_family  varchar(10) NOT NULL DEFAULT 'member'
                    CHECK (role_in_family IN ('manager', 'member')),
    joined_at       timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (family_id, user_id)
);

CREATE TABLE family_invitations (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    family_id        uuid NOT NULL REFERENCES families(id) ON DELETE CASCADE,
    inviter_user_id  uuid NOT NULL REFERENCES users(id),
    invitee_user_id  uuid NOT NULL REFERENCES users(id),
    status           varchar(10) NOT NULL DEFAULT 'pending'
                     CHECK (status IN ('pending', 'accepted', 'declined', 'expired')),
    sent_at          timestamptz NOT NULL DEFAULT now(),
    responded_at     timestamptz
);

-- Chia sẻ hồ sơ cho 1 user (người thân/bác sĩ) HOẶC cho cả family.
-- Bác sĩ chỉ xem được bệnh án khi có dòng chia sẻ còn hiệu lực ở đây.
CREATE TABLE profile_shares (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id             uuid NOT NULL REFERENCES health_profiles(id) ON DELETE CASCADE,
    grantor_user_id        uuid NOT NULL REFERENCES users(id),
    grantee_user_id        uuid REFERENCES users(id) ON DELETE CASCADE,
    grantee_family_id      uuid REFERENCES families(id) ON DELETE CASCADE,
    view_prescriptions     boolean NOT NULL DEFAULT false,
    view_lab_results       boolean NOT NULL DEFAULT false,
    view_health_background boolean NOT NULL DEFAULT false,
    view_schedules         boolean NOT NULL DEFAULT false,
    can_manage             boolean NOT NULL DEFAULT false,
    granted_at             timestamptz NOT NULL DEFAULT now(),
    revoked_at             timestamptz,
    CHECK (num_nonnulls(grantee_user_id, grantee_family_id) = 1)
);

CREATE TABLE medicine_cabinets (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cabinet_type     varchar(10) NOT NULL CHECK (cabinet_type IN ('personal', 'family')),
    owner_user_id    uuid UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    owner_family_id  uuid UNIQUE REFERENCES families(id) ON DELETE CASCADE,
    cabinet_name     varchar(150),
    created_at       timestamptz NOT NULL DEFAULT now(),
    CHECK (
        (cabinet_type = 'personal' AND owner_user_id IS NOT NULL AND owner_family_id IS NULL)
        OR
        (cabinet_type = 'family' AND owner_family_id IS NOT NULL AND owner_user_id IS NULL)
    )
);

CREATE TABLE cabinet_items (
    id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cabinet_id        uuid NOT NULL REFERENCES medicine_cabinets(id) ON DELETE CASCADE,
    drug_id           uuid,                              -- -> Drug DB, tham chiếu logic
    drug_name         varchar(200) NOT NULL,
    quantity          integer,
    unit              varchar(50),
    expiry_date       date,
    added_by_user_id  uuid REFERENCES users(id) ON DELETE SET NULL,
    notes             text,
    updated_at        timestamptz NOT NULL DEFAULT now(),
    deleted_at        timestamptz
);

-- ============================================================
-- 6. ĐỒNG BỘ OFFLINE (Sync Engine)
-- ============================================================

-- Nhật ký thay đổi mức TỪNG TRƯỜNG — bảng "đối ứng" tồn tại trong SQLite.
-- Sync Engine (FastAPI) nhận lô change_log từ client, áp theo trường;
-- hai nguồn cùng sửa 1 trường của 1 bản ghi => 'conflict', app hỏi người dùng.
CREATE TABLE change_log (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id    uuid NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    user_id      uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    table_name   varchar(63) NOT NULL,
    record_id    uuid NOT NULL,
    op           varchar(10) NOT NULL DEFAULT 'update'
                 CHECK (op IN ('insert', 'update', 'delete')),
    field_name   varchar(63),                            -- NULL với op insert/delete
    old_value    text,
    new_value    text,
    changed_at   timestamptz NOT NULL,                   -- thời điểm sửa trên thiết bị
    received_at  timestamptz NOT NULL DEFAULT now(),     -- thời điểm server nhận
    sync_status  varchar(10) NOT NULL DEFAULT 'pending'
                 CHECK (sync_status IN ('pending', 'applied', 'conflict', 'rejected'))
);

-- ============================================================
-- 7. AI (trợ lý giọng nói / chat với Gemini)
-- ============================================================

-- allow_medical_context: người dùng đồng ý cho AI lấy bệnh án làm context (RAG).
CREATE TABLE ai_conversations (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    profile_id             uuid REFERENCES health_profiles(id) ON DELETE SET NULL,
    channel                varchar(10) NOT NULL DEFAULT 'text'
                           CHECK (channel IN ('text', 'voice')),
    allow_medical_context  boolean NOT NULL DEFAULT false,
    title                  varchar(200),
    created_at             timestamptz NOT NULL DEFAULT now()
);

-- Bảng quản lý cấp quyền dữ liệu tạm thời theo phiên 24h cho Trợ lý AI (BR-AI-001)
CREATE TABLE ai_consents (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_id             varchar(100) NOT NULL,
    scope_medicines        boolean NOT NULL DEFAULT false,
    scope_prescriptions    boolean NOT NULL DEFAULT false,
    scope_lab_results      boolean NOT NULL DEFAULT false,
    scope_conditions       boolean NOT NULL DEFAULT false,
    scope_allergies        boolean NOT NULL DEFAULT false,
    status                 varchar(10) NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active', 'revoked', 'expired')),
    granted_at             timestamptz NOT NULL DEFAULT now(),
    expires_at             timestamptz NOT NULL DEFAULT (now() + interval '24 hours')
);

CREATE INDEX idx_ai_consents_lookup ON ai_consents (user_id, session_id, status, expires_at);

CREATE TABLE ai_messages (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    conversation_id  uuid NOT NULL REFERENCES ai_conversations(id) ON DELETE CASCADE,
    sender           varchar(10) NOT NULL CHECK (sender IN ('user', 'assistant')),
    content_text     text,                               -- text sau STT / câu trả lời
    audio_file_id    uuid REFERENCES uploaded_files(id), -- file ghi âm hỏi / file TTS trả lời
    created_at       timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- 8. FORUM, CHAT REALTIME, XÁC MINH BÁC SĨ, BÁO CÁO VI PHẠM
-- ============================================================

CREATE TABLE doctor_verifications (
    id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id               uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    license_number        varchar(50) NOT NULL,
    specialty             varchar(150),
    workplace             varchar(200),
    evidence_file_id      uuid REFERENCES uploaded_files(id),
    status                varchar(10) NOT NULL DEFAULT 'pending'
                          CHECK (status IN ('pending', 'approved', 'rejected')),
    reject_reason         text,
    reviewed_by_admin_id  uuid REFERENCES users(id),
    submitted_at          timestamptz NOT NULL DEFAULT now(),
    reviewed_at           timestamptz
);

CREATE TABLE topics (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    topic_name   varchar(150) NOT NULL UNIQUE,
    description  text
);

CREATE TABLE posts (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    author_user_id  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    topic_id        uuid REFERENCES topics(id) ON DELETE SET NULL,
    post_type       varchar(10) NOT NULL DEFAULT 'sharing'
                    CHECK (post_type IN ('sharing', 'qa')),
    title           varchar(300) NOT NULL,
    content         text NOT NULL,
    status          varchar(15) NOT NULL DEFAULT 'visible'
                    CHECK (status IN ('visible', 'pending_review', 'hidden')),
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now()
);

-- is_doctor_verified: gắn "nhãn xanh" khi người viết có role doctor tại thời
-- điểm đăng (D3/D4 trong luồng RBAC) — lưu cứng để nhãn không đổi nếu role đổi.
CREATE TABLE comments (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id             uuid NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    author_user_id      uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parent_comment_id   uuid REFERENCES comments(id) ON DELETE CASCADE,
    content             text NOT NULL,
    is_doctor_verified  boolean NOT NULL DEFAULT false,
    is_accepted_answer  boolean NOT NULL DEFAULT false,
    status              varchar(10) NOT NULL DEFAULT 'visible'
                        CHECK (status IN ('visible', 'hidden')),
    created_at          timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE violation_reports (
    id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_id              uuid REFERENCES posts(id) ON DELETE CASCADE,
    comment_id           uuid REFERENCES comments(id) ON DELETE CASCADE,
    reason               varchar(200) NOT NULL,
    description          text,
    status               varchar(10) NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('pending', 'handled', 'dismissed')),
    handled_by_admin_id  uuid REFERENCES users(id),
    action_taken         varchar(200),
    reported_at          timestamptz NOT NULL DEFAULT now(),
    handled_at           timestamptz,
    CHECK (num_nonnulls(post_id, comment_id) = 1)
);

-- Phiên nhắn tin riêng bệnh nhân <-> bác sĩ (Socket.IO / FastAPI WebSockets).
CREATE TABLE chat_sessions (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_user_id  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    doctor_user_id   uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status           varchar(10) NOT NULL DEFAULT 'open'
                     CHECK (status IN ('open', 'closed')),
    created_at       timestamptz NOT NULL DEFAULT now(),
    closed_at        timestamptz,
    CHECK (patient_user_id <> doctor_user_id)
);

CREATE TABLE chat_messages (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id          uuid NOT NULL REFERENCES chat_sessions(id) ON DELETE CASCADE,
    sender_user_id      uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content             text,
    attachment_file_id  uuid REFERENCES uploaded_files(id),
    sent_at             timestamptz NOT NULL DEFAULT now(),
    read_at             timestamptz,                     -- NULL = chưa đọc
    CHECK (content IS NOT NULL OR attachment_file_id IS NOT NULL)
);

-- ============================================================
-- 9. THÔNG BÁO (Firebase Push + lịch sử hiển thị trong app)
-- ============================================================

CREATE TABLE notifications (
    id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_user_id  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    notification_type  varchar(30) NOT NULL CHECK (notification_type IN
                       ('medication_reminder', 'vaccination_reminder',
                        'follow_up_reminder', 'family', 'forum', 'chat', 'system')),
    title              varchar(200) NOT NULL,
    content            text,
    ref_table          varchar(63),
    ref_id             uuid,
    channel            varchar(10) NOT NULL DEFAULT 'push'
                       CHECK (channel IN ('local', 'push')),
    is_read            boolean NOT NULL DEFAULT false,
    sent_at            timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- 10. INDEX
-- ============================================================

CREATE INDEX idx_devices_user            ON devices (user_id);
CREATE INDEX idx_refresh_tokens_user     ON refresh_tokens (user_id) WHERE revoked_at IS NULL;
CREATE INDEX idx_files_owner             ON uploaded_files (owner_user_id);
CREATE INDEX idx_ocr_jobs_user           ON ocr_jobs (user_id, created_at DESC);

CREATE INDEX idx_profiles_manager        ON health_profiles (manager_user_id);
CREATE INDEX idx_allergies_profile       ON allergies (profile_id);
CREATE INDEX idx_conditions_profile      ON chronic_conditions (profile_id);
CREATE INDEX idx_visits_profile          ON medical_visits (profile_id, visit_date DESC);
CREATE INDEX idx_visits_follow_up        ON medical_visits (follow_up_date)
                                         WHERE follow_up_date IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX idx_prescriptions_profile   ON prescriptions (profile_id, prescribed_date DESC);
CREATE INDEX idx_presc_items_presc       ON prescription_items (prescription_id);
CREATE INDEX idx_schedules_profile       ON medication_schedules (profile_id) WHERE status = 'active';
CREATE INDEX idx_schedule_times_schedule ON schedule_times (schedule_id);
CREATE INDEX idx_intake_logs_pending     ON intake_logs (scheduled_at) WHERE status = 'pending';
CREATE INDEX idx_vaccinations_profile    ON vaccinations (profile_id, scheduled_date);
CREATE INDEX idx_lab_results_profile     ON lab_results (profile_id, test_date DESC);
CREATE INDEX idx_lab_indicators_result   ON lab_indicators (lab_result_id);
CREATE INDEX idx_metrics_profile_type    ON health_metrics (profile_id, metric_type, measured_at DESC);

CREATE INDEX idx_family_members_user     ON family_members (user_id);
CREATE INDEX idx_invitations_invitee     ON family_invitations (invitee_user_id) WHERE status = 'pending';
CREATE INDEX idx_shares_profile_active   ON profile_shares (profile_id) WHERE revoked_at IS NULL;
CREATE INDEX idx_shares_grantee_user     ON profile_shares (grantee_user_id);
CREATE INDEX idx_shares_grantee_family   ON profile_shares (grantee_family_id);
CREATE INDEX idx_cabinet_items_cabinet   ON cabinet_items (cabinet_id);
CREATE INDEX idx_cabinet_items_expiry    ON cabinet_items (expiry_date);

CREATE INDEX idx_change_log_pending      ON change_log (user_id, changed_at) WHERE sync_status = 'pending';
CREATE INDEX idx_change_log_record       ON change_log (table_name, record_id);

CREATE INDEX idx_ai_conversations_user   ON ai_conversations (user_id, created_at DESC);
CREATE INDEX idx_ai_messages_conv        ON ai_messages (conversation_id, created_at);

CREATE INDEX idx_posts_topic             ON posts (topic_id, created_at DESC);
CREATE INDEX idx_posts_author            ON posts (author_user_id);
CREATE INDEX idx_comments_post           ON comments (post_id, created_at);
CREATE INDEX idx_reports_pending         ON violation_reports (reported_at) WHERE status = 'pending';
CREATE INDEX idx_chat_sessions_patient   ON chat_sessions (patient_user_id);
CREATE INDEX idx_chat_sessions_doctor    ON chat_sessions (doctor_user_id);
CREATE INDEX idx_chat_messages_session   ON chat_messages (session_id, sent_at);
CREATE INDEX idx_chat_messages_unread    ON chat_messages (session_id) WHERE read_at IS NULL;

CREATE INDEX idx_notifications_recipient ON notifications (recipient_user_id, sent_at DESC);
CREATE INDEX idx_notifications_unread    ON notifications (recipient_user_id) WHERE is_read = false;

-- ============================================================
-- 11. TRIGGER updated_at
-- ============================================================

CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_profiles_updated_at
    BEFORE UPDATE ON health_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_cabinet_items_updated_at
    BEFORE UPDATE ON cabinet_items
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
