# THIẾT KẾ CƠ SỞ DỮ LIỆU & ĐỒNG BỘ (DATABASE DESIGN & SYNC - MEDITWIN)

> [!IMPORTANT]
> Tài liệu này đặc tả chi tiết kiến trúc phân tầng cơ sở dữ liệu (PostgreSQL System DB, PostgreSQL Drug DB và SQLite Local DB), cơ chế phân tách vật lý (Physical Decoupling), mẫu tổng hợp dữ liệu (Hydration Pattern) và cấu trúc bảng nhật ký đồng bộ ngoại tuyến của hệ sinh thái **MediTwin**.

---

## 1. Mô Hình Phân Tầng Cơ Sở Dữ Liệu (Three-Tier Database Architecture)

Hệ thống áp dụng mô hình kiến trúc CSDL 3 tầng nhằm tối ưu hóa hiệu năng tìm kiếm, bảo mật thông tin định danh y tế và đảm bảo khả năng hoạt động ngoại tuyến:

1. **CSDL Hệ thống Trung tâm (`system-db.sql` - PostgreSQL Máy chủ)**: Chứa 36 bảng lưu trữ toàn bộ dữ liệu tài khoản, phân quyền gia đình, đơn thuốc, lịch uống, nhật ký tuân thủ, phiên cấp quyền AI và tin nhắn tư vấn. Áp dụng mã hóa data-at-rest và kiểm soát truy cập đa tầng.
2. **CSDL Danh mục Dược tham chiếu (`drug-db.sql` - PostgreSQL Máy chủ)**: Chứa 7 bảng lưu trữ danh mục thuốc chuẩn hóa từ Cục Quản lý Dược - Bộ Y Tế và WHO ATC. Hoạt động độc lập, hỗ trợ tìm kiếm mờ Trigram (`pg_trgm`) và lưu vết phiên bản dược học SCD Type 2.
3. **CSDL Cục bộ Ngoại tuyến (`local-sqlite.sql` - SQLite Thiết bị Di động)**: Chứa 22 bảng lưu trữ trực tiếp trên thiết bị (được mã hóa SQLCipher AES-256), phục vụ hiển thị tủ thuốc, phát chuông báo thức đúng giờ và lưu vết các thao tác ngoại tuyến.

---

## 2. Nguyên Lý Kiến Trúc & Phân Tách CSDL

### 2.1. Phân tách CSDL Vật lý (Physical Database Decoupling)
Để bảo vệ an toàn dữ liệu cá nhân nhạy cảm (PII) và tối ưu hóa hiệu năng mở rộng, **CSDL Hệ thống** và **CSDL Dược** được tách biệt hoàn toàn về mặt vật lý:
* **Không Khóa Ngoại Cứng**: Giữa các bảng trong System DB và Drug DB tuyệt đối **không tạo khóa ngoại cứng (Foreign Key)** hay lệnh `JOIN` trực tiếp ở tầng CSDL.
* **Tham chiếu Logic**: Các bảng trong System DB (như `cabinet_items`, `prescription_items`) chỉ lưu trường `drug_id` (VARCHAR / UUID) như một con trỏ tham chiếu logic.

### 2.2. Mẫu Tổng Hợp Dữ Liệu Tầng API (Hydration Pattern)
Tầng Backend API (FastAPI) đóng vai trò trung gian thực hiện tổng hợp dữ liệu trước khi trả kết quả về cho Client:
1. API đọc danh sách bản ghi thuốc của người dùng từ System DB.
2. Tập hợp danh sách các mã `drug_id` cần tra cứu.
3. Truy vấn song song sang Drug DB để lấy tên chuẩn, hoạt chất, hàm lượng, dạng bào chế cho các `drug_id` này.
4. Tổng hợp (Hydrate) dữ liệu tĩnh của thuốc vào payload JSON hoàn chỉnh và trả về cho Client.

### 2.3. Quản lý Phiên bản Dược phẩm SCD Type 2 (Slowly Changing Dimensions)
Khi thông tin đăng ký thuốc hoặc thành phần dược học thay đổi theo các đợt cập nhật của cơ quan quản lý, Drug DB không bao giờ ghi đè lên dòng dữ liệu cũ mà áp dụng cơ chế **SCD Type 2**:
```sql
ALTER TABLE drugs ADD COLUMN valid_from TIMESTAMP NOT NULL;
ALTER TABLE drugs ADD COLUMN valid_to TIMESTAMP;
ALTER TABLE drugs ADD COLUMN is_current BOOLEAN DEFAULT TRUE;
```
Cơ chế này đảm bảo mọi đơn thuốc kê trong quá khứ khi truy xuất lại vẫn phản ánh chính xác thông tin dược phẩm tại đúng thời điểm kê đơn (tính toàn vẹn y khoa 100%).

---

## 3. Danh Mục Các Bảng Cốt Lõi Trong CSDL Hệ Thống (`system-db.sql`)

### 3.1. Phân hệ Tài khoản & Xác thực Bác sĩ
* **`users`**: Lưu tài khoản người dùng (`id`, `phone_number`, `email`, `hashed_password`, `full_name`, `role: patient|doctor|admin`, `status: active|disabled|pending_deletion`, `created_at`, `updated_at`).
* **`doctor_verifications`**: Lưu hồ sơ duyệt chứng chỉ hành nghề (`id`, `doctor_id`, `license_number`, `hospital_name`, `specialty`, `certificate_image_url`, `status: pending|verified|rejected|suspended`, `reject_reason`, `verified_at`).

### 3.2. Phân hệ Gia đình & Phân quyền Chia sẻ
* **`family_groups`**: Nhóm gia đình (`id`, `name`, `owner_id`, `created_at`).
* **`family_members`**: Thành viên nhóm (`id`, `family_id`, `user_id`, `role: manager|member`, `joined_at`).
* **`caregiver_links`**: Liên kết Người chăm sóc & Người phụ thuộc (`id`, `caregiver_user_id`, `target_user_id`, `status: pending|accepted|rejected|revoked`, `can_manage`, `notify_schedule_reminders: boolean`, `requested_at`, `responded_at`).
* **`profile_shares`**: Chính sách chia sẻ hồ sơ (`id`, `profile_id`, `grantee_user_id`, `view_prescriptions`, `view_schedules`, `view_health_background`, `granted_at`, `revoked_at`).

### 3.3. Phân hệ Tủ thuốc, Đơn thuốc & Tuân thủ
* **`medicine_cabinets`**: Tủ thuốc cá nhân / gia đình (`id`, `owner_type: user|family`, `owner_id`).
* **`cabinet_items`**: Thuốc trong tủ (`id`, `cabinet_id`, `drug_id`, `custom_drug_name`, `is_custom_drug`, `quantity`, `unit`, `expiry_date`, `low_stock_threshold`, `notes`).
* **`prescriptions` & `prescription_items`**: Đơn thuốc khám bệnh và chi tiết từng thuốc kê trong đơn.
* **`medication_schedules` & `schedule_times`**: Phác đồ uống thuốc, tần suất và danh sách các khung giờ uống trong ngày.
* **`intake_logs`**: Nhật ký uống thuốc (`id`, `schedule_id`, `user_id`, `scheduled_time`, `actual_time`, `status: scheduled|taken|missed`, `reminder_resend_count`).

### 3.4. Phân hệ Trợ lý AI, Chat Tư vấn & Diễn đàn
* **`ai_consents`**: Phiên cấp quyền AI 24h (`id`, `user_id`, `session_id`, `allow_cabinet`, `allow_prescriptions`, `granted_at`, `expires_at = granted_at + 24h`, `status`).
* **`consultation_conversations` & `consultation_messages`**: Phòng chat 1-1 giữa Bệnh nhân và Bác sĩ, lưu vết tin nhắn và đính kèm Thẻ Đơn thuốc.
* **`forum_topics`, `forum_posts`, `forum_comments`**: Diễn đàn hỏi đáp y tế cộng đồng kèm Huy hiệu Bác sĩ Chuyên môn.

---

## 4. Cấu Trúc Nhật Ký Đồng Bộ Ngoại Tuyến (`sync_change_log`)

Bảng ghi nhận mọi biến động dữ liệu cục bộ trên thiết bị di động khi ngoại tuyến:

| Trường dữ liệu | Kiểu dữ liệu | Ý nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| `id` | VARCHAR(36) | Khóa chính UUID của bản ghi thay đổi. |
| `table_name` | VARCHAR(64) | Tên bảng bị tác động (`cabinet_items`, `intake_logs`, `medication_schedules`). |
| `record_id` | VARCHAR(36) | UUID của thực thể bị thay đổi. |
| `action_type` | VARCHAR(16) | Hành động: `CREATE`, `UPDATE`, `DELETE`. |
| `payload_json` | TEXT | Dữ liệu chi tiết của bản ghi dưới dạng chuỗi JSON. |
| `created_at` | TIMESTAMP | Mốc thời gian thực hiện thao tác trên thiết bị (ISO 8601). |
| `is_synced` | BOOLEAN | Trạng thái đồng bộ (`FALSE`: Chờ đẩy; `TRUE`: Đã đồng bộ lên PostgreSQL). |
| `sync_retry_count` | INT | Số lần thử lại khi gặp lỗi mạng (mặc định 0). |
