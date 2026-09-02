# YÊU CẦU PHI CHỨC NĂNG HỆ THỐNG (NON-FUNCTIONAL REQUIREMENTS - MEDITWIN)

Tài liệu này chuẩn hóa toàn bộ các tiêu chuẩn chất lượng, hiệu năng, bảo mật, khả năng hoạt động ngoại tuyến và trải nghiệm người dùng của hệ sinh thái **MediTwin**.

---

## 1. Khả năng Ngoại tuyến & Đồng bộ Dữ liệu

### NFR-SYNC-001: Khả năng Hoạt động Ngoại tuyến (Offline-First)
* **Mô tả**: Toàn bộ thao tác xem tủ thuốc, xem lịch nhắc và bấm xác nhận uống thuốc phải đọc và ghi trực tiếp vào cơ sở dữ liệu SQLite cục bộ trên thiết bị mà không phụ thuộc vào kết nối mạng.
* **Chỉ số mục tiêu**: Thời gian khởi động ứng dụng và hiển thị màn hình lịch thuốc trong ngày đạt dưới **300ms** khi không có Internet.
* **Trạng thái**: Đã thiết kế kiến trúc / Đang triển khai tầng Local SQLite.

---

### NFR-SYNC-002: Tính Toàn vẹn của Hàng đợi Đồng bộ
* **Mô tả**: Mọi thay đổi dữ liệu (Thêm, Sửa, Xóa) phát sinh trong lúc mất mạng phải được lưu vào bảng ghi nhật ký `sync_change_log`. Khi có mạng trở lại, tiến trình đồng bộ ngầm tự động đẩy dữ liệu lên máy chủ theo đúng thứ tự thời gian.
* **Chỉ số mục tiêu**: 0% bản ghi bị trùng lặp hoặc thất thoát dữ liệu sau khi đồng bộ lên PostgreSQL trung tâm.
* **Trạng thái**: Đã thiết kế kiến trúc / Đang triển khai.

---

## 2. Bảo mật & Bảo vệ Quyền riêng tư Y tế

### NFR-SEC-001: Lưu trữ Mã hóa Bảo mật trên Thiết bị
* **Mô tả**: Toàn bộ token xác thực (JWT Access Token, Refresh Token) và thông tin đăng nhập phải được lưu trữ an toàn trong vùng nhớ phần cứng (`flutter_secure_storage` trên iOS Keychain / Android KeyStore).
* **Chỉ số mục tiêu**: Token được cách ly hoàn toàn, không thể đọc trộm bằng các công cụ quét bộ nhớ thông thường.
* **Trạng thái**: Đã cấu hình mã nguồn.

---

### NFR-SEC-002: Kiểm soát Phiên Cấp quyền Trợ lý AI
* **Mô tả**: Dữ liệu hồ sơ bệnh án (tủ thuốc, đơn thuốc) chỉ được gửi kèm vào ngữ cảnh của Trợ lý AI khi người dùng chủ động cho phép và phiên cấp quyền phải hết hạn chính xác sau **24 giờ**.
* **Chỉ số mục tiêu**: Sau 24 giờ, 100% ngữ cảnh cũ bị xóa và AI từ chối truy cập dữ liệu cá nhân cho đến khi được cấp quyền mới.
* **Trạng thái**: Đã thiết kế kiến trúc / Đang triển khai.

---

## 3. Khả năng Tiếp cận & Trải nghiệm Người dùng (Accessibility)

### NFR-ACC-001: Co giãn Font chữ cho Người cao tuổi
* **Mô tả**: Giao diện ứng dụng phải hỗ trợ co giãn kích thước chữ hệ thống lên đến **2.0x** mà không bị tràn màn hình (`RenderFlex overflow`), không bị đè chữ hoặc mất nút bấm.
* **Chỉ số mục tiêu**: 0 lỗi layout overflow trên mọi kích thước màn hình từ 320dp đến máy tính bảng.
* **Trạng thái**: Đã hoàn thành trên giao diện.

---

### NFR-ACC-002: Kích thước Vùng chạm Thao tác
* **Mô tả**: Mọi nút bấm tương tác (bộ tăng giảm số lượng tồn kho, nút xác nhận uống thuốc, nút gửi tin nhắn) phải có diện tích vùng chạm tối thiểu **48dp x 48dp** để người lớn tuổi dễ thao tác.
* **Chỉ số mục tiêu**: Tuân thủ tiêu chuẩn tiếp cận WCAG 2.1 AAA.
* **Trạng thái**: Đã hoàn thành trên giao diện.

---

## 4. Hiệu năng & Độ chính xác

### NFR-PERF-001: Tốc độ Tra cứu Danh mục Thuốc
* **Mô tả**: Tìm kiếm tên thuốc gần đúng (Fuzzy Search Trigram) trên danh mục thuốc chuẩn phải phản hồi nhanh chóng với độ trễ thấp.
* **Chỉ số mục tiêu**: Thời gian phản hồi tìm kiếm thuốc dưới **150ms** với tập dữ liệu hơn 10.000 loại thuốc.
* **Trạng thái**: Đã thiết kế chỉ mục GIN trên PostgreSQL.

---

### NFR-PERF-002: Độ chính xác Báo thức Nhắc thuốc
* **Mô tả**: Chuông báo thức nhắc cữ thuốc phải được kích hoạt chính xác theo thời gian thực của thiết bị.
* **Chỉ số mục tiêu**: Độ lệch thời gian kích hoạt báo thức dưới **5 giây** so với giờ hẹn định trước.
* **Trạng thái**: Đã triển khai cơ chế Exact Alarm cục bộ.
