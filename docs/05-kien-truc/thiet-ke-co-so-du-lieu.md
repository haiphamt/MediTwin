# THIẾT KẾ CƠ SỞ DỮ LIỆU (DATABASE DESIGN - MEDITWIN)

Tài liệu này đặc tả chi tiết cấu trúc 3 cơ sở dữ liệu của hệ sinh thái **MediTwin**: Cơ sở dữ liệu Hệ thống trung tâm (PostgreSQL), Danh mục Dược tham chiếu (PostgreSQL) và Cơ sở dữ liệu Cục bộ trên thiết bị di động (SQLite).

---

## 1. Cơ Sở Dữ Liệu Hệ Thống Trung Tâm (`system-db.sql` - PostgreSQL)

CSDL trung tâm đóng vai trò lưu trữ toàn bộ dữ liệu tài khoản, phân quyền, nhóm gia đình, nhật ký tuân thủ điều trị và lịch sử tin nhắn tư vấn.

### 1.1. Bảng `users` (Tài khoản người dùng)
* `id` (UUID, Khóa chính): Định danh duy nhất của tài khoản.
* `phone_number` (VARCHAR): Số điện thoại đăng nhập.
* `email` (VARCHAR, Duy nhất): Địa chỉ email.
* `hashed_password` (VARCHAR): Chuỗi mật khẩu băm bảo mật bcrypt.
* `full_name` (VARCHAR): Họ và tên người dùng.
* `role` (VARCHAR): Vai trò toàn cục (`patient`, `doctor`, `admin`).
* `status` (VARCHAR): Trạng thái tài khoản (`active`, `disabled`, `pending_deletion`).
* `created_at`, `updated_at` (TIMESTAMP): Mốc thời gian tạo và cập nhật.

### 1.2. Bảng `doctor_verifications` (Hồ sơ xác thực bác sĩ)
* `id` (UUID, Khóa chính): Định danh hồ sơ.
* `doctor_id` (UUID, Khóa ngoại `users.id`): Tài khoản bác sĩ.
* `license_number` (VARCHAR): Số chứng chỉ hành nghề (CCHN).
* `hospital_name` (VARCHAR): Nơi công tác / Bệnh viện.
* `specialty` (VARCHAR): Chuyên khoa khám chữa bệnh.
* `certificate_image_url` (VARCHAR): Đường dẫn ảnh chụp chứng chỉ gốc.
* `status` (VARCHAR): Trạng thái duyệt (`pending`, `verified`, `rejected`, `suspended`).
* `reject_reason` (TEXT): Lý do từ chối bắt buộc khi admin từ chối hồ sơ.
* `verified_at` (TIMESTAMP): Thời điểm được phê duyệt.

### 1.3. Bảng `family_groups` & `family_members` (Nhóm gia đình & Thành viên)
* `family_groups`: `id` (UUID), `name` (Tên gia đình), `owner_id` (Quản lý gia đình).
* `family_members`: `id` (UUID), `family_id` (Khóa ngoại), `user_id` (Khóa ngoại), `role` (`manager`, `member`), `is_dependent` (Cờ người phụ thuộc), `caregiver_id` (Khóa ngoại chỉ định người chăm sóc), `can_manage` (Quyền quản lý hộ).

### 1.4. Bảng `medicine_cabinets` & `cabinet_items` (Tủ thuốc & Thuốc trong tủ)
* `medicine_cabinets`: `id` (UUID), `owner_type` (`user` hoặc `family`), `owner_id` (UUID).
* `cabinet_items`: `id` (UUID), `cabinet_id` (Khóa ngoại), `drug_id` (Khóa ngoại tham chiếu Drug DB, cho phép NULL), `custom_drug_name` (Tên thuốc tự nhập nếu không có trong danh mục), `is_custom_drug` (BOOLEAN), `quantity` (Số lượng tồn kho), `unit` (Đơn vị tính), `expiry_date` (Hạn sử dụng), `notes` (Ghi chú vị trí, hướng dẫn).

### 1.5. Bảng `medication_schedules` & `intake_logs` (Lịch trình & Nhật ký uống)
* `medication_schedules`: `id` (UUID), `user_id` (Khóa ngoại), `cabinet_item_id` (Khóa ngoại), `dosage` (Liều lượng mỗi lần), `frequency_type` (`daily`, `interval`, `weekdays`), `schedule_times` (Mảng giờ uống dạng JSON), `meal_relation` (`before_meal`, `after_meal`, `with_meal`, `independent`), `start_date`, `end_date`, `status` (`active`, `paused`, `completed`).
* `intake_logs`: `id` (UUID), `schedule_id` (Khóa ngoại), `user_id` (Khóa ngoại), `scheduled_time` (Thời gian hẹn), `actual_time` (Thời gian uống thực tế), `status` (`taken`, `taken_late`, `missed`, `skipped`), `skip_reason` (Lý do bỏ qua cữ), `is_compensated` (Cờ uống bù).

### 1.6. Bảng `ai_consents` (Phiên cấp quyền Trợ lý AI)
* `id` (UUID, Khóa chính).
* `user_id` (UUID, Khóa ngoại).
* `allow_cabinet` (BOOLEAN): Cho phép AI đọc Tủ thuốc cá nhân.
* `allow_prescriptions` (BOOLEAN): Cho phép AI đọc Đơn thuốc.
* `created_at` (TIMESTAMP): Thời điểm cấp quyền.
* `expires_at` (TIMESTAMP): Thời điểm hết hạn (Chính xác `created_at + 24 hours`).

---

## 2. Cơ Sở Dữ Liệu Danh Mục Thuốc Tham Chiếu (`drug-db.sql` - PostgreSQL)

Dùng để phục vụ tra cứu thông tin Dược chính thống và hỗ trợ bóc tách OCR:
* `id` (INT / UUID, Khóa chính): Mã định danh thuốc chuẩn.
* `registration_number` (VARCHAR): Số đăng ký lưu hành của Cục Quản lý Dược.
* `brand_name` (VARCHAR): Tên thương mại (biệt dược).
* `active_ingredient` (TEXT): Hoạt chất chính và hàm lượng.
* `dosage_form` (VARCHAR): Dạng bào chế (viên nén, viên nang, siro, hỗn dịch).
* `manufacturer` (VARCHAR): Nhà sản xuất và quốc gia.
* `packaging` (VARCHAR): Quy cách đóng gói.
* `usage_instructions` (TEXT): Hướng dẫn sử dụng tham khảo.

*Chỉ mục tìm kiếm*: Tạo chỉ mục GIN trên `brand_name` và `active_ingredient` sử dụng tiện ích mở rộng `pg_trgm` để tìm kiếm mờ nhanh chóng dưới 150ms.

---

## 3. Cơ Sở Dữ Liệu Cục Bộ Thiết Bị Di Động (`local-sqlite.sql` - SQLite)

Bản sao thu gọn trên điện thoại phục vụ hoạt động Offline-First:
* `local_cabinet_items`: Bản sao tủ thuốc cục bộ kèm trường `is_dirty` đánh dấu bản ghi đã bị thay đổi khi offline.
* `local_schedules`: Bản sao lịch trình uống thuốc phục vụ đăng ký báo thức trên máy.
* `local_intake_logs`: Ghi nhận tức thì khi người dùng bấm "Đã uống" / "Bỏ qua".
* `sync_change_log`:
  * `log_id` (INTEGER PRIMARY KEY AUTOINCREMENT).
  * `table_name` (TEXT): Tên bảng bị thay đổi (`cabinet_items`, `intake_logs`...).
  * `record_id` (TEXT): Khóa chính bản ghi.
  * `operation` (TEXT): Hành động thực hiện (`INSERT`, `UPDATE`, `DELETE`).
  * `payload_json` (TEXT): Dữ liệu thay đổi dạng JSON.
  * `created_at` (TEXT): Mốc thời gian thiết bị tạo bản ghi.
  * `is_synced` (INTEGER): `0` = Chưa đẩy lên server, `1` = Đã đồng bộ thành công.
