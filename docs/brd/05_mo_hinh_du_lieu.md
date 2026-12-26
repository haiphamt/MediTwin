# 5. Mô hình dữ liệu

[← Mục lục](README.md)

## 5.1. Tổng quan lưu trữ

| Kho | Công nghệ | Vai trò |
|---|---|---|
| CSDL trên thiết bị | SQLite (`database/sqlite/migrations`, bản sao trong assets của app) | Nguồn dữ liệu chính của app bệnh nhân trên điện thoại; trigger ghi thay đổi vào hàng đợi đồng bộ |
| CSDL hệ thống | PostgreSQL, có Row Level Security, quản lý bằng Alembic (`database/`); môi trường dev dùng được SQLite | Tài khoản, hồ sơ, thuốc, lịch, gia đình, đồng bộ, thông báo, cộng đồng |
| CSDL thuốc (Drug DB) | PostgreSQL riêng, backend chỉ đọc | Tra cứu thuốc và nguồn cho trợ lý AI |
| Tệp | Thư mục lưu trữ của máy chủ | Ảnh minh chứng bác sĩ (tối đa 5 MB). Ảnh đơn thuốc gửi OCR không được lưu |

PostgreSQL chia schema: `identity`, `health`, `inventory`, `medication`, `sharing`, `sync`, `notification`, `community`, `audit`, `maintenance`. Các bảng `health.medical_documents`, `ocr_jobs`, `ocr_candidates`, `ai_consents` và `audit.events` có trong migration nhưng chưa có ORM model sử dụng.

Từ điển dữ liệu dưới đây lấy từ các file `backend/app/modules/*/models.py`.

## 5.2. Tài khoản và hồ sơ sức khỏe


### identity.users: Tài khoản

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| email | varchar | Có |  | Email đăng nhập (đã chuẩn hóa) |
| display_name | varchar | Có |  | Tên hiển thị |
| role | varchar | Có |  | Vai trò: patient, doctor, admin |
| status | varchar | Có |  | Trạng thái |
| timezone | varchar | Có |  | Múi giờ |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### identity.devices: Thiết bị đăng nhập và nhận đẩy

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| user_id | uuid | Có | FK → identity.users | Người dùng |
| platform | varchar | Có |  | Nền tảng thiết bị |
| device_name | varchar |  |  | Tên thiết bị |
| push_token_hash | text |  |  | Token đẩy đã mã hóa |
| last_seen_at | timestamp |  |  | Lần hoạt động cuối |
| revoked_at | timestamp |  |  | Thời điểm thu hồi |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### identity.refresh_tokens: Phiên đăng nhập dài hạn

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| user_id | uuid | Có | FK → identity.users | Người dùng |
| device_id | uuid | Có | FK → identity.devices | Thiết bị |
| token_hash | varchar | Có |  | Băm của refresh token |
| expires_at | timestamp | Có |  | Hạn hiệu lực |
| created_at | timestamp |  |  | Thời điểm tạo |
| revoked_at | timestamp |  |  | Thời điểm thu hồi |

### health.profiles: Hồ sơ sức khỏe

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| owner_user_id | uuid |  |  | Chủ hồ sơ |
| family_id | uuid |  |  | Gia đình |
| profile_type | varchar | Có |  | Loại hồ sơ (self, phụ thuộc) |
| display_name | varchar | Có |  | Tên hiển thị |
| date_of_birth | date |  |  | Ngày sinh |
| sex_at_birth | varchar |  |  | Giới tính khi sinh |
| blood_type | varchar |  |  | Nhóm máu |
| height_cm | numeric |  |  | Chiều cao (cm) |
| weight_kg | numeric |  |  | Cân nặng (kg) |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### health.allergies: Dị ứng

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có | FK → health.profiles | Hồ sơ sức khỏe sở hữu dữ liệu |
| substance | varchar | Có |  | Chất gây dị ứng |
| reaction | text |  |  | Phản ứng |
| severity | varchar |  |  | Mức độ |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### health.chronic_conditions: Bệnh nền

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có | FK → health.profiles | Hồ sơ sức khỏe sở hữu dữ liệu |
| condition_name | varchar | Có |  | Tên bệnh nền |
| diagnosed_on | date |  |  | Ngày chẩn đoán |
| notes | text |  |  | Ghi chú |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### health.vaccinations: Tiêm chủng

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có | FK → health.profiles | Hồ sơ sức khỏe sở hữu dữ liệu |
| name | varchar | Có |  | Tên |
| vaccination_date | date | Có |  | Ngày tiêm |
| dose | varchar | Có |  | Mũi tiêm |
| location | varchar |  |  | Nơi tiêm |
| batch | varchar |  |  | Số lô vắc xin |
| doctor | varchar |  |  | Bác sĩ tiêm |
| reactions | text |  |  | Phản ứng sau tiêm |
| is_scheduled | boolean | Có |  | Lịch tiêm chưa thực hiện |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |

### health.lab_results: Kết quả xét nghiệm

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có | FK → health.profiles | Hồ sơ sức khỏe sở hữu dữ liệu |
| title | varchar | Có |  | Tiêu đề |
| test_date | date | Có |  | Ngày xét nghiệm |
| summary | text | Có |  | Tóm tắt kết quả |
| status | varchar | Có |  | Trạng thái |
| doctor_name | varchar |  |  | Bác sĩ |
| lab_center | varchar |  |  | Cơ sở xét nghiệm |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |

## 5.3. Thuốc, lịch uống và tủ thuốc


### medication.prescriptions: Đơn thuốc

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| source_document_id | uuid |  |  | Tài liệu nguồn |
| ocr_job_id | uuid |  |  | Lượt OCR |
| prescriber_name | varchar |  |  | Bác sĩ kê đơn |
| diagnosis | text |  |  | Chẩn đoán |
| prescribed_on | date |  |  | Ngày kê |
| status | varchar | Có |  | Trạng thái |
| verified_by_user_id | uuid |  |  | Người xác nhận |
| verified_at | timestamp |  |  | Thời điểm xác nhận / duyệt |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### medication.prescription_items: Dòng thuốc của đơn

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| prescription_id | uuid | Có | FK → medication.prescriptions | Đơn thuốc |
| drug_id | uuid |  |  | Thuốc trong Drug DB |
| drug_release_id | uuid |  |  | Bản phát hành Drug DB |
| is_custom_drug | boolean | Có |  | Thuốc tự nhập |
| drug_name_snapshot | varchar | Có |  | Tên thuốc chụp lại tại thời điểm lưu |
| strength_snapshot | varchar |  |  | Hàm lượng |
| dosage_form_snapshot | varchar |  |  | Dạng bào chế |
| dose_amount | numeric | Có |  | Liều mỗi lần |
| dose_unit | varchar | Có |  | Đơn vị liều |
| instructions | text |  |  | Hướng dẫn dùng |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### medication.schedule_rules: Quy tắc lịch uống

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| prescription_item_id | uuid |  |  | Dòng thuốc trong đơn |
| drug_id | uuid |  |  | Thuốc trong Drug DB |
| drug_release_id | uuid |  |  | Bản phát hành Drug DB |
| drug_name_snapshot | varchar | Có |  | Tên thuốc chụp lại tại thời điểm lưu |
| dose_amount | numeric | Có |  | Liều mỗi lần |
| dose_unit | varchar | Có |  | Đơn vị liều |
| recurrence_type | varchar | Có |  | daily, interval_days hoặc weekdays |
| interval_days | bigint |  |  | Cách mấy ngày |
| weekdays | varchar |  |  | Các thứ trong tuần |
| meal_relation | varchar | Có |  | before, after, during, independent |
| start_date | date | Có |  | Ngày bắt đầu |
| end_date | date |  |  | Ngày kết thúc |
| timezone | varchar | Có |  | Múi giờ |
| status | varchar | Có |  | Trạng thái |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### medication.schedule_times: Giờ uống trong ngày

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| schedule_id | uuid | Có | FK → medication.schedule_rules | Lịch uống |
| local_time | time | Có |  | Giờ uống theo giờ địa phương |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### medication.dose_occurrences: Từng cữ uống cụ thể

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| schedule_id | uuid | Có | FK → medication.schedule_rules | Lịch uống |
| scheduled_for | timestamp | Có |  | Thời điểm hẹn uống |
| status | varchar | Có |  | Trạng thái |
| snooze_count | smallint | Có |  | Số lần hoãn |
| last_snoozed_at | timestamp |  |  | Lần hoãn cuối |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### medication.intake_events: Sự kiện xác nhận uống

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| occurrence_id | uuid | Có | FK → medication.dose_occurrences | Cữ uống |
| event_type | varchar | Có |  | taken, taken_late, skipped, missed... |
| actual_at | timestamp |  |  | Thời điểm uống thực tế |
| reason | text |  |  | Lý do |
| recorded_by_user_id | uuid | Có |  | Người ghi |
| device_id | uuid |  |  | Thiết bị |
| mutation_id | uuid | Có |  | Mã thay đổi phía thiết bị, chống ghi trùng |
| supersedes_event_id | uuid |  |  | Sự kiện bị thay thế |
| created_at | timestamp |  |  | Thời điểm tạo |

### inventory.cabinets: Tủ thuốc

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| family_id | uuid |  |  | Gia đình |
| name | varchar | Có |  | Tên |
| cabinet_type | varchar | Có |  | Loại tủ (cá nhân, chung) |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### inventory.stock_lots: Lô thuốc trong tủ

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| cabinet_id | uuid | Có | FK → inventory.cabinets | Tủ thuốc |
| prescription_item_id | uuid |  |  | Dòng thuốc trong đơn |
| drug_id | uuid |  |  | Thuốc trong Drug DB |
| drug_release_id | uuid |  |  | Bản phát hành Drug DB |
| is_custom_drug | boolean | Có |  | Thuốc tự nhập |
| drug_name_snapshot | varchar | Có |  | Tên thuốc chụp lại tại thời điểm lưu |
| strength_snapshot | varchar |  |  | Hàm lượng |
| unit | varchar | Có |  | Đơn vị tồn |
| lot_number | varchar |  |  | Số lô |
| expires_on | date |  |  | Hạn dùng |
| tracking_enabled | boolean | Có |  | Có theo dõi tồn |
| low_stock_threshold | numeric | Có |  | Ngưỡng sắp hết |
| source_type | varchar | Có |  | Nguồn tạo |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### inventory.stock_movements: Sổ biến động tồn kho (chỉ ghi thêm)

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| stock_lot_id | uuid | Có | FK → inventory.stock_lots | Lô thuốc |
| movement_type | varchar | Có |  | Loại biến động (nhập, uống, điều chỉnh...) |
| quantity_delta | numeric | Có |  | Lượng thay đổi (âm là trừ) |
| intake_event_id | uuid |  |  | Sự kiện uống gây ra biến động |
| recorded_by_user_id | uuid |  |  | Người ghi |
| device_id | uuid |  |  | Thiết bị |
| mutation_id | uuid |  |  | Mã thay đổi phía thiết bị, chống ghi trùng |
| reason | text |  |  | Lý do |
| created_at | timestamp |  |  | Thời điểm tạo |

### inventory.current_stock: Khung nhìn tồn hiện tại

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| stock_lot_id | uuid | Có | PK | Lô thuốc |
| cabinet_id | uuid | Có |  | Tủ thuốc |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| drug_id | uuid |  |  | Thuốc trong Drug DB |
| drug_name_snapshot | varchar |  |  | Tên thuốc chụp lại tại thời điểm lưu |
| unit | varchar |  |  | Đơn vị tồn |
| expires_on | date |  |  | Hạn dùng |
| quantity | numeric | Có |  | Tồn hiện tại (tổng biến động) |
| source_type | varchar | Có |  | Nguồn tạo |
| prescription_item_id | uuid |  |  | Dòng thuốc trong đơn |

## 5.4. Gia đình, đồng bộ và thông báo


### sharing.families: Nhóm gia đình

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| name | varchar | Có |  | Tên |
| created_by_user_id | uuid | Có |  | Người tạo |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### sharing.family_members: Thành viên

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| family_id | uuid | Có | FK → sharing.families | Gia đình |
| user_id | uuid | Có |  | Người dùng |
| member_role | varchar | Có |  | Vai trò trong gia đình |
| joined_at | timestamp |  |  | Ngày vào |
| left_at | timestamp |  |  | Ngày rời |
| created_at | timestamp |  |  | Thời điểm tạo |
| updated_at | timestamp |  |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### sharing.family_invitations: Lời mời

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| family_id | uuid | Có | FK → sharing.families | Gia đình |
| invited_by_user_id | uuid | Có |  | Người mời |
| invitee_email | varchar | Có |  | Email được mời |
| invite_code_hash | varchar | Có |  | Băm SHA-256 của mã mời |
| status | varchar | Có |  | Trạng thái |
| expires_at | timestamp | Có |  | Hạn hiệu lực |
| accepted_by_user_id | uuid |  |  | Người nhận lời |
| accepted_at | timestamp |  |  | Thời điểm nhận lời |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### sharing.caregiver_grants: Quyền người chăm sóc

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| caregiver_user_id | uuid | Có |  | Người chăm sóc |
| can_manage | boolean | Có |  | Được sửa |
| granted_by_user_id | uuid | Có |  | Người cấp quyền |
| created_at | timestamp |  |  | Thời điểm tạo |
| revoked_at | timestamp |  |  | Thời điểm thu hồi |

### sharing.profile_shares: Chia sẻ hồ sơ

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| profile_id | uuid | Có |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| grantee_user_id | uuid |  |  | Người được chia sẻ |
| grantee_family_id | uuid |  |  | Gia đình được chia sẻ |
| can_view | boolean | Có |  | Được xem |
| can_manage | boolean | Có |  | Được sửa |
| expires_at | timestamp |  |  | Hạn hiệu lực |
| created_by_user_id | uuid | Có |  | Người tạo |
| created_at | timestamp |  |  | Thời điểm tạo |
| revoked_at | timestamp |  |  | Thời điểm thu hồi |

### sync.client_mutations: Thay đổi thiết bị gửi lên

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | bigint | Có | PK | Khóa chính |
| device_id | uuid | Có |  | Thiết bị |
| mutation_id | uuid | Có |  | Mã thay đổi phía thiết bị, chống ghi trùng |
| actor_user_id | uuid | Có |  | Người thực hiện |
| entity_type | varchar | Có |  | Loại đối tượng |
| entity_id | uuid | Có |  | Mã đối tượng |
| operation | varchar | Có |  | Thao tác |
| base_version | bigint |  |  | Phiên bản thiết bị dựa vào |
| patch | json | Có |  | Dữ liệu thay đổi |
| occurred_at | timestamp | Có |  | Thời điểm xảy ra trên thiết bị |
| received_at | timestamp |  |  | Thời điểm máy chủ nhận |
| applied_at | timestamp |  |  | Thời điểm áp dụng |
| result_version | bigint |  |  | Phiên bản sau khi áp dụng |
| status | varchar | Có |  | Trạng thái |
| error_code | varchar |  |  | Mã lỗi |

### sync.change_feed: Dòng thay đổi để thiết bị kéo về

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| server_seq | bigint | Có | PK | Số thứ tự thay đổi (con trỏ kéo dữ liệu) |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| family_id | uuid |  |  | Gia đình |
| entity_type | varchar | Có |  | Loại đối tượng |
| entity_id | uuid | Có |  | Mã đối tượng |
| operation | varchar | Có |  | Thao tác |
| row_version | bigint |  |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |
| payload | json | Có |  | Nội dung |
| changed_at | timestamp |  |  | Thời điểm thay đổi |
| actor_user_id | uuid |  |  | Người thực hiện |
| device_id | uuid |  |  | Thiết bị |
| request_id | varchar |  |  | Mã yêu cầu |

### sync.conflicts: Xung đột đồng bộ

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| client_mutation_id | bigint | Có |  | Thay đổi gây xung đột |
| entity_type | varchar | Có |  | Loại đối tượng |
| entity_id | uuid | Có |  | Mã đối tượng |
| base_version | bigint |  |  | Phiên bản thiết bị dựa vào |
| server_version | bigint |  |  | Phiên bản trên máy chủ |
| client_patch | json | Có |  | Dữ liệu thiết bị gửi |
| server_record | json | Có |  | Bản ghi trên máy chủ |
| resolution | varchar |  |  | Cách giải quyết |
| resolved_by_user_id | uuid |  |  | Người xử lý |
| created_at | timestamp |  |  | Thời điểm tạo |
| resolved_at | timestamp |  |  | Thời điểm xử lý |

### notification.outbox: Hàng đợi thông báo đẩy

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| recipient_user_id | uuid | Có |  | Người nhận |
| profile_id | uuid |  |  | Hồ sơ sức khỏe sở hữu dữ liệu |
| notification_type | varchar | Có |  | Loại thông báo |
| deduplication_key | varchar | Có |  | Khóa chống gửi trùng |
| payload | json | Có |  | Nội dung |
| available_at | timestamp |  |  | Thời điểm được phép gửi |
| attempts | int | Có |  | Số lần đã thử |
| sent_at | timestamp |  |  | Thời điểm gửi |
| last_error | text |  |  | Lỗi lần gửi cuối |
| created_at | timestamp |  |  | Thời điểm tạo |

## 5.5. Cộng đồng


### community.doctor_verifications: Hồ sơ xác minh bác sĩ

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| doctor_user_id | uuid | Có | FK → identity.users | Bác sĩ |
| license_number | text | Có |  | Số giấy phép hành nghề |
| hospital_name | text | Có |  | Bệnh viện |
| specialty | text | Có |  | Chuyên khoa |
| status | varchar | Có |  | Trạng thái |
| verified_at | timestamp |  |  | Thời điểm xác nhận / duyệt |
| reject_reason | text |  |  | Lý do từ chối / đình chỉ |
| evidence_id | uuid |  | FK → community.verification_evidence | Ảnh minh chứng |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### community.verification_evidence: Tệp minh chứng

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| user_id | uuid | Có | FK → identity.users | Người dùng |
| storage_key | varchar | Có |  | Khóa tệp lưu trữ |
| mime_type | varchar | Có |  | Loại tệp |
| size | int | Có |  | Dung lượng (byte) |
| created_at | timestamp | Có |  | Thời điểm tạo |

### community.forum_topics: Chủ đề diễn đàn

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| name | text | Có |  | Tên |
| description | text |  |  | Mô tả |
| icon | varchar | Có |  | Biểu tượng |
| sort_order | int | Có |  | Thứ tự hiển thị |
| is_active | boolean | Có |  | Đang dùng |

### community.forum_posts: Bài viết

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| topic_id | uuid | Có | FK → community.forum_topics | Chủ đề |
| author_user_id | uuid | Có | FK → identity.users | Tác giả |
| title | text | Có |  | Tiêu đề |
| content | text | Có |  | Nội dung |
| status | varchar | Có |  | Trạng thái |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### community.forum_comments: Bình luận

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| post_id | uuid | Có | FK → community.forum_posts | Bài viết |
| author_user_id | uuid | Có | FK → identity.users | Tác giả |
| parent_comment_id | uuid |  | FK → community.forum_comments | Bình luận cha |
| content | text | Có |  | Nội dung |
| deleted_at | timestamp |  |  | Thời điểm xóa mềm |
| status | varchar | Có |  | Trạng thái |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### community.forum_likes: Lượt thích

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| post_id | uuid | Có | FK → community.forum_posts | Bài viết |
| user_id | uuid | Có | FK → identity.users | Người dùng |
| created_at | timestamp | Có |  | Thời điểm tạo |

### community.forum_reports: Báo cáo vi phạm

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| post_id | uuid | Có | FK → community.forum_posts | Bài viết |
| reporter_user_id | uuid | Có | FK → identity.users | Người báo cáo |
| reason | text | Có |  | Lý do |
| status | varchar | Có |  | Trạng thái |
| comment_id | uuid |  | FK → community.forum_comments | Bình luận bị báo cáo |
| resolved_at | timestamp |  |  | Thời điểm xử lý |
| resolved_by_user_id | uuid |  | FK → identity.users | Người xử lý |
| resolution_note | text |  |  | Ghi chú xử lý |
| resolution_snapshot | json |  |  | Bản chụp nội dung lúc xử lý |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### community.consultation_conversations: Hội thoại tư vấn

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| patient_user_id | uuid | Có | FK → identity.users | Bệnh nhân |
| doctor_user_id | uuid | Có | FK → identity.users | Bác sĩ |
| initiated_by_user_id | uuid | Có | FK → identity.users | Người mở hội thoại |
| status | varchar | Có |  | Trạng thái |
| source_type | varchar | Có |  | Nguồn tạo |
| created_at | timestamp | Có |  | Thời điểm tạo |
| updated_at | timestamp | Có |  | Thời điểm sửa gần nhất |
| row_version | bigint | Có |  | Phiên bản bản ghi, dùng phát hiện xung đột khi đồng bộ |

### community.consultation_messages: Tin nhắn tư vấn

| Cột | Kiểu | Bắt buộc | Khóa | Ý nghĩa |
|---|---|---|---|---|
| id | uuid | Có | PK | Khóa chính |
| conversation_id | uuid | Có | FK → community.consultation_conversations | Hội thoại |
| sender_user_id | uuid | Có | FK → identity.users | Người gửi |
| content | text | Có |  | Nội dung |
| attachment_type | varchar |  |  | Loại đính kèm |
| attachment_id | uuid |  |  | Mã đính kèm |
| attachment_snapshot | json |  |  | Bản chụp đơn thuốc đính kèm |
| created_at | timestamp | Có |  | Thời điểm tạo |
| read_at | timestamp |  |  | Thời điểm đọc |

## 5.6. Sơ đồ quan hệ thực thể (ERD, ký hiệu Chen)

![ERD Chen](../hinh/brd/05_erd.png)

**Hình 5.1.** Thực thể và mối kết hợp chính.

## 5.7. Mô hình quan hệ

![Mô hình quan hệ thuốc](../hinh/brd/05_quan_he_thuoc.png)

**Hình 5.2.** Nhóm bảng tủ thuốc, đơn thuốc, lịch uống. Đường đi từ tài khoản tới cữ uống: `users → profiles → prescriptions → prescription_items → schedule_rules → dose_occurrences → intake_events`; tồn kho là tổng các dòng `stock_movements` theo `stock_lots`.

![Mô hình quan hệ cộng đồng và gia đình](../hinh/brd/05_quan_he_cong_dong.png)

**Hình 5.3.** Nhóm bảng gia đình, xác minh bác sĩ, diễn đàn và tư vấn.
