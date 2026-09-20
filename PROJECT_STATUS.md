# TIẾN ĐỘ VÀ LỘ TRÌNH PHÁT TRIỂN HỆ THỐNG MEDITWIN

Tài liệu này dùng để theo dõi tình trạng phát triển của dự án MediTwin: phần nào đã làm, phần nào đang làm và công việc tiếp theo cần thực hiện.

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

---

## 🟡 GIAI ĐOẠN 1: TÀI LIỆU & THIẾT KẾ HẠ TẦNG
- [x] Hoàn thiện tài liệu nghiệp vụ, đặc tả 11 phân hệ và quy tắc vận hành hệ thống.
- [x] Hoàn thành các bản nháp lịch sử `docs/system-db.sql`, `docs/drug-db.sql`, `docs/local-sqlite.sql`.
- [x] Tạo nguồn CSDL thực thi v0.1 tại `database/`: hai migration Alembic PostgreSQL, migration SQLite, RLS, audit/change-feed, SCD2, provenance và kiểm thử tích hợp.
- [ ] Kết nối models/repositories FastAPI và Drift với schema v0.1; các file SQL trong `docs/` không còn là nguồn migration chính thức.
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

## 🟡 GIAI ĐOẠN 3: BACKEND CORE & XÁC THỰC PHÂN QUYỀN (Đang thực hiện)

### Phía Backend (FastAPI + PostgreSQL)
- [x] Khởi tạo khung dự án FastAPI, cấu hình CORS, kết nối SQLAlchemy và quản lý cấu hình tập trung.
- [x] Viết module CRUD Tủ thuốc cơ bản (`backend/app/modules/cabinet`).
- [/] **Phân hệ Xác thực & Phân quyền (Auth & RBAC)**:
  - [ ] Tạo bảng `users`, `devices`, `refresh_tokens` trong PostgreSQL.
  - [ ] Băm mật khẩu an toàn (`bcrypt`), xử lý đăng ký, đăng nhập và cấp phát JWT Access/Refresh Token.
  - [ ] Viết middleware dependency `get_current_user` kiểm tra token và phân quyền 3 nhóm: Bệnh nhân, Bác sĩ, Quản trị viên.
  - [ ] Viết API đổi mật khẩu và thu hồi phiên đăng nhập thiết bị.

### Phía Frontend (MediTwinUI & AdminDoctorUI)
- [ ] Tích hợp lưu trữ bảo mật `flutter_secure_storage` lưu JWT token.
- [ ] Chuyển đổi màn hình Đăng nhập/Đăng ký từ Mock sang gọi API Backend thật.
- [ ] Tự động chuyển hướng màn hình dựa trên vai trò người dùng (Bệnh nhân ➔ MediTwinUI Shell, Bác sĩ/Admin ➔ AdminDoctorUI Shell).

---

## ⚪ GIAI ĐOẠN 4: TỦ THUỐC, TRA CỨU & ĐƠN THUỐC (Chưa thực hiện)

### Phía Backend
- [x] Có seed thuốc demo và adapter `meditwin-v01` đã kiểm thử idempotency để nhập dữ liệu có provenance vào Drug PostgreSQL; dữ liệu thật vẫn chờ duyệt nguồn/license/evidence trước khi publish.
- [ ] Xây dựng API tra cứu thuốc thông minh (tìm kiếm mờ Fuzzy Trigram).
- [ ] Xây dựng API CRUD Tủ thuốc cá nhân và gia đình hoàn chỉnh (hỗ trợ thuốc chuẩn và thuốc tự nhập `IsCustomDrug`).
- [ ] Xây dựng API Quản lý Đơn thuốc và lưu danh mục thuốc kèm theo đơn.
- [ ] Xây dựng luồng đọc ảnh đơn thuốc (OCR) hỗ trợ nhận dạng và trích xuất danh sách thuốc để điền trước biểu mẫu.

### Phía Frontend (MediTwinUI)
- [ ] Kết nối API tra cứu danh mục thuốc chuẩn khi người dùng gõ tìm kiếm.
- [ ] Nối API thêm/sửa/xóa thuốc và tăng giảm số lượng tồn kho với Backend.
- [ ] Nối API lưu đơn thuốc và hiển thị kết quả quét OCR để người dùng kiểm tra trước khi lưu.

---

## ⚪ GIAI ĐOẠN 5: LỊCH TRÌNH, NHẬT KÝ UỐNG THUỐC & BÁO THỨC CỤC BỘ (Chưa thực hiện)

### Phía Backend
- [ ] Xây dựng API tạo lịch trình uống thuốc (theo buổi hoặc theo giờ cố định).
- [ ] Xây dựng API lấy danh sách cữ thuốc cần uống trong ngày (Today Schedule View).
- [ ] Xây dựng API Xác nhận uống thuốc (`/intakes/confirm`): tự động trừ số lượng trong tủ thuốc, tính toán tỷ lệ tuân thủ và cộng chuỗi ngày uống đúng giờ (Streak).
- [ ] Xây dựng API Uống bù thuốc trong khoảng thời gian cho phép (tối đa 48 giờ).

### Phía Frontend (MediTwinUI)
- [ ] Tích hợp dịch vụ Báo thức & Thông báo ngoại tuyến (`flutter_local_notifications` / Alarm Manager) lên lịch trước 7 ngày trên máy.
- [ ] Nối thao tác bấm "Đã uống" / "Bỏ qua" trên giao diện với xử lý cập nhật trạng thái và trừ kho.
- [ ] Hiển thị thông số chuỗi tuân thủ điều trị (Streak) trực quan trên bảng điều khiển.

---

## ⚪ GIAI ĐOẠN 6: NHÓM GIA ĐÌNH & CẢNH BÁO TỰ ĐỘNG (Chưa thực hiện)

### Phía Backend
- [ ] Xây dựng API Quản lý Nhóm gia đình: tạo nhóm, mời thành viên qua mã/số điện thoại, phân quyền đại diện cho Người phụ thuộc.
- [ ] Xây dựng API chia sẻ tủ thuốc cá nhân ở chế độ chỉ xem (VIEW_ONLY) giữa các thành viên.
- [ ] Xây dựng Background Worker tự động quét dữ liệu: phát hiện khi bệnh nhân bỏ lỡ 2 cữ thuốc liên tiếp để bắn thông báo khẩn (FCM Push Notification) đến người thân phụ trách, áp dụng thời gian chờ chống spam 4 giờ.

### Phía Frontend (MediTwinUI)
- [ ] Nối API tạo nhóm gia đình, gửi lời mời và thiết lập quyền hạn thành viên.
- [ ] Hiển thị tủ thuốc dùng chung của gia đình và tủ thuốc được chia sẻ.
- [ ] Xử lý nhận và mở thông báo đẩy khẩn cấp khi người thân quên uống thuốc.

---

## ⚪ GIAI ĐOẠN 7: LƯU TRỮ SQLITE CỤC BỘ & ĐỒNG BỘ NGOẠI TUYẾN (Chưa thực hiện)

### Phía Frontend (MediTwinUI)
- [ ] Khởi tạo cơ sở dữ liệu SQLite cục bộ trên thiết bị theo đúng lược đồ `local-sqlite.sql`.
- [ ] Thay thế hoàn toàn tầng Mock Repositories bằng Local Repositories đọc/ghi trực tiếp vào SQLite.
- [ ] Xây dựng bảng ghi nhật ký thay đổi (`sync_change_log`) ghi lại mọi thao tác thêm/sửa/xóa khi thiết bị ngoại tuyến (Offline).
- [ ] Xây dựng bộ điều phối đồng bộ (Sync Manager): lắng nghe trạng thái kết nối mạng, tự động đẩy dữ liệu cục bộ lên máy chủ và kéo dữ liệu mới nhất về khi có Internet.

### Phía Backend
- [ ] Xây dựng API nhận gói đồng bộ đẩy lên (`POST /sync/push`) xử lý hợp nhất dữ liệu và giải quyết xung đột theo mốc thời gian.
- [ ] Xây dựng API kéo dữ liệu cập nhật bằng cursor đơn điệu (`GET /sync/pull?after_server_seq={cursor}`), không dùng timestamp làm cursor.

---

## ⚪ GIAI ĐOẠN 8: TRỢ LÝ SỨC KHỎE AI & TƯ VẤN BÁC SĨ (Chưa thực hiện)

### 1. Phân hệ Trợ lý AI (Google Gemini + RAG)
- [ ] **Backend**: Xây dựng API cấp quyền truy cập dữ liệu tạm thời (có thời hạn 24 giờ), xây dựng luồng AI tổng hợp ngữ cảnh (đơn thuốc, hồ sơ sức khỏe) kèm lớp kiểm duyệt an toàn y khoa.
- [ ] **Frontend**: Nối hộp thoại cấp quyền rõ ràng trước khi mở phiên chat, xử lý gửi câu hỏi và nhận câu trả lời từ AI theo luồng thời gian thực.

### 2. Phân hệ Bác sĩ & Tư vấn 1-1
- [ ] **Backend**: Xây dựng luồng gửi yêu cầu kết nối bệnh nhân - bác sĩ, xây dựng cổng WebSocket phục vụ nhắn tin thời gian thực và đính kèm thẻ dữ liệu y tế.
- [ ] **Frontend Bệnh nhân**: Gửi yêu cầu tư vấn, chọn đính kèm thẻ đơn thuốc hoặc phiếu xét nghiệm vào cuộc trò chuyện.
- [ ] **Frontend Bác sĩ**: Nhận thông báo yêu cầu kết nối, chấp nhận/từ chối và trao đổi trực tiếp với bệnh nhân.

---

## ⚪ GIAI ĐOẠN 9: QUẢN TRỊ HỆ THỐNG & DUYỆT BÁC SĨ (Chưa thực hiện)

### Phía Backend
- [ ] Xây dựng API nộp hồ sơ chứng chỉ hành nghề của bác sĩ (tải ảnh chứng chỉ, giấy phép).
- [ ] Xây dựng API lấy danh sách hồ sơ chờ duyệt cho quản trị viên.
- [ ] Xây dựng API phê duyệt (cấp tích xanh) hoặc từ chối bác sĩ (bắt buộc nhập lý do từ chối rõ ràng).
- [ ] Xây dựng API khóa/mở khóa tài khoản người dùng và thống kê tổng quan hệ thống.

### Phía Frontend (Admin Web)
- [ ] Nối API danh sách xét duyệt bác sĩ, tích hợp gửi lý do từ chối qua hộp thoại.
- [ ] Nối API thống kê số liệu lên các thẻ KPI và biểu đồ tăng trưởng.
- [ ] Nối bảng danh sách người dùng và thao tác cập nhật trạng thái tài khoản.

---

## ⚪ GIAI ĐOẠN 10: KIỂM THỬ TỔNG THỂ & TRIỂN KHAI (Chưa thực hiện)
- [ ] Chạy kiểm thử tích hợp toàn bộ các luồng End-to-End giữa Mobile App và Backend.
- [ ] Kiểm thử khả năng hoạt động ngoại tuyến (ngắt mạng hoàn toàn, thao tác dữ liệu, bật mạng trở lại và kiểm tra đồng bộ).
- [ ] Đóng gói và chuẩn bị môi trường chạy Docker cho Backend FastAPI, PostgreSQL và Redis.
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
