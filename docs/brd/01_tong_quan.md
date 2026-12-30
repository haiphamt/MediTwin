# 1. Tổng quan

[← Mục lục](README.md)

## 1.1. Vấn đề và mục tiêu

Người dùng thuốc dài ngày hay quên cữ, không biết trong tủ còn bao nhiêu thuốc, khó giữ lại đơn thuốc và khó để người thân theo dõi. MediTwin là nền tảng quản lý dùng thuốc gồm app cho bệnh nhân, app cho bác sĩ, trang quản trị và máy chủ.

| Mã | Mục tiêu | Đo bằng |
|---|---|---|
| G-01 | Quản lý tủ thuốc và đơn thuốc một chỗ, nhập đơn nhanh bằng ảnh | Thuốc, tồn kho, đơn được lưu và xem lại được |
| G-02 | Nhắc đúng giờ, kể cả khi mất mạng | Thông báo cục bộ tại 0, +20, +40, +60 phút |
| G-03 | Ghi nhận tuân thủ chính xác | Mỗi cữ có đúng một kết quả; tỷ lệ và chuỗi ngày |
| G-04 | Gia đình cùng quản lý thuốc | Tủ thuốc chung, cảnh báo người thân |
| G-05 | Hỏi đáp và tư vấn có kiểm soát | Trợ lý AI trả lời theo nguồn; bác sĩ phải được xác minh |

## 1.2. Phạm vi

**Trong phạm vi:** đăng ký, đăng nhập; hồ sơ sức khỏe; tủ thuốc, tồn kho; đơn thuốc nhập tay hoặc OCR; lịch uống, nhắc thuốc, xác nhận, thống kê tuân thủ; đồng bộ ngoại tuyến; gia đình và tủ thuốc chung; trợ lý AI; tư vấn bác sĩ, diễn đàn; xác minh bác sĩ và kiểm duyệt.

**Ngoài phạm vi:** chẩn đoán bệnh, kê đơn, mua bán thuốc, thanh toán, kết nối hệ thống bệnh viện hoặc thiết bị đeo, gọi video.

## 1.3. Tác nhân

| Mã | Tác nhân | Ứng dụng | Vai trò |
|---|---|---|---|
| A-01 | Bệnh nhân | MediTwinUI | Quản lý thuốc, lịch, hồ sơ; hỏi AI; tư vấn; diễn đàn |
| A-02 | Người chăm sóc / thành viên gia đình | MediTwinUI | Dùng tủ thuốc chung, nhận cảnh báo |
| A-03 | Bác sĩ | AdminDoctorUI | Nộp hồ sơ xác minh, tư vấn, tham gia diễn đàn |
| A-04 | Quản trị viên | admin_web | Xét duyệt bác sĩ, kiểm duyệt. Tài khoản tạo bằng lệnh `app/modules/auth/cli.py` |
| S-01 | Gemini API | | Trợ lý AI, đọc đơn thuốc |
| S-02 | Firebase Cloud Messaging | | Đẩy thông báo |
| S-03 | Drug DB | | Dữ liệu thuốc, chỉ đọc |

## 1.4. Kiến trúc

![Kiến trúc tổng thể](../hinh/brd/01_kien_truc.png)

**Hình 1.1.** Ba ứng dụng Flutter gọi một máy chủ FastAPI qua REST và WebSocket.

- **App bệnh nhân** làm việc theo kiểu local-first: trên điện thoại đọc ghi SQLite trước, trigger đưa thay đổi vào hàng đợi, `MobileSyncService` đẩy lên và kéo về. Trên web, app gọi thẳng API.
- **Máy chủ** chia module: auth, identity, health, inventory, medication, sync, notification, sharing, community, chatbot.
- **Worker** (`python -m app.workers.run_notifications`) chạy mỗi 15 giây, có khóa advisory của PostgreSQL để chỉ một tiến trình làm việc: sinh cữ uống, chốt cữ quên, tạo nhắc và cảnh báo, gửi hàng đợi qua FCM.

## 1.5. Triển khai

![Triển khai](../hinh/brd/01_trien_khai.png)

**Hình 1.2.** API và worker là hai tiến trình riêng (`SERVICE_ROLE=api` hoặc `worker`) dùng chung mã nguồn. CSDL hệ thống và Drug DB tách riêng. Môi trường chọn bằng `APP_ENV`: development, test, staging, production.
