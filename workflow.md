# HỆ THỐNG ĐIỀU PHỐI & QUY TRÌNH THỰC THI TOÀN DIỆN MEDITWIN (WORKFLOW SSOT v3.0)

> **Snapshot thực thi 15/10/2026:** [PROJECT_STATUS](PROJECT_STATUS.md) và
> [audit](reports/system-audit-2026-10-15.md) ghi tiến độ hiện tại. Nội dung kiến trúc,
> mục tiêu độ trễ và các bước triển khai bên dưới không đồng nghĩa đã nghiệm thu.

| Task | Code thực tế / trạng thái |
|---|---|
| MOB-01 | LocalDatabase và 5 migration: có, test pass |
| MOB-02/03/04 | NotificationService + LocalMedicineRepository.expandOccurrences: có trên Android; chưa đủ QA mọi nền tảng |
| MOB-05 | notificationActionBackground và handleResponse: có; chưa chạy lại ca native trong audit |
| MOB-06 | home_provider gọi LocalMedicineRepository.todayReminders/takeOccurrence; không có file local_home_repository.dart riêng |
| MOB-07 | core/notifications/mobile_sync_service.dart: có batch/pull tự gọi khi reconcile; chưa listener reconnect riêng/resolve conflict/multi-device đầy đủ |
| BE-01…12 | Core có implementation/test; các router prototype không mount khi ENABLE_LEGACY_API=false |
| TEST-01/02 | Unit/regression chạy lại; Android/FCM/PG runtime chỉ có bằng chứng ở báo cáo push trước đó |

Không tuyên bố PASS 100% toàn diện cho toàn hệ thống. Cần xử lý auth/scope AI,
conflict resolution, family UI→grant thật và các phân hệ còn mock trước nghiệm thu.
## Tài Liệu Duy Nhất Quản Trị Mục Tiêu, Kiến Trúc, Tiến Độ Dự Án & Quy Trình Thực Thi Tuần Tự

> [!IMPORTANT]
> **TÀI LIỆU NGUỒN CHÍNH DUY NHẤT (SINGLE SOURCE OF TRUTH - SSOT)**:
> Tài liệu này hợp nhất toàn bộ Định hướng Chiến lược, Đặc tả Kiến trúc, Báo cáo Tiến độ (Project Status) và Quy trình Thực thi Tuần tự (Topological Workflow) của hệ sinh thái **MediTwin**. Mọi thành viên đội ngũ kỹ thuật, quản lý dự án và hệ thống AI tự động bắt buộc phải đối soát, vận hành và cập nhật trực tiếp tại tệp này.

---

## 1. Định Hướng, Mục Tiêu & Phạm Vi Dự Án (Project Scope & Architecture)

### 1.1. Sứ mệnh Hệ thống
MediTwin là hệ sinh thái y tế số phân tán kết hợp AI và IoT di động, phục vụ quản trị phác đồ điều trị, đồng hành nhắc nhở dùng thuốc thông minh và kết nối an toàn giữa **Bệnh nhân (Patient)**, **Người chăm sóc (Caregiver/Family)** và **Bác sĩ (Doctor)**.

### 1.2. Ba Trụ Cột Công Nghệ Cốt Lõi
1. **Mobile Local-First & Offline-First Sync**:
   * Thiết bị di động của người dùng lưu trữ trực tiếp trên SQLite cục bộ (`sqflite`). Mọi thao tác xem tủ thuốc, xem lịch cữ và bấm "Đã uống" diễn ra ngoại tuyến với độ trễ < 50ms.
   * Đến giờ hẹn cữ thuốc, hệ thống phát chuông báo thức và Heads-up Banner ngoại tuyến 100% qua Local Alarm Manager (`BR-REM-001`), hoàn toàn không phụ thuộc vào kết nối mạng hay độ trễ của máy chủ.
   * Đồng bộ hai chiều (Bi-directional Sync) hoạt động ngầm: Kéo dữ liệu qua Monotonic Sequence Cursor `sync.change_feed.server_seq` (loại bỏ hoàn toàn lỗi Clock Skew / NTP Drift), đẩy dữ liệu qua `mutation_queue` kết hợp Optimistic Concurrency Control (`row_version`).
2. **Dual-Database Decoupling & SCD Type 2**:
   * **PostgreSQL System DB (Port 55432)**: 36 bảng chuẩn hóa schema v0.1 (`identity`, `sharing`, `health`, `medication`, `inventory`, `notification`, `sync`, `audit`), áp dụng Row-Level Security (RLS) và Unified Session Context (`SET LOCAL app.user_id` cho HTTP, `SET ROLE meditwin_system_worker` cho Background Workers).
   * **PostgreSQL Drug DB (Port 55433)**: CSDL dược điển tham chiếu, lưu trữ lịch sử hoạt chất và dạng bào chế theo SCD Type 2 (`is_current = true AND effective_to IS NULL`), tích hợp Redis Cache 24h và fallback snapshot an toàn.
3. **Đo lường Tuân thủ & Mạng lưới Cảnh báo Người thân**:
   * Tự động hóa chu trình vòng đời cữ thuốc: Đúng giờ $\rightarrow$ Nhắc phụ 20 phút $\times$ 3 lần (`BR-REM-002`) $\rightarrow$ Khóa cữ sau 23:59 Missed (`BR-INT-001`) $\rightarrow$ Cảnh báo khẩn cấp Caregiver khi bỏ lỡ 2 cữ liên tiếp kèm Redis Cooldown 4 giờ chống spam (`BR-ALT-001/002`).

### 1.3. Bốn Nguyên Tắc Bất Di Bất Dịch (Zero-Tolerance Guardrails)
1. **Zero DB Schema/DDL Changes**: Tuyệt đối không tự ý thêm/sửa/xóa bảng, đổi kiểu dữ liệu hay tạo migration mới trên System DB v0.1, Drug DB v0.1 và SQLite migrations hiện hữu (`database/sqlite/migrations/`).
2. **Mobile Local-First Nguyên Bản**: Không chuyển Mobile sang Direct CRUD gọi API mạng trực tiếp cho các thao tác cữ thuốc. Mọi thay đổi ghi SQLite trước, nạp vào `mutation_queue` để đồng bộ sau.
3. **Quy Trình Tuần Tự Tuyệt Đối (Topological Order)**: Thực hiện tuần tự từng tác vụ nguyên tử (Atomic Task) $\rightarrow$ Kiểm thử nghiệm thu $\rightarrow$ Đánh dấu hoàn thành $\rightarrow$ Mới chuyển sang tác vụ kế tiếp.
4. **Hợp Đồng API Chuẩn Mực**: Toàn bộ endpoint backend trả về envelope JSON `{ "success": true, "data": ..., "meta": ... }` với camelCase keys khớp 100% với tài liệu [docs/05-kien-truc/dac-ta-api.md](file:///d:/AISC26/docs/05-kien-truc/dac-ta-api.md).

---

## 2. Báo Cáo Tiến Độ Dự Án Tổng Thể (Project Status)

### 2.1. Tổng Quan Trạng Thái Phân Hệ

**Cập nhật kiểm chứng ngày 15/10/2026:** luồng tủ thuốc cá nhân đã dùng SQLite thật và đồng bộ API xác thực Firebase; nhắc cục bộ, FCM Android foreground/background và quyền nhận theo liên kết canonical đã được sửa và kiểm thử. Xem [báo cáo nghiệm thu](reports/notification-verification.md) và [hướng dẫn triển khai với team](docs/08-trien-khai-push-team.md) để biết kết quả, cấu hình và giới hạn. Giao diện Gia đình/kết nối vẫn là prototype; không xem trạng thái mock trên UI là quyền backend. Các thống kê 31/31 và trạng thái mock bên dưới là mốc lịch sử, không thay thế báo cáo nghiệm thu mới.
* **Backend Gateway (FastAPI + Dual PostgreSQL)**: **Hoàn tất 10/10 Tasks Cốt Lõi (TASK-BE-01 $\rightarrow$ TASK-BE-10)**. Đạt **100% Tests Pass (31/31 tests)**. Đã kiểm chứng toàn vẹn: Monotonic Sync Engine, Stepper Tồn kho Chống Âm Kho, Intake Stored Procedure trừ kho tự động, 3 Scheduler Workers, Outbox Consumer FCM Exponential Backoff, Drug Hydration SCD2 và Contract Tests.
* **Frontend Mobile (MediTwinUI - Flutter)**: Hoàn thành 100% khung giao diện tĩnh/Mock UI responsive (320dp – Tablet, UTF-8 sạch). Đang tiến hành kết nối SQLite cục bộ và Native Alarm để khép kín luồng thực tế.
* **Frontend Bác sĩ & Quản trị (AdminDoctorUI)**: Hoàn thành 100% UI Mobile bác sĩ và Web Admin Sidebar KPI.
* **Phân Hệ Lịch Nhắc Thuốc (Medication Reminder)**: Đạt trạng thái **`PASS WITH ISSUES`** qua đợt kiểm toán E2E. Backend đạt 100% nghiệp vụ; cần hoàn thiện 2 tasks Backend mở rộng cữ thuốc 7 ngày và 7 tasks Mobile Native Storage/Alarm để chuyển sang **`PASS 100% TOÀN DIỆN`**.

### 2.2. Chi Tiết Lộ Trình 10 Giai Đoạn (Milestones Tracking)

#### 🟢 GIAI ĐOẠN 1: TÀI LIỆU & THIẾT KẾ HẠ TẦNG (Hoàn thành 100%)
- [x] Hoàn thiện tài liệu nghiệp vụ, đặc tả 11 phân hệ, 25 quy tắc nghiệp vụ BR và 23 Use Cases.
- [x] Tạo nguồn CSDL thực thi v0.1 tại `database/`: 2 migration Alembic PostgreSQL, 5 migration SQLite, RLS, audit change-feed, SCD2.
- [x] Kết nối Modular Domain Models FastAPI 1:1 schema v0.1 (7 modules: `identity`, `sharing`, `health`, `inventory`, `medication`, `notification`, `sync`), không sinh DDL mới.
- [x] Thiết lập quy chuẩn giao diện co giãn Responsive đa thiết bị (tối thiểu 320dp đến tablet).
- [x] Thiết lập CI/CD GitHub Actions: `dart format`, `flutter analyze`, `check_encoding.dart` và test tự động.

#### 🟢 GIAI ĐOẠN 2: XÂY DỰNG KHUNG GIAO DIỆN CLIENT (MOCK UI) (Hoàn thành 100%)
- [x] **Ứng dụng Bệnh nhân (MediTwinUI)**: Hoàn thành Onboarding, Đăng nhập/Đăng ký, Today View, Quản lý Tủ thuốc & Tồn kho, Hồ sơ Sức khỏe & Vitals, Nhóm Gia đình, Cộng đồng & Bác sĩ, Trợ lý AI, Đa ngôn ngữ En/Vi.
- [x] **Ứng dụng Bác sĩ & Admin Web (AdminDoctorUI)**: Hoàn thành VerificationScreen, KPI Bác sĩ, Diễn đàn Y khoa, Danh sách bệnh nhân, Chat 1-1, Admin Web KPI dashboard, Duyệt bác sĩ, Quản lý người dùng.

#### 🟢 GIAI ĐOẠN 3: BACKEND CORE & HẠ TẦNG XÁC THỰC PHÂN QUYỀN (Hoàn thành phần Core)
- [x] Khởi tạo khung FastAPI, kết nối SQLAlchemy kép (System DB & Drug DB), cấu hình CORS tập trung.
- [x] Modular Domain Models cho bảng `users`, `devices`, `refresh_tokens` trong module `identity`.
- [x] Unified Session Context Manager (`session_context.py`): HTTP request context qua JWT và System Worker context (`SET ROLE meditwin_system_worker`, dynamic profile owner actor), loại bỏ triệt để lỗi RLS `42501`.
- [x] Pydantic Alias Generator tự động chuyển camelCase và chuẩn hóa response envelope `{ success, data, meta }`.
- [ ] Phía Mobile: Lưu trữ bảo mật JWT bằng `flutter_secure_storage` và nối API Đăng nhập thật.

#### 🟡 GIAI ĐOẠN 4: TỦ THUỐC, TỒN KHO & DƯỢC PHẨM (Đang thực hiện)
- [x] Seed dữ liệu thuốc mẫu có provenance và adapter `meditwin-v01` nạp vào Drug PostgreSQL.
- [x] Drug Hydration Gateway với SCD Type 2 (`drug_client.py`): Lọc `is_current = true`, tổng hợp hoạt chất, Redis Cache 24h và snapshot fallback.
- [x] CRUD Tủ thuốc cá nhân và gia đình (`app/modules/cabinet`).
- [x] Inventory Service & Stepper Chống Âm Kho (`inventory/service.py`): `PATCH /cabinets/{id}/items/{id}/stock`, chặn âm kho `422`, ghi `stock_movements` (`adjust/consume`), cập nhật view `current_stock` tức thì.
- [ ] API tra cứu thuốc thông minh (Fuzzy Trigram) và luồng OCR quét đơn thuốc.

#### 🟡 GIAI ĐOẠN 5: LỊCH TRÌNH, NHẬT KÝ UỐNG THUỐC & BÁO THỨC (Đang thực hiện - Trọng tâm)
- [x] Domain Models Lịch trình: `prescriptions`, `prescription_items`, `schedule_rules`, `schedule_times`, `dose_occurrences`, `intake_events`.
- [x] Intake Service gọi `medication.record_intake` (`intake_service.py`): Tự phân giải lô khả dụng (kê đơn trước, tự mua sau), gọi stored procedure nguyên tử, trừ kho tự động, Idempotent theo `mutation_id`.
- [x] Async Scheduler Job 1: Quét nhắc phụ 20 phút (`BR-REM-002`) cho cữ chưa uống `snooze_count < 3` đẩy vào `notification.outbox`.
- [x] Async Scheduler Job 2: Quét chốt missed lúc 23:59 (`BR-INT-001`) khóa cữ thuốc không cho uống bù muộn.
- [x] Async Scheduler Job 3: Quét 2 cữ missed liên tiếp (`BR-ALT-001/002`) + kiểm tra Redis Cooldown 4 giờ kích hoạt Caregiver Alert.
- [x] `TASK-BE-11`: API Router `POST /api/v1/schedules` và `GET /api/v1/schedules/today`.
- [x] `TASK-BE-12`: Worker `schedule_expander.py` sinh `dose_occurrences` 7 ngày tương lai.
- [ ] `TASK-MOB-01` $\rightarrow$ `TASK-MOB-07`: Khởi tạo SQLite cục bộ, cài đặt `flutter_local_notifications` + `android_alarm_manager_plus`, kích hoạt Heads-up banner và action buttons ngoài màn hình khóa.

#### 🟡 GIAI ĐOẠN 6: NHÓM GIA ĐÌNH & CẢNH BÁO TỰ ĐỘNG (Đang thực hiện)
- [x] Domain models chia sẻ gia đình: `families`, `family_members`, `caregiver_grants`, `profile_shares`.
- [x] Notification Outbox Consumer & FCM (`outbox_consumer.py`): Quét `notification.outbox` với `SKIP LOCKED`, gửi FCM High-Priority Data Message, retry lũy thừa 2 (`(2^attempts)*10s`).
- [x] Cơ chế phát hiện bỏ lỡ 2 cữ liên tiếp gửi thông báo khẩn cấp tới Caregiver với Redis Cooldown 4 giờ.
- [ ] Phía Frontend: Giao diện nhận và hiển thị thông báo đẩy khẩn cấp khi người thân quên uống thuốc.

#### 🟡 GIAI ĐOẠN 7: LƯU TRỮ SQLITE CỤC BỘ & ĐỒNG BỘ NGOẠI TUYẾN (Đang thực hiện)
- [x] Backend Monotonic Sync Engine (`sync/service.py`): `GET /sync/pull` theo cursor `server_seq > :cursor`, `POST /sync/batch` xử lý OCC qua `base_version` và ghi nhận `sync.conflicts`, `POST /sync/conflicts/{id}/resolve` phân giải xung đột.
- [x] Mobile Local SQLite (`sqflite`): Thực thi 5 migration files, lưu trữ `mutation_queue` và `sync_cursor`.
- [ ] Mobile Sync Worker: Lắng nghe mạng `connectivity_plus`, tự động đẩy mutations và kéo delta changes khi có Internet.

#### ⚪ GIAI ĐOẠN 8: TRỢ LÝ SỨC KHỎE AI & TƯ VẤN BÁC SĨ (Chưa thực hiện)
- [ ] Backend: API cấp quyền tạm thời 24h, luồng RAG Gemini tổng hợp hồ sơ sức khỏe và đơn thuốc kèm kiểm duyệt an toàn y khoa.
- [ ] Backend: Cổng WebSocket kết nối bệnh nhân - bác sĩ thời gian thực.
- [ ] Frontend: Hộp thoại cấp quyền dữ liệu AI và giao diện chat tư vấn bác sĩ đính kèm hồ sơ y tế.

#### ⚪ GIAI ĐOẠN 9: QUẢN TRỊ HỆ THỐNG & DUYỆT BÁC SĨ (Chưa thực hiện)
- [ ] Backend: API nộp chứng chỉ hành nghề, API xét duyệt bác sĩ (kèm lý do từ chối), API khóa/mở tài khoản người dùng.
- [ ] Admin Web: Nối API thống kê KPI, bảng duyệt hồ sơ bác sĩ và danh sách tài khoản người dùng.

#### 🟡 GIAI ĐOẠN 10: KIỂM THỬ TỔNG THỂ & TRIỂN KHAI (Đang thực hiện)
- [x] Bộ kiểm thử tự động Backend đạt 100% PASS (31/31 tests bao gồm Unit, Integration, Outbox, Scheduler và Contract Tests).
- [x] Kiểm toán Toàn vẹn Phân hệ Nhắc thuốc (E2E Reminder Audit): Xác định 4 điểm đứt P0/P1 và thiết lập kế hoạch khắc phục A–Z.
- [ ] `TASK-TEST-01`: Nghiệm thu runtime chuông báo thức và Heads-up Notification ngoài màn hình khóa trên thiết bị thật.
- [ ] `TASK-TEST-02`: Nghiệm thu runtime chuỗi 20m retry, chốt 23:59 missed và FCM Caregiver Alert.
- [ ] Đóng gói Docker Compose toàn diện (FastAPI, PostgreSQL System DB, PostgreSQL Drug DB, Redis).

---

## 3. Quy Trình Thực Thi Tuần Tự (Topological Order Roadmap A–Z)

### Bảng Điều Phối Tác Vụ Nguyên Tử (Atomic Tasks Master Table)

| Thứ tự | Mã Task | Tác Vụ Nguyên Tử (Atomic Task) | Phân Hệ | Trạng Thái | Tiêu Chí Nghiệm Thu (Verification Gate) |
| :---: | :---: | :--- | :---: | :---: | :--- |
| **1** | `TASK-BE-01` | Kiểm tra Môi trường Kép & Migration DB v0.1 | Backend | ✅ HOÀN THÀNH | Chạy `manage.py upgrade all && seed all`, 36 bảng System DB và Drug DB sẵn sàng (`test_task_01_environment.py`) |
| **2** | `TASK-BE-02` | Khởi tạo Modular Domain Models 1:1 Schema v0.1 | Backend | ✅ HOÀN THÀNH | 7 module ORM mapping chính xác 1:1 schema v0.1, không sinh DDL mới (`test_task_02_modular_models.py`) |
| **3** | `TASK-BE-03` | Unified Session Context Manager | Backend | ✅ HOÀN THÀNH | HTTP context nhận User/Device UUID; Worker scope dùng `SET ROLE meditwin_system_worker`, không dính RLS 42501 (`test_task_03_session_context.py`) |
| **4** | `TASK-BE-04` | Drug Hydration Gateway với SCD Type 2 | Backend | ✅ HOÀN THÀNH | Batch query lọc `is_current = true`, cache Redis 24h, fallback an toàn (`test_task_04_drug_hydration.py`) |
| **5** | `TASK-BE-05` | Inventory Service & Stepper Chống Âm Kho | Backend | ✅ HOÀN THÀNH | Chặn âm kho `422`, ghi `stock_movements`, view `current_stock` phản ánh tức thì (`test_task_05_inventory_service.py`) |
| **6** | `TASK-BE-06` | Intake Service gọi `medication.record_intake` | Backend | ✅ HOÀN THÀNH | Tự phân giải lô khả dụng, gọi SP trừ kho tự động, Idempotent theo `mutation_id` (`test_task_06_intake_service.py`) |
| **7** | `TASK-BE-07` | Notification Outbox Consumer & FCM | Backend | ✅ HOÀN THÀNH | Polling `notification.outbox` (SKIP LOCKED), gửi FCM, retry lũy thừa 2 (`(2^attempts)*10s`) (`test_task_07_outbox_consumer.py`) |
| **8** | `TASK-BE-08` | Async Scheduler Workers (3 Jobs) | Backend | ✅ HOÀN THÀNH | Job 1 nhắc 20p (`BR-REM-002`), Job 2 chốt 23:59 missed (`BR-INT-001`), Job 3 phát hiện 2 missed + Redis cooldown 4h Caregiver (`test_task_08_scheduler_jobs.py`) |
| **9** | `TASK-BE-09` | Monotonic Sync Engine & Conflict Resolution | Backend | ✅ HOÀN THÀNH | Pull theo `server_seq > :cursor`, Push OCC qua `base_version` $\rightarrow$ `sync.conflicts`, resolve endpoint (`test_task_09_sync_engine.py`) |
| **10** | `TASK-BE-10` | Chuẩn hóa API Contract (CamelCase) & E2E | Backend | ✅ HOÀN THÀNH | DTOs khớp 100% `dac-ta-api.md`, envelope `{success, data, meta}`, test E2E vượt qua (`test_api_contracts.py`) |
| **11** | `TASK-BE-11` | Xây dựng Schedule API Router & Service | Backend | ⏳ BƯỚC TIẾP | API `POST /api/v1/schedules` và `GET /api/v1/schedules/today` chuẩn camelCase, sinh cữ tức thì (`test_task_11_schedule_api.py`) |
| **12** | `TASK-BE-12` | Schedule Expander Worker (Sinh Cữ 7 Ngày) | Backend | ⏳ BƯỚC TIẾP | Worker quét `schedule_rules` active, sinh `dose_occurrences` 7 ngày với `ON CONFLICT DO NOTHING` (`test_task_12_schedule_expander.py`) |
| **13** | `TASK-MOB-01`| Khởi tạo SQLite Engine Cục bộ (`sqflite`) | Mobile | ⏳ BƯỚC TIẾP | Nạp và thực thi thành công 5 migration SQL (`database/sqlite/migrations/`), sẵn sàng bảng local (`local_database_test.dart`) |
| **14** | `TASK-MOB-02`| Native Notification & Alarm Service | Mobile | ⏳ BƯỚC TIẾP | Cài `flutter_local_notifications` + `android_alarm_manager_plus`, tạo channel báo thức và 2 nút action `[ĐÃ UỐNG]`, `[NHẮC LẠI 20P]` |
| **15** | `TASK-MOB-03`| Bộ Mở Rộng Cữ Thuốc Cục Bộ (Expander) | Mobile | ⏳ BƯỚC TIẾP | Khi tạo lịch, tự động sinh 14 cữ thuốc vào SQLite và xếp 14 native alarms cho 7 ngày tới (`BR-REM-001`) |
| **16** | `TASK-MOB-04`| Nối ScheduleCreateScreen với Local DB | Mobile | ⏳ BƯỚC TIẾP | Lưu lịch trực tiếp vào SQLite, kích hoạt báo thức ngoại tuyến và nạp 1 mutation vào `mutation_queue` |
| **17** | `TASK-MOB-05`| Headless Background Action Handler | Mobile | ⏳ BƯỚC TIẾP | Khai báo `@pragma('vm:entry-point')` trong `main.dart` xử lý bấm nút action khi app đóng |
| **18** | `TASK-MOB-06`| ReminderCard & Local Intake Confirmation | Mobile | ⏳ BƯỚC TIẾP | Bấm "Uống ngay" chuyển cữ `taken`, trừ kho cục bộ tức thì, hủy báo thức nhắc lại 20p và ghi outbox sync |
| **19** | `TASK-MOB-07`| Mobile Offline-First Sync Worker | Mobile | ⏳ BƯỚC TIẾP | Lắng nghe `connectivity_plus`, tự động đẩy `mutation_queue` lên `/sync/batch` và kéo delta bằng `/sync/pull` khi có mạng |
| **20** | `TASK-TEST-01`| Runtime Heads-up Alarm Test trên Thiết bị | Runtime | ⏳ BƯỚC TIẾP | Hẹn giờ +2 phút, khóa màn hình, ngắt mạng $\rightarrow$ Thiết bị rung, chuông báo reo, hiển thị banner và bấm `[ĐÃ UỐNG]` thành công |
| **21** | `TASK-TEST-02`| Nghiệm Thu Chuỗi 20m Retry, Missed & Alert | Runtime | ⏳ BƯỚC TIẾP | Xác nhận chu trình nhắc lại 20p (max 3 lần), chốt missed 23:59 (khóa cữ muộn) và FCM Caregiver Alert kèm 4h cooldown |

---

## 4. Chi Tiết Kỹ Thuật & Kế Hoạch Kiểm Thử Từng Task

### TASK-BE-01 $\rightarrow$ TASK-BE-10: Các Tác Vụ Backend Đã Hoàn Thành (Nghiệm Thu 100%)
* **TASK-BE-01**: Dual PostgreSQL containers (`system-db:55432`, `drug-db:55433`). Test: `backend/tests/test_task_01_environment.py` PASS.
* **TASK-BE-02**: Modular domain models 7 schemas không DDL. Test: `backend/tests/test_task_02_modular_models.py` PASS.
* **TASK-BE-03**: Unified session context (`SET LOCAL app.user_id` / `SET ROLE meditwin_system_worker`). Test: `backend/tests/test_task_03_session_context.py` PASS.
* **TASK-BE-04**: Drug Hydration Gateway SCD2 + Redis 24h. Test: `backend/tests/test_task_04_drug_hydration.py` PASS.
* **TASK-BE-05**: Stepper Tồn kho Chống Âm Kho (`422`, `stock_movements`). Test: `backend/tests/test_task_05_inventory_service.py` PASS.
* **TASK-BE-06**: Intake Service gọi `medication.record_intake` stored procedure trừ kho tự động. Test: `backend/tests/test_task_06_intake_service.py` PASS.
* **TASK-BE-07**: Notification Outbox Consumer + FCM exponential backoff. Test: `backend/tests/test_task_07_outbox_consumer.py` PASS.
* **TASK-BE-08**: 3 Scheduler Jobs (Nhắc 20p `BR-REM-002`, Chốt 23:59 Missed `BR-INT-001`, Caregiver 4h cooldown `BR-ALT-001/002`). Test: `backend/tests/test_task_08_scheduler_jobs.py` PASS.
* **TASK-BE-09**: Monotonic Sync Engine (`server_seq > :cursor`, OCC `base_version`, Conflict Resolve). Test: `backend/tests/test_task_09_sync_engine.py` PASS.
* **TASK-BE-10**: Contract Tests API CamelCase & Response Envelope `{success, data, meta}`. Test: `backend/tests/test_api_contracts.py` & `test_e2e_flow.py` PASS.

---

### TASK-BE-11: Xây dựng Schedule API Router & Service
* **Mục tiêu**: Cung cấp API `POST /api/v1/schedules` và `GET /api/v1/schedules/today` theo chuẩn `dac-ta-api.md`.
* **File liên quan**:
  * Tạo [backend/app/modules/medication/schedule_service.py](file:///d:/AISC26/backend/app/modules/medication/schedule_service.py)
  * Sửa [backend/app/modules/medication/router.py](file:///d:/AISC26/backend/app/modules/medication/router.py)
* **Dependency**: `TASK-BE-02`, `TASK-BE-03`.
* **Cách triển khai**:
  1. `schedule_service.py`: Chèn bản ghi vào `medication.schedule_rules` và `schedule_times`.
  2. Tự động sinh ngay các cữ thuốc trong ngày và 7 ngày tới qua `expand_occurrences_for_rule(rule_id, days=7)`.
  3. `GET /api/v1/schedules/today`: Đọc từ `dose_occurrences` kết hợp `drug_client.py` trả về Today View chuẩn camelCase.
* **Nghiệm thu**: Viết `backend/tests/test_task_11_schedule_api.py`. Gọi API tạo lịch $\rightarrow$ nhận `201 Created` và các cữ thuốc xuất hiện trong Today View.

---

### TASK-BE-12: Xây dựng Schedule Expander Worker định kỳ
* **Mục tiêu**: Worker chạy nền tự động quét và duy trì đủ cữ thuốc cho 7 ngày tới cho mọi profile đang hoạt động (`BR-REM-001`).
* **File liên quan**:
  * Tạo [backend/app/workers/schedule_expander.py](file:///d:/AISC26/backend/app/workers/schedule_expander.py)
* **Dependency**: `TASK-BE-11`.
* **Cách triển khai**:
  1. Quét các `schedule_rules` active trong khoảng ngày hiệu lực.
  2. Tính toán các mốc `scheduled_for` cho 7 ngày kế tiếp.
  3. Ghi vào `medication.dose_occurrences` với `ON CONFLICT (schedule_id, scheduled_for) DO NOTHING` để đảm bảo Idempotent.
* **Nghiệm thu**: Viết `backend/tests/test_task_12_schedule_expander.py`. Chạy worker nhiều lần liên tiếp không làm trùng lặp cữ thuốc.

---

### TASK-MOB-01: Khởi tạo SQLite Engine Cục bộ (`sqflite`)
* **Mục tiêu**: Cài đặt CSDL SQLite cục bộ trên thiết bị di động, tự động nạp 5 file migration SQL có sẵn tại `database/sqlite/migrations/`.
* **File liên quan**:
  * Sửa [MediTwinUI/pubspec.yaml](file:///d:/AISC26/MediTwinUI/pubspec.yaml): Thêm `sqflite: ^2.4.1`, `path: ^1.9.0`.
  * Tạo `MediTwinUI/lib/core/database/local_database.dart`
* **Dependency**: Không.
* **Cách triển khai**:
  1. Chạy `flutter pub get`.
  2. Quản lý kết nối `meditwin_local.db`.
  3. Trong `onCreate`, đọc và thực thi lần lượt `001_initial.sql`, `002_core_outbox.sql`, `003_event_invariants.sql`, `005_stock_source.sql`.
* **Nghiệm thu**: Viết `MediTwinUI/test/local_database_test.dart` kiểm tra các bảng `schedule_rules`, `dose_occurrences`, `intake_events`, `mutation_queue` được tạo thành công.

---

### TASK-MOB-02: Thiết lập Native Notification & Alarm Service
* **Mục tiêu**: Cài đặt dịch vụ báo thức ngoại tuyến và thông báo Heads-up màn hình khóa kèm Action Buttons theo `BR-REM-001`.
* **File liên quan**:
  * Sửa [MediTwinUI/pubspec.yaml](file:///d:/AISC26/MediTwinUI/pubspec.yaml): Thêm `flutter_local_notifications: ^18.0.1`, `android_alarm_manager_plus: ^4.0.7`, `timezone: ^0.10.0`.
  * Sửa [MediTwinUI/android/app/src/main/AndroidManifest.xml](file:///d:/AISC26/MediTwinUI/android/app/src/main/AndroidManifest.xml): Cấp quyền `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`.
  * Tạo `MediTwinUI/lib/core/services/notification_service.dart`.
* **Dependency**: `TASK-MOB-01`.
* **Cách triển khai**:
  1. Khởi tạo Notification Channel `medication_reminders` với `Importance.max`, `Priority.high`, âm chuông báo thức và cờ `fullScreenIntent: true`.
  2. Cấu hình 2 Action Buttons: `ACTION_TAKE` ("ĐÃ UỐNG") và `ACTION_SNOOZE` ("NHẮC LẠI 20P").
* **Nghiệm thu**: Kích hoạt thông báo tức thì trên thiết bị, kiểm tra banner xuất hiện với đầy đủ âm chuông và 2 nút action.

---

### TASK-MOB-03: Bộ Mở Rộng Cữ Thuốc Cục Bộ (Local Occurrence Generator)
* **Mục tiêu**: Tự động sinh `dose_occurrences` cục bộ trên SQLite cho 7 ngày tới và đăng ký báo thức với `NotificationService`.
* **File liên quan**:
  * Tạo `MediTwinUI/lib/features/medicine/domain/services/local_schedule_expander.dart`.
* **Dependency**: `TASK-MOB-01`, `TASK-MOB-02`.
* **Cách triển khai**:
  1. Đọc quy tắc lịch trình và các khung giờ uống.
  2. Tạo các bản ghi `dose_occurrences` vào SQLite (`scheduled_for`, `status: 'scheduled'`).
  3. Lặp qua các cữ thuốc trong 7 ngày tới $\rightarrow$ gọi `NotificationService.scheduleDoseNotification` đặt giờ chuông báo thức.
* **Nghiệm thu**: Unit test tạo 1 lịch (2 cữ/ngày) sinh chính xác 14 bản ghi trong SQLite và 14 native alarms.

---

### TASK-MOB-04: Nối Màn Hình ScheduleCreateScreen với Local DB & Alarm
* **Mục tiêu**: Chuyển đổi hàm `_saveSchedule()` sang lưu trực tiếp vào Local SQLite và kích hoạt native alarm ngoại tuyến.
* **File liên quan**:
  * Sửa [MediTwinUI/lib/features/medicine/presentation/screens/schedule_create_screen.dart](file:///d:/AISC26/MediTwinUI/lib/features/medicine/presentation/screens/schedule_create_screen.dart)
  * Tạo `MediTwinUI/lib/features/medicine/data/repositories/local_schedule_repository.dart`
* **Dependency**: `TASK-MOB-03`.
* **Cách triển khai**:
  1. Lưu `schedule_rules` và `schedule_times` vào SQLite.
  2. Gọi `LocalScheduleExpander` sinh 7 ngày cữ thuốc và xếp lịch chuông báo thức.
  3. Nạp mutation `CREATE_SCHEDULE` vào bảng `mutation_queue` trên SQLite (để sync khi có mạng).
  4. Làm mới `homeRemindersProvider` từ SQLite để Today View hiển thị cữ mới tức thì.
* **Nghiệm thu**: Mở màn hình tạo lịch $\rightarrow$ lưu thành công khi tắt mạng $\rightarrow$ Today View hiển thị đủ cữ thuốc mới.

---

### TASK-MOB-05: Headless Background Action Handler (@pragma)
* **Mục tiêu**: Xử lý sự kiện khi người dùng bấm trực tiếp `[ĐÃ UỐNG]` hoặc `[NHẮC LẠI 20P]` trên notification banner khi app ở background hoặc đã đóng.
* **File liên quan**:
  * Sửa [MediTwinUI/lib/main.dart](file:///d:/AISC26/MediTwinUI/lib/main.dart): Thêm callback `@pragma('vm:entry-point') void notificationTapBackground(NotificationResponse response)`.
  * Sửa `MediTwinUI/lib/core/services/notification_service.dart`.
* **Dependency**: `TASK-MOB-02`.
* **Cách triển khai**:
  1. Trong `notificationTapBackground`:
     * Khi bấm `ACTION_TAKE`: Cập nhật SQLite `dose_occurrences.status = 'taken'`, ghi `intake_events`, hủy chuông nhắc lại 20p và nạp mutation `RECORD_INTAKE` vào `mutation_queue`.
     * Khi bấm `ACTION_SNOOZE`: Tăng `snooze_count` và xếp lịch chuông báo nhắc lại sau 20 phút.
* **Nghiệm thu**: Thao tác bấm nút trên notification banner ngoài màn hình khóa ghi nhận cữ `taken` vào SQLite mà không cần mở ứng dụng.

---

### TASK-MOB-06: Chuyển Đổi ReminderCard & Intake Sang Local-First
* **Mục tiêu**: Bấm "Uống ngay" trên `ReminderCard` cập nhật SQLite, trừ tồn kho cục bộ và xếp hàng đồng bộ.
* **File liên quan**:
  * Tạo `MediTwinUI/lib/features/home/data/repositories/local_home_repository.dart`
  * Sửa [MediTwinUI/lib/features/home/presentation/providers/home_provider.dart](file:///d:/AISC26/MediTwinUI/lib/features/home/presentation/providers/home_provider.dart)
  * Sửa [MediTwinUI/lib/features/home/presentation/widgets/reminder_card.dart](file:///d:/AISC26/MediTwinUI/lib/features/home/presentation/widgets/reminder_card.dart)
* **Dependency**: `TASK-MOB-01`, `TASK-MOB-05`.
* **Cách triển khai**:
  1. `LocalHomeRepository`: Thay thế `MockHomeRepositoryImpl`, đọc Today View từ SQLite.
  2. Khi bấm "Uống ngay":
     * Cập nhật `dose_occurrences.status = 'taken'`.
     * Ghi bản ghi `intake_events`.
     * Trừ tồn kho trong `stock_lots` tương ứng (`BR-MED-002`).
     * Hủy chuông nhắc lại 20p nếu đang chờ.
     * Nạp mutation `RECORD_INTAKE` vào `mutation_queue` với UUIDv4.
* **Nghiệm thu**: Thao tác bấm "Uống ngay" cập nhật trạng thái xanh tức thì (< 50ms) ngay cả khi ngắt toàn bộ kết nối mạng.

---

### TASK-MOB-07: Mobile Offline-First Sync Worker
* **Mục tiêu**: Tự động đồng bộ hai chiều giữa SQLite di động và Backend Gateway khi có kết nối mạng (`connectivity_plus`).
* **File liên quan**:
  * Tạo `MediTwinUI/lib/core/sync/sync_service.dart`.
* **Dependency**: `TASK-MOB-06`, `TASK-BE-09`.
* **Cách triển khai**:
  1. Lắng nghe sự kiện `Connectivity().onConnectivityChanged`.
  2. Khi chuyển sang `online`:
     * Đọc các bản ghi trong `mutation_queue` gửi lên `POST /api/v1/sync/batch`.
     * Xóa các mutations đã được xác nhận thành công.
     * Lấy cursor `sync_cursor.server_seq`, gọi `GET /api/v1/sync/pull?cursor={server_seq}` để kéo delta changes về áp dụng vào SQLite.
* **Nghiệm thu**: Uống thuốc ngoại tuyến $\rightarrow$ bật mạng $\rightarrow$ Backend nhận đúng `intake_events` với `mutation_id` trùng khớp.

---

### TASK-TEST-01: Kiểm Thử Runtime Chuông Báo & Heads-up Notification Thực Tế
* **Mục tiêu**: Nghiệm thu thực tế chuông báo và banner ngoài màn hình khóa trên thiết bị di động thật / Android Emulator API 33+.
* **Kịch bản kiểm thử**:
  1. Đặt lịch thuốc có giờ hẹn cách thời điểm hiện tại **+2 phút**.
  2. Khóa màn hình thiết bị, ngắt toàn bộ Wi-Fi và 4G (chế độ máy bay).
  3. Chờ 2 phút đến đúng giờ hẹn.
  * **Expected**: Thiết bị rung mạnh, phát chuông báo thức, màn hình bật sáng hiển thị Heads-up Banner với thông tin thuốc và 2 nút `[ĐÃ UỐNG]`, `[NHẮC LẠI 20P]`.
  * **Actual Check**: Ghi nhận âm thanh, trạng thái màn hình và notification bar.
  4. Bấm nút `[ĐÃ UỐNG]` ngay trên notification banner khi màn hình đang khóa.
  * **Expected**: Chuông tắt, banner đóng, mở app thấy cữ thuốc đã đổi sang màu xanh "Đã uống".
* **Điều kiện PASS**: Chuông reo ngoại tuyến đúng giờ và nút thao tác nhanh ngoài màn hình khóa hoạt động hoàn hảo.

---

### TASK-TEST-02: Nghiệm Thu Chuỗi 20m Retry, Missed 23:59 & Caregiver Alert
* **Mục tiêu**: Nghiệm thu đầy đủ 3 nhánh rẽ nghiệp vụ cốt lõi theo business rules.
* **Kịch bản kiểm thử**:
  1. **Nhánh Nhắc lại 20 phút (`BR-REM-002`)**: Đến giờ hẹn không bấm xác nhận $\rightarrow$ Sau 20 phút reo chuông nhắc lần 2 $\rightarrow$ Sau 40 phút reo lần 3 $\rightarrow$ Sau 60 phút reo lần 4 (tổng cộng 3 lần nhắc lại) $\rightarrow$ Dừng nhắc.
  2. **Nhánh Missed 23:59 (`BR-INT-001`)**: Quá 23:59 cữ chưa uống tự động chốt trạng thái `Missed` $\rightarrow$ Thao tác bấm "Uống ngay" bị khóa, yêu cầu điều chỉnh tồn kho qua Stepper nếu quên bấm.
  3. **Nhánh Caregiver Alert (`BR-ALT-001/002`)**: Cố tình để bỏ lỡ 2 cữ liên tiếp $\rightarrow$ Backend phát hiện $\rightarrow$ Bắn FCM khẩn cấp tới thiết bị Người chăm sóc $\rightarrow$ Áp dụng Redis Cooldown 4 giờ chống spam.
* **Điều kiện PASS**: Cả 3 nhánh rẽ nghiệp vụ đều chạy đúng quy chuẩn.

---

## 5. Tiêu Chí Nghiệm Thu Toàn Bộ Phân Hệ (Definition of Done)
1. **Flow Khép Kín 100%**: Tạo lịch $\rightarrow$ Sinh cữ 7 ngày $\rightarrow$ Báo thức reo đúng giờ ngoại tuyến $\rightarrow$ Bấm "Đã uống" cập nhật SQLite & trừ kho $\rightarrow$ Đồng bộ lên Backend khi có mạng.
2. **Khắc Phục Hoàn Toàn 4 Điểm Đứt**:
   * Breakpoint 1 (P0): Đã có chuông báo và Heads-up Banner thực tế trên thiết bị.
   * Breakpoint 2 (P0): Đã có cữ thuốc 7 ngày tự động sinh từ Backend (`TASK-BE-12`) lẫn Mobile (`TASK-MOB-03`).
   * Breakpoint 3 (P1): Đã có Headless Background Handler `@pragma('vm:entry-point')` xử lý action buttons khi app đóng.
   * Breakpoint 4 (P1): Nút "Uống ngay" gắn kết hoàn toàn với Local SQLite và hàng đợi đồng bộ Sync.
3. **Phân Hệ Chuyển Trạng Thái**: Toàn bộ phân hệ Lịch Nhắc Thuốc chuyển chính thức từ **`PASS WITH ISSUES`** sang **`PASS 100% TOÀN DIỆN`**.
