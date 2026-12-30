# 2. Quy tắc nghiệp vụ

[← Mục lục](README.md)

Cột *Nguồn* là nơi quy tắc được cài đặt. `config` = `backend/app/core/config.py`; `local repo` = `MediTwinUI/lib/features/medicine/data/repositories/local_medicine_repository.dart`.

## 2.1. Tài khoản và phiên

| Mã | Quy tắc | Nguồn |
|---|---|---|
| BR-01 | Tự đăng ký chỉ được vai trò patient hoặc doctor | `auth/schemas.py` |
| BR-02 | Mật khẩu từ 8 ký tự, băm bằng scrypt; email được chuẩn hóa và không trùng (409) | `auth/service.py` |
| BR-03 | Sai mật khẩu 5 lần thì khóa 15 phút (429) | `auth/service.py` |
| BR-04 | Access token sống 15 phút, refresh token 30 ngày | `JWT_ACCESS_MINUTES`, `AUTH_REFRESH_DAYS` |
| BR-05 | Refresh token xoay vòng; dùng lại token cũ thì thu hồi cả phiên thiết bị | `auth/service.py` |
| BR-06 | Đăng xuất thu hồi thiết bị; app xóa phiên trên máy trước | `auth/service.py` |

## 2.2. Tủ thuốc và đơn thuốc

| Mã | Quy tắc | Nguồn |
|---|---|---|
| BR-10 | Tồn kho là tổng các biến động; không sửa hay xóa biến động cũ | `inventory.stock_movements`, view `current_stock` |
| BR-11 | Không cho tồn kho âm | local repo, `inventory/service.py` |
| BR-12 | App đánh dấu "sắp hết" khi còn dưới 3 đơn vị; máy chủ dùng ngưỡng 3 đơn vị hoặc 2 ngày dùng | màn chi tiết thuốc; `LOW_STOCK_MIN_QUANTITY`, `LOW_STOCK_MIN_DAYS` |
| BR-13 | Thêm thuốc trùng thì app đề nghị "Cộng dồn" | app bệnh nhân |
| BR-14 | Xóa thuốc và đơn là xóa mềm; lịch và cữ tương lai bị hủy | local repo |
| BR-15 | Kết quả OCR chỉ để điền biểu mẫu, người dùng xác nhận mới lưu; ảnh không được lưu | `chatbot/prescription_ocr.py` |

## 2.3. Lịch uống, nhắc và xác nhận

| Mã | Quy tắc | Nguồn |
|---|---|---|
| BR-20 | Tần suất: hằng ngày, cách n ngày, theo thứ; quan hệ bữa ăn: trước, sau, trong, không phụ thuộc | `medication/schedule_service.py`, local repo |
| BR-21 | Múi giờ Asia/Ho_Chi_Minh; cữ được sinh trước 7 ngày với mã xác định (uuid5) nên sinh lại không trùng | local repo, `workers/schedule_expander.py` |
| BR-22 | App cảnh báo (không chặn) khi hai giờ uống cách nhau dưới 4 giờ | app bệnh nhân |
| BR-23 | Được xác nhận sớm nhất 30 phút trước giờ hẹn; app đóng cữ lúc 23:59, máy chủ chấp nhận tới 48 giờ | local repo, `medication/intake_service.py` |
| BR-24 | Xác nhận trễ quá 30 phút ghi `taken_late` | như trên |
| BR-25 | Bỏ qua cữ (`skipped`, chỉ có ở API) phải có lý do | `medication/intake_service.py` |
| BR-26 | Không đủ tồn thì từ chối xác nhận (422); cữ đã có kết quả thì từ chối (409) | như trên |
| BR-27 | Xác nhận lặp lại cùng `(device_id, mutation_id)` không ghi hai lần | như trên |
| BR-28 | Nhắc cục bộ 4 lần: đúng giờ, +20, +40, +60 phút, không qua 23:59; nội dung thông báo không nêu tên thuốc | `core/notifications/notification_service.dart` |
| BR-29 | Ngày được tính tuân thủ khi số cữ đã uống bằng số cữ có lịch | `medication/adherence.py`, local repo |

## 2.4. Gia đình, thông báo và đồng bộ

| Mã | Quy tắc | Nguồn |
|---|---|---|
| BR-30 | Người tạo nhóm là quản lý và nhóm có sẵn "Tủ thuốc chung" | `sharing/router.py` |
| BR-31 | Mã mời 6 ký tự (bỏ 0, 1, I, O), lưu dạng băm SHA-256, hạn 7 ngày, chỉ đúng email được mời mới dùng được | `sharing/router.py` |
| BR-32 | Người tạo chỉ có thể giải tán nhóm; thành viên khác chỉ có thể rời | `sharing.exit_family` |
| BR-33 | Cảnh báo người chăm sóc khi quên 2 cữ liên tiếp; cách nhau ít nhất 4 giờ | `workers/scheduler_jobs.py`, `CAREGIVER_ALERT_COOLDOWN_SECONDS` |
| BR-34 | Nhắc lần hai sau 20 phút, tối đa 3 lần | `SECONDARY_REMINDER_DELAY_MINUTES`, `SECONDARY_REMINDER_MAX_ATTEMPTS` |
| BR-35 | Thông báo đẩy: khóa chống trùng, thử tối đa 5 lần (giãn cách 2ⁿ × 10 giây), kiểm tra lại quyền người nhận, nội dung chung chung | `workers/outbox_consumer.py`, `notification/policy.py` |
| BR-36 | Mỗi lô đồng bộ tối đa 100 thay đổi, chỉ trên hồ sơ của chính mình | `sync/mobile_router.py`, `sync/service.py` |
| BR-37 | Phiên bản gốc lệch phiên bản máy chủ thì ghi xung đột, không ghi đè | `sync/service.py` |

## 2.5. Cộng đồng và quản trị

| Mã | Quy tắc | Nguồn |
|---|---|---|
| BR-40 | Bác sĩ phải được xác minh mới được viết bài, bình luận, tư vấn | `community/policy.py` |
| BR-41 | Nội dung bị chặn nếu có từ cấm hoặc quá 5 liên kết | `community/policy.py` |
| BR-42 | Chỉ tác giả được sửa, xóa; xóa mềm | `community/service.py` |
| BR-43 | Bệnh nhân mở hội thoại thì `active` ngay; bác sĩ mở thì `pending` kèm tin nhắn đầu | `community/service.py` |
| BR-44 | Minh chứng xác minh là PNG/JPEG, tối đa 5 MB và 20 megapixel | `community/verification_service.py` |
| BR-45 | Đang `verified` hoặc `suspended` thì không được nộp lại | `community/verification_service.py` |
| BR-46 | Từ chối, đình chỉ phải có lý do từ 3 ký tự; số giấy phép không được trùng | `community/admin_service.py` |
| BR-47 | Xử lý báo cáo kiểm tra phiên bản; nội dung đã đổi thì phải tải lại | `community/admin_service.py` |
