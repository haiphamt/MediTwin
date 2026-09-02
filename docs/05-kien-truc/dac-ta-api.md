# ĐẶC TẢ GIAO DIỆN LẬP TRÌNH ỨNG DỤNG (API SPECIFICATION - MEDITWIN)

Tài liệu này đặc tả danh mục các Endpoint API RESTful của máy chủ **FastAPI Backend**, phương thức truyền nhận dữ liệu và mã trạng thái phản hồi.

---

## 1. Quy Chuẩn Chung của API

* **Địa chỉ gốc (Base URL)**: `https://api.meditwin.vn/api/v1` (Môi trường phát triển: `http://localhost:8000/api/v1`).
* **Định dạng dữ liệu**: `application/json` (Encoding: UTF-8).
* **Xác thực phiên (Authentication)**: Gửi qua tiêu đề HTTP Header `Authorization: Bearer <access_token>`.
* **Cấu trúc phản hồi chuẩn (Standard JSON Envelope)**:
  ```json
  {
    "success": true,
    "data": {},
    "message": "Thao tác thành công",
    "error_code": null
  }
  ```

---

## 2. Danh Mục Endpoint Chi Tiết Theo Phân Hệ

### 2.1. Phân hệ Xác thực & Tài khoản (`/auth`)
* `POST /auth/register`: Đăng ký tài khoản mới (nhận số điện thoại/email, mật khẩu, họ tên, vai trò).
* `POST /auth/login`: Đăng nhập hệ thống, cấp phát JWT Access Token (15 phút) và Refresh Token (30 ngày).
* `POST /auth/refresh`: Cấp mới Access Token từ Refresh Token hợp lệ.
* `POST /auth/logout`: Thu hồi token hiện tại.
* `GET /auth/me`: Lấy thông tin tài khoản đang đăng nhập.

---

### 2.2. Phân hệ Tủ thuốc & Danh mục (`/cabinet` & `/drugs`)
* `GET /drugs/search?q={query}`: Tra cứu tìm kiếm mờ tên thuốc từ Cơ sở dữ liệu Dược tham chiếu.
* `GET /cabinet/items`: Lấy toàn bộ danh sách thuốc trong tủ cá nhân hoặc tủ gia đình.
* `POST /cabinet/items`: Thêm thuốc mới vào tủ (thuốc danh mục chuẩn hoặc thuốc tự nhập).
* `PUT /cabinet/items/{item_id}`: Cập nhật thông tin thuốc, số lượng tồn kho hoặc hạn sử dụng.
* `DELETE /cabinet/items/{item_id}`: Xóa một bản ghi thuốc ra khỏi tủ.

---

### 2.3. Phân hệ Đơn thuốc & Số hóa OCR (`/prescriptions` & `/ocr`)
* `GET /prescriptions`: Lấy danh sách các đơn thuốc đã lưu của người dùng.
* `POST /ocr/scan`: Tải ảnh chụp đơn thuốc lên, kích hoạt dịch vụ bóc tách OCR và trả về JSON cấu trúc điền sẵn form.
* `POST /prescriptions`: Lưu đơn thuốc chính thức sau khi người dùng đã xác minh và chỉnh sửa.
* `PUT /prescriptions/{rx_id}`: Chỉnh sửa thông tin đơn thuốc hoặc cập nhật trạng thái (`active`, `completed`, `archived`).
* `DELETE /prescriptions/{rx_id}`: Xóa hoặc lưu trữ đơn thuốc.

---

### 2.4. Phân hệ Lịch trình & Nhật ký Uống thuốc (`/schedules` & `/intakes`)
* `GET /schedules`: Lấy danh sách các phác đồ và lịch uống thuốc đang kích hoạt.
* `POST /schedules`: Tạo mới một lịch uống thuốc (kèm tần suất, các khung giờ cữ, ghi chú bữa ăn).
* `PUT /schedules/{schedule_id}`: Sửa lịch hoặc tạm ngưng (`status = 'paused'`).
* `GET /intakes/today`: Lấy danh sách các cữ thuốc cần uống trong ngày (Today Schedule View).
* `POST /intakes/confirm`: Xác nhận đã uống thuốc (`Taken` / `Taken Late`), tự động kích hoạt trừ tồn kho trong tủ.
* `POST /intakes/compensate`: Xác nhận uống bù cữ thuốc bị bỏ lỡ trong vòng 48 giờ.
* `POST /intakes/skip`: Đánh dấu bỏ qua cữ thuốc kèm lý do bắt buộc.
* `GET /analytics/adherence`: Lấy báo cáo tỷ lệ tuân thủ (%) và chuỗi ngày Streak theo tuần/tháng.

---

### 2.5. Phân hệ Nhóm Gia đình (`/families`)
* `POST /families`: Khởi tạo một nhóm gia đình mới.
* `GET /families/{family_id}`: Xem thông tin nhóm, danh sách thành viên và tủ thuốc dùng chung.
* `POST /families/{family_id}/invitations`: Sinh mã mời 6 ký tự hoặc gửi email mời thành viên (hiệu lực 7 ngày).
* `POST /families/invitations/accept`: Nhập mã để chấp nhận tham gia nhóm gia đình.
* `POST /families/{family_id}/dependents`: Tạo hồ sơ Người phụ thuộc và chỉ định Người chăm sóc (`Caregiver`).
* `PUT /families/{family_id}/sharing`: Bật/tắt chế độ chia sẻ lịch uống thuốc cá nhân cho các thành viên trong nhóm.

---

### 2.6. Phân hệ Đồng bộ Ngoại tuyến (`/sync`)
* `POST /sync/push`: Nhận gói Batch nhật ký thay đổi từ SQLite thiết bị, xử lý ghi vào PostgreSQL và phản hồi kết quả đối soát.
* `GET /sync/pull?since={timestamp}`: Kéo toàn bộ các thay đổi mới phát sinh từ máy chủ về máy kể từ mốc thời gian chỉ định.

---

### 2.7. Phân hệ Trợ lý AI & Diễn đàn (`/ai` & `/forum`)
* `POST /ai/consent`: Lưu phiên cấp quyền truy cập dữ liệu tạm thời cho Trợ lý AI (có thời hạn cố định 24 giờ).
* `POST /ai/chat`: Gửi câu hỏi kèm ngữ cảnh được phép tới Gemini Gateway, nhận câu trả lời dạng stream thời gian thực kèm tuyên bố miễn trừ y tế.
* `GET /forum/topics`: Lấy danh sách các chủ đề y tế.
* `GET /forum/posts`: Lấy bảng tin bài viết hỏi đáp cộng đồng.
* `POST /forum/posts`: Đăng bài hỏi đáp mới.
* `POST /forum/posts/{post_id}/comments`: Đăng câu trả lời tư vấn (tự động gắn Huy hiệu Bác sĩ nếu tài khoản đã xác thực).

---

### 2.8. Phân hệ Quản trị Hệ thống (`/admin`)
* `GET /admin/doctors/pending`: Lấy danh sách hồ sơ chứng chỉ hành nghề bác sĩ đang chờ duyệt.
* `POST /admin/doctors/{doctor_id}/verify`: Phê duyệt bác sĩ (cấp tích xanh).
* `POST /admin/doctors/{doctor_id}/reject`: Từ chối hồ sơ bác sĩ (bắt buộc truyền trường `reject_reason`).
* `GET /admin/users`: Lấy danh sách tài khoản người dùng kèm bộ lọc trạng thái và vai trò.
* `POST /admin/users/{user_id}/lock`: Khóa tài khoản vi phạm và lập tức thu hồi token phiên đăng nhập.
* `POST /admin/users/{user_id}/unlock`: Mở khóa lại tài khoản sau khi xử lý khiếu nại.
* `GET /admin/dashboard/stats`: Lấy số liệu thống kê KPI tổng quan toàn hệ thống.
