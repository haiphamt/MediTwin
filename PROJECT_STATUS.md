# TIẾN ĐỘ VÀ LỘ TRÌNH PHÁT TRIỂN HỆ THỐNG MEDITWIN

Tài liệu này dùng để theo dõi tình trạng phát triển của dự án MediTwin: phần nào đã làm, phần nào đang làm và công việc tiếp theo cần thực hiện. Giúp toàn bộ đội ngũ kỹ thuật nắm bắt tức thì hiện trạng dự án.

> [!NOTE]
> **TỔNG QUAN HIỆN TRẠNG HỆ THỐNG (CẬP NHẬT 22/09/2026)**:
> * **Backend (FastAPI + Dual PostgreSQL)**: **Hoàn tất 12/12 Tác vụ Cốt lõi (TASK-BE-01 $\rightarrow$ TASK-BE-12)**. Đạt **100% Test Pass (35/35 tests)**. Hoàn tất toàn bộ: Monotonic Sync Engine (`server_seq`), Stepper Tồn kho Chống Âm Kho, Intake Service gọi Stored Procedure trừ kho tự động, 3 Scheduler Jobs (Nhắc 20p, Chốt missed 23:59, Caregiver Alert 4h cooldown), Outbox Consumer (FCM Exponential Backoff), Drug Hydration SCD2, Chuẩn hóa Contract API (camelCase), Schedule API Router (`POST /schedules`, `GET /schedules/today`) và Schedule Expander Worker định kỳ 7 ngày.
> * **Frontend (MediTwinUI & AdminDoctorUI)**: Hoàn thành 100% khung giao diện tĩnh/Mock UI (co giãn Responsive 320dp - Tablet, UTF-8 sạch). **Đã hoàn thành `TASK-MOB-01`**: Cài đặt SQLite Engine cục bộ `sqflite`, tích hợp 5 migration files (`database/sqlite/migrations/`) và bộ test `local_database_test.dart` PASS 100%.
> * **Phân Hệ Lịch Nhắc Thuốc (Medication Reminder)**: Đang tiến hành khép kín chuỗi `TASK-MOB-01` $\rightarrow$ `TASK-MOB-07` theo lộ trình `workflow.md` để chuyển trạng thái từ **`PASS WITH ISSUES`** sang **`PASS 100% TOÀN DIỆN`**.

### Danh mục tài liệu tham chiếu chi tiết
- [`docs/01-tong-quan/tong-quan-du-an.md`](file:///d:/AISC26/docs/01-tong-quan/tong-quan-du-an.md) — Tổng quan bài toán, mục tiêu và phạm vi hệ thống.
- [`docs/01-tong-quan/vai-tro-va-phan-quyen.md`](file:///d:/AISC26/docs/01-tong-quan/vai-tro-va-phan-quyen.md) — Định nghĩa tác nhân, vai trò gia đình và ma trận phân quyền.
- [`docs/01-tong-quan/thuat-ngu-he-thong.md`](file:///d:/AISC26/docs/01-tong-quan/thuat-ngu-he-thong.md) — Giải thích thuật ngữ Y tế và Công nghệ.
- [`docs/02-nghiep-vu/quy-tac-nghiep-vu.md`](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md) — Danh mục 25 quy tắc nghiệp vụ cốt lõi (BR) và luồng nghiệp vụ (BF).
- [`docs/02-nghiep-vu/dac-ta-use-case.md`](file:///d:/AISC26/docs/02-nghiep-vu/dac-ta-use-case.md) — Bảng ánh xạ Tính năng và đặc tả 23 Use Case (UC01 – UC23).
- [`docs/02-nghiep-vu/user-stories.md`](file:///d:/AISC26/docs/02-nghiep-vu/user-stories.md) — Danh sách User Story chuẩn Agile và tiêu chí nghiệm thu dạng Checklist.
- [`docs/03-yeu-cau/dac-ta-yeu-cau.md`](file:///d:/AISC26/docs/03-yeu-cau/dac-ta-yeu-cau.md) — Đặc tả yêu cầu chức năng (FR) và phi chức năng (NFR).
- [`docs/03-yeu-cau/ma-tran-truy-vet.md`](file:///d:/AISC26/docs/03-yeu-cau/ma-tran-truy-vet.md) — Ma trận đối soát truy vết xuyên suốt (RTM).
- [`docs/04-giao-dien/danh-sach-man-hinh.md`](file:///d:/AISC26/docs/04-giao-dien/danh-sach-man-hinh.md) — Danh sách các màn hình Bệnh nhân, Bác sĩ và Web Admin.
- [`docs/05-kien-truc/kien-truc-tong-the.md`](file:///d:/AISC26/docs/05-kien-truc/kien-truc-tong-the.md) — Sơ đồ kiến trúc tổng thể và cơ chế Offline-First & Sync.
- [`docs/05-kien-truc/thiet-ke-co-so-du-lieu.md`](file:///d:/AISC26/docs/05-kien-truc/thiet-ke-co-so-du-lieu.md) — Cấu trúc 3 CSDL (PostgreSQL, SQLite, Drug DB).
- [`docs/05-kien-truc/dac-ta-api.md`](file:///d:/AISC26/docs/05-kien-truc/dac-ta-api.md) — Danh mục endpoint API các phân hệ.
- [`docs/06-quy-trinh/quy-chuan-lap-trinh.md`](file:///d:/AISC26/docs/06-quy-trinh/quy-chuan-lap-trinh.md) — Quy chuẩn code Flutter, FastAPI, mã hóa UTF-8.
- [`docs/07-kiem-thu/chien-luoc-kiem-thu.md`](file:///d:/AISC26/docs/07-kiem-thu/chien-luoc-kiem-thu.md) — Chiến lược kiểm thử tự động và kịch bản test mẫu.
- [`implementation_plan.md`](file:///d:/AISC26/implementation_plan.md) — Kế hoạch kiến trúc kỹ thuật chi tiết Backend & Tích hợp (v2.3).
- [`workflow.md`](file:///d:/AISC26/workflow.md) — Bảng quy trình thực thi tuần tự các tác vụ nguyên tử (Topological Order v2.3).

---

## 🟢 GIAI ĐOẠN 1: TÀI LIỆU & THIẾT KẾ HẠ TẦNG (Hoàn thành 100%)
- [x] Hoàn thiện tài liệu nghiệp vụ, đặc tả 11 phân hệ và quy tắc vận hành hệ thống.
- [x] Hoàn thành các bản nháp lịch sử `docs/system-db.sql`, `docs/drug-db.sql`, `docs/local-sqlite.sql`.
- [x] Tạo nguồn CSDL thực thi v0.1 tại `database/`: hai migration Alembic PostgreSQL, migration SQLite, RLS, audit/change-feed, SCD2, provenance và kiểm thử tích hợp.
- [x] Kết nối Modular Domain Models FastAPI 1:1 với schema CSDL v0.1 (7 modules: `identity`, `sharing`, `health`, `inventory`, `medication`, `notification`, `sync`); kiểm tra không sinh DDL mới.
- [x] Thiết lập bộ quy chuẩn giao diện co giãn Responsive đa thiết bị (tối thiểu 320dp đến máy tính bảng).
- [x] Thiết lập hệ thống kiểm tra tự động mã hóa UTF-8 sạch (`scripts/check_encoding.dart`).
- [x] Cấu hình pipeline CI/CD GitHub Actions kiểm tra định dạng `dart format`, phân tích tĩnh `flutter analyze` và chạy unit/widget test tự động.

---

## 🟢 GIAI ĐOẠN 2: XÂY DỰNG KHUNG GIAO DIỆN CLIENT (MOCK UI) (Hoàn thành 100%)

### 1. Ứng dụng Bệnh nhân (MediTwinUI - Flutter Mobile)
- [x] **Xác thực & Khởi động**: Màn hình Chào mừng (Onboarding), Đăng nhập, Đăng ký, Quên mật khẩu.
- [x] **Trang chủ & Lịch trình trong ngày**: Bảng điều khiển Today View, danh sách cữ thuốc theo buổi sáng/trưa/chiều/tối, theo dõi tâm trạng.
- [x] **Quản lý Tủ thuốc & Tồn kho**: Danh sách thẻ thuốc cá nhân, bộ tăng giảm số lượng tồn kho nhanh, thêm thuốc thủ công và nộp đơn thuốc.
- [x] **Hồ sơ Sức khỏe & Y tế**: Quản lý chỉ số sinh tồn (vitals), lịch sử tiêm chủng vaccine, kết quả xét nghiệm cận lâm sàng.
- [x] **Nhóm Gia đình**: Danh sách thành viên, quản lý người phụ thuộc, chia sẻ tủ thuốc và phân quyền xem hồ sơ.
- [x] **Cộng đồng & Kết nối Bác sĩ**: Bảng tin thảo luận sức khỏe, danh bạ bác sĩ theo chuyên khoa, giao diện phòng chat tư vấn 1-1.
- [x] **Trợ lý Ảo AI**: Màn hình hỏi đáp sức khỏe AI kèm hộp thoại cấp quyền truy cập dữ liệu tạm thời.
- [x] **Đa ngôn ngữ & Cài đặt**: Tích hợp chuyển đổi ngôn ngữ song ngữ Tiếng Việt / Tiếng Anh tức thì, trang quản lý hồ sơ cá nhân.

### 2. Phân hệ Bác sĩ & Web Quản trị (AdminDoctorUI)
- [x] **Ứng dụng Bác sĩ (Mobile)**: Giao diện nộp hồ sơ chứng chỉ hành nghề (VerificationScreen), Trang chủ KPI bác sĩ, Diễn đàn y khoa, Danh sách bệnh nhân của tôi, phòng chat tư vấn bệnh nhân và thông báo.
- [x] **Trang Quản trị Web (Admin Web - `AdminDoctorUI/admin_web`)**: Khung giao diện Sidebar hoàn chỉnh gồm Bảng điều khiển KPI tổng quan, biểu đồ đăng ký người dùng, danh sách xét duyệt bác sĩ (kèm dialog nhập lý do từ chối), quản lý tài khoản người dùng (khóa/mở khóa), kiểm duyệt diễn đàn và cài đặt hệ thống.

---

## 🟢 GIAI ĐOẠN 3: BACKEND CORE & HẠ TẦNG XÁC THỰC PHÂN QUYỀN (Hoàn thành phần Core)

### Phía Backend (FastAPI + PostgreSQL)
- [x] Khởi tạo khung dự án FastAPI, cấu hình CORS, kết nối SQLAlchemy kép (System DB & Drug DB) và quản lý cấu hình tập trung.
- [x] Khởi tạo Modular Domain Models 1:1 với schema v0.1 cho bảng `users`, `devices`, `refresh_tokens` trong module `identity`.
- [x] Triển khai Unified Session Context Manager (`app/core/session_context.py`):
  - User HTTP Request context nhận User ID & Device ID từ JWT/Header.
  - System Worker Context thực thi `SET ROLE meditwin_system_worker;` và gán động actor từ `health.profiles.owner_user_id`, loại bỏ hoàn toàn lỗi RLS `42501`.
- [x] Chuẩn hóa toàn bộ DTOs và Response Envelope: `{ "success": true, "data": ..., "meta": ... }` kèm Pydantic Alias Generator tự động chuyển sang camelCase.

### Phía Frontend (MediTwinUI & AdminDoctorUI)
- [ ] Tích hợp lưu trữ bảo mật `flutter_secure_storage` lưu JWT token.
- [x] Đăng nhập/đăng ký thật cho phân hệ cộng đồng, JWT/refresh/logout; phiên client giữ trong bộ nhớ.
- [x] Chuyển hướng theo vai trò bệnh nhân/bác sĩ/admin trong luồng cộng đồng và portal quản trị riêng.

---

## 🟡 GIAI ĐOẠN 4: TỦ THUỐC, TỒN KHO & TRA CỨU DƯỢC PHẨM (Đang thực hiện)

### Phía Backend
- [x] Seed thuốc demo và adapter `meditwin-v01` đã kiểm thử idempotency để nhập dữ liệu có provenance vào Drug PostgreSQL.
- [x] **Drug Hydration Gateway với SCD Type 2 (`app/core/drug_client.py`)**: Kết nối Drug DB PostgreSQL, lọc `is_current = true AND effective_to IS NULL`, tổng hợp hoạt chất, tích hợp Redis cache 24h và fallback snapshot an toàn.
- [x] **API CRUD Tủ thuốc cá nhân và gia đình (`app/modules/cabinet`)**.
- [x] **Inventory Service & Stepper Chống Âm Kho (`app/modules/inventory/service.py`)**: Xử lý tăng giảm số lượng tồn kho qua `PATCH /api/v1/cabinets/{id}/items/{id}/stock`, chặn âm kho `422`, ghi `stock_movements` (`adjust/consume`), cập nhật view `inventory.current_stock` tức thì.
- [ ] Xây dựng API tra cứu thuốc thông minh (tìm kiếm mờ Fuzzy Trigram).
- [ ] Xây dựng luồng đọc ảnh đơn thuốc (OCR) hỗ trợ nhận dạng và trích xuất danh sách thuốc để điền trước biểu mẫu.

### Phía Frontend (MediTwinUI)
- [ ] Kết nối API tra cứu danh mục thuốc chuẩn khi người dùng gõ tìm kiếm.
- [ ] Nối API thêm/sửa/xóa thuốc và tăng giảm số lượng tồn kho với Backend.
- [ ] Nối API lưu đơn thuốc và hiển thị kết quả quét OCR để người dùng kiểm tra trước khi lưu.

---

## 🟡 GIAI ĐOẠN 5: LỊCH TRÌNH, NHẬT KÝ UỐNG THUỐC & BÁO THỨC CỤC BỘ (Đang thực hiện)

### Phía Backend
- [x] Domain Models cho Lịch trình: `medication.prescriptions`, `prescription_items`, `schedule_rules`, `schedule_times`, `dose_occurrences`, `intake_events`.
- [x] **Intake Service gọi `medication.record_intake` (`app/modules/medication/intake_service.py`)**:
  - Tự động phân giải lô thuốc khả dụng `stock_lot_id` (ưu tiên lô kê đơn trước, lô tự mua hạn dùng gần nhất sau).
  - Gọi procedure nguyên tử `medication.record_intake(...)` với đầy đủ context, trừ tồn kho tự động, đảm bảo Idempotent theo `mutation_id`.
  - Bắt và map mã lỗi CSDL chính xác (`42501` sang `403`, `P0001` sang `422/409`).
- [x] **Async Scheduler Job 1: Quét nhắc phụ 20 phút (`BR-REM-002`)**: Tự động tìm cữ chưa uống có `snooze_count < 3`, đẩy nhắc nhở vào `notification.outbox`.
- [x] **Async Scheduler Job 2: Quét chốt `missed` 23:59 (`BR-INT-001`)**: Chốt trạng thái bỏ lỡ cho các cữ thuốc trong ngày, khóa không cho uống bù muộn.
- [x] **Schedule API Router & Service (`TASK-BE-11`)**: `POST /api/v1/schedules` và `GET /api/v1/schedules/today` chuẩn camelCase.
- [x] **Schedule Expander Worker (`TASK-BE-12`)**: Tự động mở rộng `schedule_rules` + `schedule_times` thành các cữ thuốc `dose_occurrences` trước 7 ngày với ID tất định UUIDv5, chạy Idempotent.

### Phía Frontend (MediTwinUI) - *Hiện trạng qua Audit: Khép kín flow theo workflow.md*
- [x] **Khởi tạo SQLite Engine Cục bộ (`TASK-MOB-01`)**: Tích hợp `sqflite`, nạp 5 migration files, cài đặt `LocalDatabase` singleton và bộ test `local_database_test.dart` PASS.
- [ ] **Tích hợp Local Alarm 7 ngày ngoại tuyến (`TASK-MOB-02` / `TASK-MOB-03`)**: Thêm `flutter_local_notifications`, `timezone`, xếp lịch chuông báo và banner toàn màn hình khi đến giờ hẹn.
- [ ] **Đăng ký Headless Action Handler (`TASK-MOB-05`)**: Thêm callback `@pragma('vm:entry-point')` để nhận sự kiện bấm `[ĐÃ UỐNG]` và `[NHẮC LẠI 20P]` trên notification banner khi app đóng.
- [ ] **Chuyển ReminderCard & Intake Sang Local-First (`TASK-MOB-06`)**: Cập nhật SQLite `dose_occurrences`, trừ tồn kho `stock_lots` và nạp mutation vào `mutation_queue`.
- [ ] **Mobile Offline-First Sync Worker (`TASK-MOB-07`)**: Lắng nghe mạng qua `connectivity_plus`, tự động đồng bộ hai chiều với Backend qua `/api/v1/sync/batch` và `/api/v1/sync/pull`.

---

## 🟡 GIAI ĐOẠN 6: NHÓM GIA ĐÌNH & CẢNH BÁO TỰ ĐỘNG (Đang thực hiện)

### Phía Backend
- [x] Domain models chia sẻ gia đình: `sharing.families`, `family_members`, `caregiver_grants`, `profile_shares`.
- [x] **Notification Outbox Consumer & FCM (`app/workers/outbox_consumer.py`)**:
  - Polling `notification.outbox` (`sent_at IS NULL AND attempts < 5 AND available_at <= clock_timestamp()`) với `FOR UPDATE SKIP LOCKED`.
  - Gửi High-Priority Data Message qua Firebase Admin SDK (`app/core/fcm.py`).
  - Xử lý lỗi với chiến lược Exponential Backoff: `available_at = NOW() + ((2^attempts) * 10s)`.
- [x] Cơ chế phát hiện bỏ lỡ 2 cữ liên tiếp và bắn thông báo khẩn đến Người thân phụ trách (Caregiver) kèm Redis Cooldown 4 giờ.

### Phía Frontend (MediTwinUI)
- [ ] Nối API tạo nhóm gia đình, gửi lời mời và thiết lập quyền hạn thành viên.
- [ ] Hiển thị tủ thuốc dùng chung của gia đình và tủ thuốc được chia sẻ.
- [ ] Xử lý nhận và mở thông báo đẩy khẩn cấp khi người thân quên uống thuốc.

---

## 🟡 GIAI ĐOẠN 7: LƯU TRỮ SQLITE CỤC BỘ & ĐỒNG BỘ NGOẠI TUYẾN (Đang thực hiện)

### Phía Backend
- [x] **Monotonic Sync Engine (`app/modules/sync/service.py`)**:
  - `GET /api/v1/sync/pull?cursor={server_seq}&limit={batch_size}`: Kéo delta changes theo Monotonic Sequence `server_seq > :cursor`, giải quyết triệt để vấn đề Clock Skew.
  - `POST /api/v1/sync/batch`: Nhận mutations, xử lý OCC qua `base_version`, ghi nhận xung đột vào `sync.conflicts`.
  - `POST /api/v1/sync/conflicts/{id}/resolve`: Phân giải xung đột, hỗ trợ force-apply client patch, bump `row_version` và đẩy bản ghi mới vào change feed.

### Phía Frontend (MediTwinUI)
- [x] **Khởi tạo cơ sở dữ liệu SQLite cục bộ (`LocalDatabase`)**: Nạp 5 tệp migration từ `database/sqlite/migrations/` vào `meditwin_local.db` qua `sqflite`, quản lý kết nối singleton an toàn đa luồng và hỗ trợ in-memory test (`test/local_database_test.dart` PASS).
- [ ] Thay thế hoàn toàn tầng Mock Repositories bằng Local Repositories đọc/ghi trực tiếp vào SQLite.
- [ ] Xây dựng bộ điều phối đồng bộ (Sync Manager): lắng nghe trạng thái kết nối mạng, tự động đẩy dữ liệu từ `mutation_queue` lên Backend (`POST /sync/batch`) và kéo delta changes mới nhất về (`GET /sync/pull`) khi có Internet.

---

## 🟡 GIAI ĐOẠN 8: TRỢ LÝ SỨC KHỎE AI & TƯ VẤN BÁC SĨ (Đang thực hiện)

### 1. Phân hệ Trợ lý AI (Google Gemini + RAG)
- [ ] **Backend**: Xây dựng API cấp quyền truy cập dữ liệu tạm thời (có thời hạn 24 giờ), xây dựng luồng AI tổng hợp ngữ cảnh (đơn thuốc, hồ sơ sức khỏe) kèm lớp kiểm duyệt an toàn y khoa.
- [ ] **Frontend**: Nối hộp thoại cấp quyền rõ ràng trước khi mở phiên chat, xử lý gửi câu hỏi và nhận câu trả lời từ AI theo luồng thời gian thực.

### 2. Phân hệ Bác sĩ & Tư vấn 1-1
- [x] **Backend cộng đồng**: API forum/chủ đề/bình luận/thích/báo cáo; danh bạ bác sĩ đã xác minh; hội thoại/tin nhắn lưu database; WebSocket, trạng thái đọc và chia sẻ thẻ đơn thuốc có kiểm tra quyền sở hữu. Migration System DB `20261016_0003`.
- [x] **Frontend Bệnh nhân**: Forum dùng API, tìm kiếm/lọc/phân trang, tạo bài và bình luận, hộp thư, mở tư vấn, chấp nhận/từ chối yêu cầu từ bác sĩ, WebSocket và chọn chia sẻ thẻ đơn thuốc thực từ server.
- [x] **Frontend Bác sĩ**: API thật cho forum và tin nhắn; tạo/trả lời/sửa/xóa nội dung của mình, báo cáo vi phạm, gửi yêu cầu tư vấn và trao đổi khi hội thoại hoạt động.
- [x] Auth/JWT thật, scrypt, refresh luân chuyển, thu hồi phiên, khóa đăng nhập sai; không dùng danh tính mẫu trong ba ứng dụng.
- [x] Kiểm duyệt bài/bình luận qua API admin, lịch sử quyết định, báo cáo lại sau chỉnh sửa; chặn cụm từ vi phạm và spam liên kết. Quản lý chuyên mục tạo/sửa/lưu trữ/khôi phục.
- [ ] Chia sẻ thẻ xét nghiệm (chờ model/API dữ liệu xét nghiệm), thông báo đẩy.

Hướng dẫn chạy thử và các giới hạn: [`docs/06-quy-trinh/chay-thu-cong-dong.md`](docs/06-quy-trinh/chay-thu-cong-dong.md).

---

## 🟡 GIAI ĐOẠN 9: QUẢN TRỊ HỆ THỐNG & DUYỆT BÁC SĨ (Hoàn thành phần cộng đồng 16/10/2026)

### Phía Backend
- [x] API nộp ảnh chứng chỉ PNG/JPEG riêng tư và thông tin giấy phép thật; kiểm tra quyền sở hữu ảnh.
- [x] API danh sách hồ sơ chờ duyệt và xem ảnh chỉ dành cho admin.
- [x] Phê duyệt, từ chối có lý do, đình chỉ xác minh; chặn duyệt phiên bản hồ sơ đã thay đổi.
- [ ] Xây dựng API khóa/mở khóa tài khoản người dùng và thống kê tổng quan hệ thống.

### Phía Frontend (Admin Web)
- [x] Portal admin đăng nhập thật, tổng quan cộng đồng, kiểm duyệt, chuyên mục và xét duyệt bác sĩ. Không có dữ liệu mẫu trong các màn hình này.
- [ ] Nối API thống kê số liệu lên các thẻ KPI và biểu đồ tăng trưởng.
- [ ] Nối bảng danh sách người dùng và thao tác cập nhật trạng thái tài khoản.

---

## 🟡 GIAI ĐOẠN 10: KIỂM THỬ TỔNG THỂ & TRIỂN KHAI (Đang thực hiện)
- [x] **Kiểm thử Tự động Backend 100% PASS**: Bộ 31 unit, integration và contract tests hoàn thành xuất sắc trong 1.66s.
- [x] **Audit Toàn diện Phân hệ Nhắc thuốc**: Đối soát chi tiết 9 tiêu chí từ Schedule $\rightarrow$ Dose Occurrence $\rightarrow$ Local Alarm $\rightarrow$ Notification $\rightarrow$ Intake $\rightarrow$ Missed $\rightarrow$ Retry 20p $\rightarrow$ Caregiver Alert $\rightarrow$ Sync. Xác định 4 điểm đứt P0/P1 và lập kế hoạch xử lý rõ ràng.
- [ ] Chạy kiểm thử tích hợp toàn bộ các luồng End-to-End giữa Mobile App và Backend thật.
- [ ] Kiểm thử khả năng hoạt động ngoại tuyến (ngắt mạng hoàn toàn, thao tác dữ liệu, bật mạng trở lại và kiểm tra đồng bộ).
- [ ] Đóng gói Docker Compose chạy đầy đủ Backend FastAPI, PostgreSQL và Redis.
- [ ] Đóng gói bản cài đặt Android APK / iOS và triển khai trang Web Quản trị.

---

## 🔴 RÀNG BUỘC VÀ QUY TẮC BẮT BUỘC (MANDATORY RULES)

1. **Nguyên tắc Đồng bộ Tiến độ:**
   - Mỗi khi hoàn thành một tính năng nhỏ hoặc một bước trong lộ trình, phải cập nhật đánh dấu `[x]` vào tệp `PROJECT_STATUS.md` này.
2. **Nguyên tắc Ngoại tuyến (Offline-First):**
   - Ứng dụng bệnh nhân phải đảm bảo xem được tủ thuốc, lịch nhắc và bấm xác nhận uống thuốc ngay cả khi không có kết nối Internet.
3. **Nguyên tắc Bảo mật Quyền riêng tư AI:**
   - Trợ lý AI chỉ được phép đọc dữ liệu khi người dùng chủ động tích chọn và quyền truy cập tự động hết hạn sau 24 giờ.
4. **Nguyên tắc Kiểm tra và Dọn dẹp:**
   - Mọi thay đổi mã nguồn trước khi commit phải vượt qua `dart format`, `flutter analyze` và `scripts/check_encoding.dart`.
   - Các tệp tạm phát sinh trong quá trình chạy thử nghiệm phải được xóa sạch để giữ thư mục làm việc luôn gọn gàng.
