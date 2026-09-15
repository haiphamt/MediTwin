# THIẾT KẾ AN TOÀN & BẢO MẬT DỮ LIỆU Y TẾ (SECURITY & PRIVACY - MEDITWIN)

> [!IMPORTANT]
> Vì hồ sơ sức khỏe và đơn thuốc là thông tin cá nhân đặc biệt nhạy cảm, tài liệu này chuẩn hóa toàn bộ các cấu hình bảo mật, tham số mật mã học, quy tắc kiểm soát ranh giới truy cập API và các tiêu chuẩn tuân thủ quyền riêng tư y tế trong toàn bộ hệ sinh thái **MediTwin**.

---

## 1. Kiểm Soát Quyền Truy Cập Chia Sẻ Hồ Sơ (Chính Sách `PROFILE_SHARE`)

Mọi thao tác truy vấn đến các bảng dữ liệu sức khỏe của người bệnh (`prescriptions`, `prescription_items`, `medication_schedules`, `intake_logs`) đều bắt buộc phải đối soát qua bảng chính sách phân quyền `profile_shares`.

### 1.1. Quy tắc Đối soát Truy vấn CSDL
Mỗi giao dịch đọc thông tin hồ sơ của người khác phải thực thi câu lệnh kiểm tra hợp lệ:
```sql
SELECT 1 
FROM profile_shares 
WHERE profile_id = :target_profile_id
  AND grantee_user_id = :requesting_user_id
  AND view_prescriptions = TRUE -- Hoặc view_schedules, view_health_background tương ứng với loại truy vấn
  AND granted_at <= CURRENT_TIMESTAMP
  AND (revoked_at IS NULL OR revoked_at > CURRENT_TIMESTAMP);
```
* **Thực thi Ranh giới**: Nếu truy vấn trả về 0 dòng kết quả, tầng Backend API lập tức từ chối và trả về mã lỗi `HTTP 403 Forbidden`.
* **Hiệu lực Thu hồi Tức thì**: Khi người dùng gạt tắt quyền chia sẻ sang "TẮT", hệ thống lập tức gán `revoked_at = CURRENT_TIMESTAMP`. Mọi thông báo WebSocket hoặc tiến trình đọc ngầm của thiết bị nhận chia sẻ phải dừng lại ngay lập tức trong vòng tối đa 30 giây hoặc ở lần thăm dò tiếp theo.

---

## 2. Kiểm Soát Quyền Riêng Tư Trợ Lý AI (Cổng Cấp Quyền Phiên 24h)

* **Trạng thái Mặc định (Privacy-by-Default)**: Mọi nút tích chọn cấp quyền dữ liệu (`allow_medicines`, `allow_prescriptions`, `allow_conditions`) trong bảng `ai_consents` bắt buộc phải khởi tạo ở trạng thái **TẮT (`FALSE`)**.
* **Vòng đời Cấp quyền**:
  - Khi người dùng tích chọn quyền và xác nhận, hệ thống tạo bản ghi trong bảng `ai_consents`.
  - Mốc thời gian hết hạn `expires_at` được tính chính xác bằng `granted_at + 86400 giây` (đúng 24 giờ), tuân thủ nghiêm ngặt theo [BR-AI-001](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-001-cap-quyen-tam-thoi-theo-phien-24-gio) và [ADR-002](file:///d:/AISC26/docs/05-kien-truc/adr.md#adr-002-kiem-soat-ngu-canh-tro-ly-ai-theo-phien-24-gio-session-bound-ai-context-consent).
* **Kiểm tra Ranh giới Truy cập AI**:
  Khi tầng Backend RAG xử lý câu hỏi, hệ thống kiểm tra token cấp quyền hợp lệ trước khi truy vấn dữ liệu đưa vào prompt:
  ```sql
  SELECT scope_medicines, scope_prescriptions, scope_lab_results, scope_conditions, scope_allergies 
  FROM ai_consents 
  WHERE user_id = :user_id 
    AND session_id = :session_id 
    AND expires_at > CURRENT_TIMESTAMP 
    AND status = 'active';
  ```
  Nếu không có bản ghi cấp quyền nào còn hiệu lực, hoặc toàn bộ các scope đều là `FALSE`, hệ thống **tuyệt đối không truy vấn bất kỳ thông tin cá nhân nào**, và AI chỉ xử lý câu hỏi dựa trên kiến thức Dược chung.

---

## 3. Tiêu Chuẩn Mật Mã Học & Lưu Trữ Dữ Liệu An Toàn

### 3.1. Mã hóa CSDL Cục bộ Trên Thiết Bị Di Động (SQLCipher)
* **Thuật toán**: Tiêu chuẩn mã hóa nâng cao **AES-256-CBC** (256-bit key trong chế độ Cipher Block Chaining).
* **Dẫn xuất Khóa (Key Derivation)**: Khóa giải mã CSDL được tạo ra qua thuật toán PBKDF2 (Password-Based Key Derivation Function 2) kết hợp HMAC-SHA256 với **64.000 vòng lặp**.
* **Lưu trữ Khóa An toàn**: Khóa sau khi dẫn xuất được lưu trữ độc quyền trong vùng nhớ phần cứng bảo mật (`flutter_secure_storage` trên iOS Keychain / Android KeyStore). Khóa được xóa sạch khỏi bộ nhớ RAM khi ứng dụng chuyển sang trạng thái tạm dừng (Suspended) hoặc màn hình bị khóa.

### 3.2. Bảo mật Token Xác thực
* Toàn bộ JWT Access Token và Refresh Token bắt buộc phải được mã hóa và lưu trữ trong `flutter_secure_storage`. Nghiêm cấm lưu token dưới dạng văn bản thô trong `SharedPreferences` (Android XML) hoặc `NSUserDefaults` (iOS plist).

---

## 4. An Toàn Kênh Truyền Thông & Phòng Chat Tư Vấn

* **Giao thức Bảo mật WebSocket (WSS)**: Mọi luồng trao đổi tin nhắn thời gian thực bắt buộc phải chạy qua giao thức **TLS 1.3**. Chặn hoàn toàn các kết nối không mã hóa `ws://`.
* **Xử lý Báo cáo Vi phạm Nội dung**:
  - Khi người dùng gửi báo cáo vi phạm (`VIOLATION_REPORT`) trong phòng chat, hệ thống trích xuất **20 tin nhắn gần nhất** từ `consultation_messages` để gửi lên bộ phận kiểm duyệt.
  - Các tin nhắn này được mã hóa bằng khóa công khai (Public Key) của Admin. Chỉ Quản trị viên hệ thống có khóa bí mật (Private Key) mới được phép giải mã để xem xét bằng chứng trong quá trình xử lý khiếu nại.
