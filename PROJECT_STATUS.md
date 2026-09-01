# PROJECT STATUS - MEDITWIN

> **Bảng điều phối tiến độ trung tâm**  
> **Cập nhật lần cuối**: 2026-09-02  
> **Quy tắc**: Mỗi lần hoàn thành task phải cập nhật checklist và ghi vào mục `CHANGELOG`.

---

## 1. CURRENT STATUS (TRẠNG THÁI HIỆN TẠI)

* **Tài liệu Kỹ thuật (`docs/`)**: `DONE` — Đã hoàn thành 100% SSOT (Quy tắc nghiệp vụ, Use Cases, Functional Requirements, API Specs 11 phân hệ, 3 file SQL CSDL, Ma trận RTM).
* **Backend API (`backend/`)**: `IN PROGRESS` — Đã dựng khung FastAPI và module Tủ thuốc (`cabinet`). Chưa có Auth, Lịch trình, Đồng bộ, AI.
* **Patient App (`MediTwinUI`)**: `PARTIAL` — UI/UX các màn hình chính đã dựng xong, hiện chạy trên **Mock Repositories**, chưa nối SQLite & Backend.
* **Doctor & Admin Web (`AdminDoctorUI`)**: `PARTIAL` — Giao diện duyệt bác sĩ và quản trị đã dựng, chạy trên **In-memory state**, chưa nối Backend API.

---

## 2. CURRENT TASK (CÔNG VIỆC ĐANG LÀM)

* **Task hiện tại**: Triển khai Backend **Xác thực & Phân quyền** (`backend/app/modules/auth`) và kết nối CSDL PostgreSQL thực tế.
* **Mục tiêu**: Cung cấp JWT Bearer Token, API Đăng ký/Đăng nhập, và middleware `get_current_user` làm nền tảng cho toàn bộ các API phía sau.

---

## 3. MODULE STATUS (BẢNG TRẠNG THÁI PHÂN HỆ)

| Phân hệ / Tính năng | Backend API | Mobile / Web Client | CSDL & Local Storage | Trạng thái Tổng |
| :--- | :---: | :---: | :---: | :---: |
| **Tài liệu SSOT & Thiết kế CSDL** | `DONE` | `DONE` | `DONE` | `DONE` |
| **Xác thực & Phân quyền (Auth & RBAC)** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |
| **Quản lý Tủ thuốc & Tồn kho (Cabinet)** | `DONE` | `PARTIAL` (Mock) | `DONE` (Schema) | `IN PROGRESS` |
| **Lịch trình & Báo thức Ngoại tuyến** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |
| **Nhật ký Uống thuốc & Chuỗi Tuân thủ** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |
| **Chăm sóc Gia đình & Cảnh báo Người thân** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |
| **Đơn thuốc & Số hóa OCR** | `TODO` | `PARTIAL` (Mock UI) | `DONE` (Schema) | `TODO` |
| **Lưu trữ Cục bộ SQLite & Đồng bộ Sync** | `TODO` | `TODO` | `DONE` (Schema) | `TODO` |
| **Trợ lý AI Hướng dẫn Thuốc (RAG 24h)** | `TODO` | `PARTIAL` (Mock UI) | `DONE` (Schema) | `TODO` |
| **Tư vấn Bác sĩ & Diễn đàn Y tế** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |
| **Quản trị Web Admin & Xét duyệt Bác sĩ** | `TODO` | `PARTIAL` (Mock) | `DONE` (Schema) | `PARTIAL` |

---

## 4. CHECKLIST CHI TIẾT (DONE / DOING / TODO)

### ✅ DONE (ĐÃ HOÀN THÀNH)
- [x] **Tài liệu SSOT**: Hoàn thành toàn bộ `docs/` (Quy tắc nghiệp vụ, Use Cases, Functional Requirements, API Specs, Test Strategy).
- [x] **Lược đồ CSDL**: Hoàn thiện 3 file SQL (`system-db.sql`, `drug-db.sql`, `local-sqlite.sql`).
- [x] **Backend Core & Tủ thuốc**:
  - [x] Cấu hình FastAPI, CORS, kết nối SQLAlchemy (`backend/app/core`).
  - [x] CRUD Tủ thuốc & Stepper cập nhật tồn kho (`backend/app/modules/cabinet`).
- [x] **Giao diện Mẫu (Client UI Prototype)**:
  - [x] `MediTwinUI`: Màn hình Trang chủ Today View, Tủ thuốc, Form tạo lịch, Preview OCR, Chat AI, Hồ sơ sức khỏe (Mock Data).
  - [x] `AdminDoctorUI`: Màn hình Nộp CCHN, Chat tư vấn, Dialog duyệt bác sĩ (`reject_reason_dialog.dart`), Bảng quản lý người dùng (In-memory).
- [x] **Chuẩn hóa Đa ngôn ngữ (VI / EN) cho `MediTwinUI`**:
  - [x] Hệ thống `flutter_localizations` chuẩn với hơn 200 translation keys trong `.arb`.
  - [x] Language Switcher song ngữ trên màn hình Đăng nhập và Cài đặt, cập nhật ngay lập tức toàn app không cần restart.
  - [x] Loại bỏ 100% hardcoded strings trong toàn bộ các màn hình, dialog, bottom sheet, validation, error/empty states.
  - [x] Đảm bảo Responsive theo chuẩn `AGENTS.md`, 100% pass bộ test `responsive_layout_test.dart` từ 320dp đến 1440dp.
- [x] **Chuẩn mã hóa**: 100% UTF-8 không BOM, LF line endings, công cụ tự động `check_encoding.dart`.

### 🔄 DOING (ĐANG THỰC HIỆN)
- [/] **Xác thực & Quản lý Người dùng (Auth Module)**:
  - [ ] Lập trình models, schemas, service, router cho `backend/app/modules/auth`.
  - [ ] Tạo bảng `users`, `devices`, `refresh_tokens` trên PostgreSQL.
  - [ ] Middleware `get_current_user` xác thực JWT token.

### 🔲 TODO (CHƯA LÀM)

#### Backend Gateway (`backend/`)
- [ ] **Xác thực & Tài khoản**: `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh`.
- [ ] **Xác thực Bác sĩ**: `POST /verification/submit`, `GET /verification/status`, `POST /admin/verifications/{id}/review`.
- [ ] **Tra cứu Thuốc**: Ingest danh mục Drug DB, `GET /drugs/search` (Fuzzy Trigram).
- [ ] **Lịch trình & Nhật ký Uống thuốc**:
  - [ ] `POST /schedules`, `GET /schedules/today`.
  - [ ] `POST /intakes/confirm` (tự động trừ kho, tính Adherence & Streak).
  - [ ] `POST /intakes/compensate` (uống bù trong 48h).
- [ ] **Nhóm Gia đình & Người phụ thuộc**: `POST /family`, `POST /family/{id}/invitations`, `POST /family/{id}/dependents`.
- [ ] **Cảnh báo Người thân**: Background worker phát hiện 2 liều missed liên tiếp $\rightarrow$ Bắn FCM (Cooldown 4h).
- [ ] **Số hóa OCR**: `POST /ocr/upload` kết nối Celery worker + OpenCV/Tesseract.
- [ ] **Đồng bộ Ngoại tuyến (Sync)**: `POST /sync/push` (batch change_log), `GET /sync/pull?since={ts}`.
- [ ] **Trợ lý AI**: `POST /ai/consent` (token 24h), `POST /ai/query` (Google Gemini RAG + Guardrails).
- [ ] **Diễn đàn & Chat Realtime**: CRUD Topics/Posts/Comments, WebSocket Gateway `/chat/ws`.
- [ ] **Quản trị Web**: `PATCH /admin/users/{id}/status`, `GET /admin/verifications`.

#### Patient Mobile App (`MediTwinUI`)
- [ ] **Lưu trữ Cục bộ**: Tích hợp `sqflite_sqlcipher` theo `local-sqlite.sql` thay thế Mock Repositories.
- [ ] **Kết nối Auth**: Nối API Login/Register, lưu token vào `flutter_secure_storage`.
- [ ] **Báo thức Ngoại tuyến**: Đăng ký Exact Alarms cục bộ 7 ngày tới (`android_alarm_manager_plus`).
- [ ] **Cổng Cấp quyền AI**: Chặn gửi tin nếu chưa duyệt `AIConsentBottomSheet` (mặc định OFF, 24h).
- [ ] **Đồng bộ Sync**: Lắng nghe mạng, tự động đẩy `change_log` lên `/sync/push`.
- [ ] **Kết nối API Toàn bộ**: Thay thế các Mock Repository bằng Remote/Local Repository thật.

#### Doctor App & Admin Web (`AdminDoctorUI`)
- [ ] **Xác thực Bác sĩ**: Nối API nộp CCHN và kiểm tra trạng thái duyệt thật.
- [ ] **Kết nối Web Admin**: Nối API `/admin/verifications` và `/admin/users` vào `admin_web`.
- [ ] **Chat Realtime**: Tích hợp WebSocket client trao đổi tin nhắn và Thẻ Đơn thuốc.

---

## 5. BLOCKERS & DEPENDENCIES

### Dependencies cốt lõi
1. **Module Auth** là nền tảng tiên quyết: Các module Tủ thuốc, Lịch trình, Gia đình, AI, Chat đều cần `userID` từ JWT token.
2. **Lưu trữ SQLite cục bộ** trên `MediTwinUI` là nền tảng cho tính năng Ngoại tuyến (Offline-First) và Đồng bộ (Sync Engine).
3. **Lịch trình & Nhật ký Uống thuốc** phụ thuộc trực tiếp vào Thuốc trong tủ và Hồ sơ người phụ thuộc.

### Blockers hiện tại
* *Không có blocker kỹ thuật*: Toàn bộ tài liệu SSOT, lược đồ CSDL và hợp đồng API đã hoàn thiện đầy đủ.

---

## 6. NEXT ACTIONS (CÁC BƯỚC TIẾP THEO THEO THỨ TỰ ƯU TIÊN)

1. **[Ưu tiên 1] Lập trình Backend Module Xác thực (`backend/app/modules/auth`)**:
   - Viết User Model, băm mật khẩu (`bcrypt`), JWT Token Service, Router Register & Login.
   - Viết dependency `get_current_user` để bảo vệ các route.
   - *Dependency*: Bắt đầu được ngay.

2. **[Ưu tiên 2] Lập trình Backend Module Lịch trình & Nhật ký Uống thuốc (`backend/app/modules/schedule`)**:
   - Viết CRUD Lịch trình, API Today View, Xác nhận cữ thuốc (tự động trừ tồn kho và tính chuỗi Streak).
   - *Dependency*: Cần module Auth và Tủ thuốc.

3. **[Ưu tiên 3] Xây dựng Tầng SQLite Local Database trên `MediTwinUI`**:
   - Tạo SQLite Database Helper theo `local-sqlite.sql`, chuyển đổi Mock Repository sang SQLite cục bộ.
   - *Dependency*: Có thể làm song song độc lập với Backend.

4. **[Ưu tiên 4] Lập trình Backend Duyệt Bác sĩ & Nối API vào `AdminDoctorUI/admin_web`**:
   - API duyệt Bác sĩ kèm lý do từ chối bắt buộc, nối thẳng vào giao diện Web Admin.
   - *Dependency*: Cần module Auth.

---

## 7. CHANGELOG (LỊCH SỬ CẬP NHẬT TIẾN ĐỘ)

* **2026-09-02**:
  - Hoàn thành chuẩn hóa hệ thống đa ngôn ngữ song ngữ (Tiếng Việt / English) cho 100% giao diện `MediTwinUI`.
  - Tích hợp Language Switcher trên màn hình Đăng nhập và Profile Settings.
  - Vượt qua 100% kiểm thử tĩnh `flutter analyze` (0 warnings) và kiểm thử giao diện `flutter test` (27/27 passed).
  - Hoàn thành Refinement toàn bộ hệ thống tài liệu `docs/` (Đạt chuẩn SSOT 10/10).
  - Chuẩn hóa thời hạn AI Consent 24 giờ trên toàn bộ tài liệu và bổ sung bảng `ai_consents` vào CSDL.
  - Viết đầy đủ Hợp đồng API 11 phân hệ và Ma trận truy vết RTM khép kín 26 mục.
  - Khởi tạo và tinh gọn bảng điều phối tiến độ `PROJECT_STATUS.md` theo định dạng checklist tự nhiên, dễ theo dõi.
