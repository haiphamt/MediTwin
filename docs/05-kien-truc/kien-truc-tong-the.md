# KIẾN TRÚC TỔNG THỂ HỆ THỐNG (SYSTEM ARCHITECTURE - MEDITWIN)

> **Tiến độ 15/10/2026:** đây là kiến trúc/tiêu chí mục tiêu. Kết quả chạy thực tế và phần chưa tích hợp xem [audit toàn hệ thống](../../reports/system-audit-2026-10-15.md); không suy ra nghiệm thu chỉ từ checklist thiết kế.

> [!IMPORTANT]
> Tài liệu này đặc tả toàn bộ kiến trúc kỹ thuật của hệ sinh thái **MediTwin**, bao gồm mô hình hoạt động Ngoại tuyến (Offline-First), luồng đồng bộ dữ liệu hai chiều, đặc tả kỹ thuật các thành phần cốt lõi và các lớp bảo vệ an toàn dữ liệu y tế.

---

## 1. Sơ Đồ Khối Kiến Trúc Đa Tầng (Multi-Tier Architecture)

Hệ thống được thiết kế theo mô hình đa tầng với ranh giới phân định rõ ràng giữa Tầng Giao diện Ứng dụng (Client), Tầng Dịch vụ Máy chủ (Backend Gateway), Hàng đợi Xử lý Tác vụ Ngầm (Background Workers) và Tầng Cơ sở Dữ liệu:

```mermaid
graph TD
    subgraph Tầng Ứng dụng Client (Flutter)
        PatientApp["📱 App Bệnh nhân (MediTwinUI - Flutter Mobile)"]
        DoctorApp["📱 App Bác sĩ (AdminDoctorUI - Flutter Mobile)"]
        AdminWeb["🛡️ Web Quản trị (admin_web - Flutter Web)"]
    end
    
    subgraph Tầng Dịch vụ Máy chủ (FastAPI REST & WebSocket)
        AuthService["🔐 Dịch vụ Xác thực & Phân quyền (Auth & RBAC)"]
        CabinetService["💊 Dịch vụ Quản lý Thuốc & Tủ thuốc"]
        SyncEngine["🔄 Bộ Điều phối Đồng bộ Ngoại tuyến (Sync Engine)"]
        ChatEngine["💬 Dịch vụ Diễn đàn & Chat Tư vấn WebSocket"]
        AIGateway["🤖 Cổng Tích hợp Trợ lý AI (Gemini Gateway)"]
    end
    
    subgraph Tầng Xử lý Tác vụ Ngầm (Celery Workers)
        OCRWorker["👁️ Xử lý Nhận dạng Ảnh Đơn thuốc (OCR Worker)"]
        AlertWorker["⏰ Quét Bỏ lỡ Cữ & Bắn Cảnh báo Khẩn cấp"]
    end
    
    subgraph Cơ sở Dữ liệu & Dịch vụ Đám mây
        PostgresSystem[("🗄️ PostgreSQL 1: CSDL Hệ thống (system-db.sql)")]
        PostgresDrug[("💊 PostgreSQL 2: CSDL Danh mục Thuốc (drug-db.sql)")]
        FirebaseFCM["🔔 Firebase Cloud Messaging (FCM Push)"]
        GoogleGemini["🧠 Google Gemini API (Controlled RAG)"]
    end
    
    %% Kết nối tương tác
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

## 2. Đặc Tả Kỹ Thuật Các Thành Phần Hệ Thống (Component Specifications)

### 2.1. Bộ Điều phối Đồng bộ Ngoại tuyến (SyncEngine)
* **Trách nhiệm**: Xử lý các bản ghi nhật ký thay đổi (`sync_change_log`) từ SQLite cục bộ đẩy lên PostgreSQL trung tâm, thực hiện đồng bộ hai chiều và phân giải xung đột ở cấp độ trường dữ liệu (*field-level*).
* **Ranh giới hệ thống**: Giao tiếp trực tiếp với SQLite client qua API endpoint `/api/v1/sync/batch` và CSDL PostgreSQL Hệ thống.
* **Đầu vào (Inputs)**: Hàng đợi bản ghi `sync_change_log` kèm mốc thời gian ISO 8601 (`updated_at`), định danh thiết bị và chữ ký số.
* **Đầu ra (Outputs)**: Cập nhật thành công vào các bảng CSDL tương ứng trên PostgreSQL; trả về mã xác nhận đồng bộ (Sync Acknowledgment) và gói dữ liệu cập nhật mới nhất từ máy chủ cho client.
* **Xử lý xung đột (Conflict Resolution)**: Khi phát sinh xung đột dữ liệu giữa thiết bị và máy chủ, hệ thống ưu tiên bản ghi có mốc thời gian cập nhật mới hơn (`updated_at`), đồng thời hiển thị hộp thoại phân giải xung đột để người dùng trực tiếp đối chiếu và chủ động xác nhận giữ bản ghi cục bộ hay bản ghi trên máy chủ.

### 2.2. Dịch vụ Diễn đàn & Chat Tư vấn (ChatEngine)
* **Trách nhiệm**: Quản lý các phòng chat tư vấn trực tiếp 1-1 giữa Bệnh nhân và Bác sĩ qua giao thức WebSocket thời gian thực, lưu trữ tin nhắn và hỗ trợ render Thẻ Đơn thuốc (Shared Medical Card).
* **Ranh giới bảo mật**: Bác sĩ chỉ được đọc dữ liệu đơn thuốc đính kèm trực tiếp trong phòng chat; hệ thống chặn hoàn toàn mọi hành vi tự ý truy vấn hồ sơ bệnh án của bệnh nhân từ tài khoản bác sĩ.

### 2.3. Xử lý Nhận dạng Ảnh Đơn thuốc (OCRWorker)
* **Trách nhiệm**: Xử lý ảnh chụp đơn thuốc tải lên từ client, tiền xử lý hình ảnh (khử nhiễu, cân chỉnh góc nghiêng qua OpenCV) và bóc tách văn bản qua công nghệ OCR kết hợp đối soát mờ (Fuzzy Trigram Match) với Danh mục Dược tham chiếu (`Drug Database`).
* **Rào chắn an toàn (Human-in-the-loop Gate)**: Dữ liệu bóc tách được đóng gói thành JSON cấu trúc và trả về màn hình Xác minh (Verification Screen) trên Client; tuyệt đối không ghi nhận trực tiếp vào CSDL điều trị khi người dùng chưa kiểm duyệt và bấm Lưu.

### 2.4. Quét Bỏ lỡ Cữ & Cảnh báo Khẩn cấp (AlertWorker)
* **Trách nhiệm**: Tiến trình nền (Celery Beat) định kỳ mỗi 5 phút quét các bản ghi `intake_logs` có trạng thái `missed`.
* **Kích hoạt Caregiver Alert**: Khi phát hiện bệnh nhân hoặc người phụ thuộc ghi nhận **2 cữ bỏ lỡ liên tiếp** (của cùng 1 loại thuốc hoặc trong cùng 1 ngày), worker tạo tác vụ gửi thông báo đẩy khẩn cấp FCM đến toàn bộ Người chăm sóc (`Caregiver`) có liên kết, đồng thời ghi nhận mốc thời gian Cooldown 4 giờ chống spam.

---

## 3. Kiến Trúc Hoạt Động Ngoại Tuyến (Offline-First Architecture)

### 3.1. Nguyên lý vận hành
1. **Lưu trữ Cục bộ Độc lập**: Thiết bị di động của Bệnh nhân sở hữu một cơ sở dữ liệu SQLite độc lập ([local-sqlite.sql](file:///d:/AISC26/docs/local-sqlite.sql)). Toàn bộ danh mục tủ thuốc, lịch trình uống, nhật ký và đơn thuốc được lưu trữ trực tiếp trên máy.
2. **Ưu tiên Thao tác Cục bộ**: Mọi thao tác xem tủ thuốc, xem lịch nhắc và bấm xác nhận uống thuốc (`Taken`, `Taken Late`, `Skipped`) đều đọc và ghi tức thì vào SQLite dưới **100ms** mà không cần đợi phản hồi từ máy chủ.
3. **Báo thức Cục bộ Chính xác**: Đăng ký báo thức Exact Alarm trực tiếp trên hệ điều hành di động cho 7 ngày tiếp theo, đảm bảo chuông nhắc nhở kích hoạt đúng giờ kể cả khi mất kết nối mạng hoàn toàn.

### 3.2. Cơ chế Đồng bộ Hai chiều (Batch Sync Protocol)
Khi thiết bị phát hiện có kết nối mạng Internet trở lại, Sync Engine kích hoạt chu trình đồng bộ 3 bước:
1. **Bước 1 (Upstream Push)**: Đóng gói toàn bộ các bản ghi chưa đồng bộ (`is_synced = FALSE`) từ bảng `sync_change_log` cục bộ gửi lên máy chủ PostgreSQL.
2. **Bước 2 (Server Validation & Resolution)**: Máy chủ kiểm tra tính lũy đẳng (Idempotency) qua UUID và Timestamp, áp dụng bộ quy tắc nghiệp vụ an toàn để ghi nhận thay đổi.
3. **Bước 3 (Downstream Pull)**: Máy chủ trả về gói thay đổi mới nhất phát sinh từ các thiết bị khác trong gia đình kể từ mốc `last_sync_timestamp` để SQLite cập nhật cục bộ.
