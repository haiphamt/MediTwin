# 6. Vấn đề còn tồn tại và đề xuất cải thiện

[← Mục lục](README.md)

Các mục dưới đây tìm được khi đọc mã, chưa được xác nhận bằng chạy thử. Chưa mục nào được sửa.

## 6.1. Vấn đề trong mã

| Mã | Mức | Vấn đề | Đề xuất |
|---|---|---|---|
| SL-01 | Cao | **Đã sửa (27/12/2026).** App bác sĩ từng chờ `approved` trong khi máy chủ trả `verified`, nên bác sĩ đã duyệt bị giữ ở màn xác minh | App so với `verified`; màn xác minh có nút vào diễn đàn |
| SL-02 | Thấp | **Đính chính, đã dọn (27/12/2026).** Bản phân tích trước ghi trang quản trị hiển thị dữ liệu giả là sai: các màn đang mở được (bảng điều khiển, duyệt bác sĩ, kiểm duyệt, chuyên mục) đã gọi API thật; dữ liệu giả nằm trong mã không dùng tới | Đã xóa mã không dùng |
| SL-03 | Cao | **Đã sửa (27/12/2026).** Trước đó không nơi nào tạo `caregiver_grants`, nên cảnh báo người thân không tới được ai | Công tắc trong nhóm gia đình (UC17); khi triển khai PostgreSQL cần chạy migration `system_0008` |
| SL-04 | Trung bình | Phiên đồng ý AI "24 giờ" chỉ là hộp thoại, không kiểm tra hết hạn; lựa chọn chia sẻ xét nghiệm không được dùng | Lưu vào `health.ai_consents` và kiểm tra ở máy chủ |
| SL-05 | Trung bình | CORS `*` | Giới hạn danh sách nguồn theo môi trường |
| SL-06 | Trung bình | Không có API quên mật khẩu; app chỉ hiện chữ hướng dẫn | Đặt lại qua email |
| SL-07 | Trung bình | Không có API khóa, mở khóa tài khoản (UC23) | Thêm vào `/api/v1/admin`, thu hồi phiên khi khóa |
| SL-08 | Trung bình | Xung đột đồng bộ được ghi nhưng người dùng không thấy | Màn hình chọn bản giữ lại |
| SL-09 | Thấp | Ngưỡng "sắp hết" ở app (dưới 3) viết cứng, khác cấu hình máy chủ; `EXPIRING_SOON_DAYS` và `expires_on` chưa dùng ở app | Dùng một ngưỡng, thêm hạn dùng |
| SL-10 | Thấp | Chưa sửa được nội dung đơn thuốc; không có nút tạm ngưng lịch | Bổ sung UC08, UC11 |
| SL-11 | Thấp | App bác sĩ còn mã mock cho các màn không có đường vào (trang chủ, thông tin cá nhân, chứng chỉ); `api_endpoints.dart` liệt kê đường dẫn không tồn tại | Xóa mã không dùng |

## 6.2. Chỗ tài liệu cũ khác mã nguồn

| Tài liệu cũ | Mã nguồn |
|---|---|
| Không có trạng thái uống trễ, bỏ qua (BR-INT-001) | Có `taken_late`, `skipped` |
| Xác nhận uống vẫn thành công khi tồn bằng 0 | Bị từ chối |
| Hạn xác nhận 120 phút; xác nhận lúc nào cũng được | Tới 23:59; sớm nhất 30 phút trước giờ |
| Hủy xác nhận thì hoàn tồn (BR-MED-002) | Không thấy chức năng này |
| OCR bằng OpenCV + Tesseract, `/api/ocr/upload`, khớp ≥ 80% | Gemini, `/api/v1/assistant/prescription-ocr` |
| Lưu ảnh đơn kèm SHA-256 (BR-RX-004) | Ảnh không được lưu |
| Lý do từ chối bác sĩ từ 10 ký tự | Từ 3 ký tự |
| Khóa tài khoản và danh sách đen token | Chưa có |
| Xung đột đồng bộ ưu tiên theo thời gian và hỏi người dùng | So phiên bản, ghi xung đột, không có giao diện |
| Tìm bệnh nhân theo luồng riêng | `GET /chat/patients` |
| Tạo lịch cho người phụ thuộc | Chưa làm |
| Có Celery và OCR worker | Chỉ có worker thông báo |
| Danh sách Use Case dừng ở UC23 | Bổ sung UC24–UC30: đăng ký, đăng nhập, đăng xuất, hồ sơ sức khỏe, đồng bộ, nộp xác minh, kiểm duyệt báo cáo |

## 6.3. Lưu ý khi triển khai

- Worker phải chạy riêng với `SERVICE_ROLE=worker`; ở staging và production cần khóa FCM hợp lệ.
- Không bật `ENABLE_LEGACY_API`: API cũ tin danh tính do client gửi lên.
- `COMMUNITY_ALLOW_DEV_IDENTITY` phải để `False`.
- Đổi CORS trước khi mở ra Internet.
