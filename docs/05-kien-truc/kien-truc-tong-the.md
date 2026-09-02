# KIẾN TRÚC TỔNG THỂ HỆ THỐNG (SYSTEM ARCHITECTURE - MEDITWIN)

Tài liệu này đặc tả toàn bộ kiến trúc kỹ thuật của hệ sinh thái **MediTwin**, mô hình hoạt động Ngoại tuyến (Offline-First), luồng đồng bộ dữ liệu hai chiều và các lớp bảo vệ an toàn dữ liệu y tế.

---

## 1. Sơ Đồ Khối Kiến Trúc Tổng Thể

Hệ thống được thiết kế theo mô hình đa tầng (Multi-tier Architecture) với khả năng tách biệt độc lập giữa tầng Giao diện (Client), Tầng Dịch vụ Máy chủ (Backend Gateway), Hàng đợi Xử lý ngầm (Background Workers) và Cơ sở dữ liệu:

```mermaid
graph TD
    subgraph Tầng Ứng dụng Client (Flutter)
        PatientApp["📱 App Bệnh nhân (MediTwinUI - Flutter Mobile)"]
        DoctorApp["📱 App Bác sĩ (AdminDoctorUI - Flutter Mobile)"]
        AdminWeb["🛡️ Web Quản trị (AdminDoctorUI/admin_web - Flutter Web)"]
    end
    
    subgraph Tầng Dịch vụ Máy chủ (FastAPI REST API)
        AuthService["🔐 Dịch vụ Xác thực & Phân quyền (Auth & RBAC)"]
        CabinetService["💊 Dịch vụ Quản lý Thuốc & Đơn thuốc"]
        SyncEngine["🔄 Bộ Điều phối Đồng bộ Ngoại tuyến (Sync Engine)"]
        ChatEngine["💬 Dịch vụ Diễn đàn & Chat Tư vấn WebSocket"]
        AIGateway["🤖 Cổng Tích hợp Trợ lý AI (Gemini Gateway)"]
    end
    
    subgraph Tầng Xử lý Tác vụ Ngầm (Worker)
        OCRWorker["👁️ Xử lý Nhận dạng Ảnh Đơn thuốc (OCR Worker)"]
        AlertWorker["⏰ Quét Bỏ lỡ Cữ & Bắn Cảnh báo Khẩn cấp"]
    end
    
    subgraph Cơ sở Dữ liệu & Dịch vụ Ngoài
        PostgresSystem[("🗄️ PostgreSQL 1: CSDL Hệ thống (system-db.sql)")]
        PostgresDrug[("💊 PostgreSQL 2: CSDL Danh mục Thuốc (drug-db.sql)")]
        FirebaseFCM["🔔 Firebase Cloud Messaging (FCM Push)"]
        GoogleGemini["🧠 Google Gemini API (RAG Y tế)"]
    end
    
    %% Kết nối
    PatientApp & DoctorApp & AdminWeb <--> AuthService
    PatientApp <--> CabinetService
    PatientApp <--> SyncEngine
    PatientApp & DoctorApp <--> ChatEngine
    PatientApp <--> AIGateway
    
    CabinetService <--> PostgresSystem
    SyncEngine <--> PostgresSystem
    ChatEngine <--> PostgresSystem
    OCRWorker <--> PostgresDrug
    OCRWorker <--> PostgresSystem
    AlertWorker --> FirebaseFCM
    AIGateway <--> GoogleGemini
```

---

## 2. Kiến Trúc Hoạt Động Ngoại Tuyến (Offline-First)

### 2.1. Nguyên lý vận hành
1. **Lưu trữ Cục bộ Toàn vẹn**: Thiết bị di động của Bệnh nhân sở hữu một cơ sở dữ liệu SQLite độc lập (`local-sqlite.sql`). Toàn bộ danh mục tủ thuốc, lịch trình uống, nhật ký và đơn thuốc được lưu trữ trực tiếp trên máy.
2. **Khởi chạy tức thì**: Khi mở ứng dụng, màn hình nạp dữ liệu từ SQLite với độ trễ dưới 100ms, không phụ thuộc vào trạng thái kết nối mạng.
3. **Báo thức trên thiết bị**: Hệ thống sử dụng dịch vụ Báo thức hệ điều hành (`flutter_local_notifications` / Alarm Manager) lên lịch sẵn trước 7 ngày, đảm bảo chuông báo thức luôn phát đúng giờ ngay cả khi tắt mạng hoặc ở chế độ máy bay.

---

## 3. Cơ Chế Đồng Bộ Hai Chiều (Two-Way Synchronization)

### 3.1. Luồng Ghi nhận & Đẩy dữ liệu (Push Sync)
- Khi thiết bị không có mạng, mọi thao tác (Thêm thuốc, Bấm xác nhận uống, Sửa đơn) được ghi vào bảng nhật ký thay đổi `sync_change_log` trên SQLite với cờ `is_synced = 0`.
- Khi thiết bị có mạng trở lại, ứng dụng tự động đóng gói toàn bộ các bản ghi chưa đồng bộ thành một gói Batch và gửi lên endpoint `POST /sync/push`.
- Máy chủ PostgreSQL thực hiện hợp nhất dữ liệu, đối soát mốc thời gian `updated_at` (chiến lược Last-Write-Wins có kiểm tra xung đột) và phản hồi xác nhận thành công.
- Ứng dụng cập nhật cờ `is_synced = 1` cho các bản ghi đã được đẩy lên an toàn.

### 3.2. Luồng Kéo dữ liệu Mới (Pull Sync)
- Thiết bị định kỳ gọi `GET /sync/pull?since={last_sync_timestamp}` để lấy toàn bộ các thay đổi phát sinh từ các thiết bị khác trong gia đình (ví dụ: người thân thêm thuốc vào tủ chung).
- Dữ liệu kéo về được cập nhật trực tiếp vào SQLite cục bộ.

---

## 4. Bảo Mật & Phân Quyền Đa Tầng

1. **Bảo mật Truyền tải & Lưu trữ**:
   - 100% kết nối mạng sử dụng HTTPS/WSS với chứng chỉ mã hóa TLS.
   - Token JWT (Access Token thời hạn 15 phút, Refresh Token 30 ngày) được lưu trữ trong bộ nhớ bảo mật phần cứng (`flutter_secure_storage`).
2. **Kiểm soát Quyền riêng tư AI**:
   - Trợ lý AI chỉ nhận dữ liệu khi người dùng chủ động cấp quyền tại phiên hỏi đáp.
   - Phiên cấp quyền tự động hết hạn và bị thu hồi hoàn toàn sau đúng 24 giờ.
3. **Phân quyền Bác sĩ & Quản trị**:
   - Toàn bộ các API liên quan đến duyệt bác sĩ, khóa tài khoản được bảo vệ bằng middleware kiểm tra vai trò Quản trị viên (`role = 'admin'`).
   - Bác sĩ chỉ được phép phát ngôn và tư vấn khi hồ sơ đã chuyển sang trạng thái `verified`.
