# Functional Requirements (Yêu cầu Chức năng) - MediTwin

> [!NOTE]
> Tài liệu này chuẩn hóa toàn bộ các Yêu cầu Chức năng (Functional Requirements - FR) cho từng thành phần ứng dụng của nền tảng MediTwin, bảo đảm tính kiểm thử được ($100\%$ Testable) và đối soát trực tiếp về các Quy tắc Nghiệp vụ (Business Rules).

---

## 1. Patient Mobile App (`MediTwinUI`)

### FR-PAT-001: Đăng ký Thuốc Tự nhập (Register Custom Drug)
* **Description**: Cho phép người dùng đăng ký thủ công một loại thuốc với các trường tự nhập (tên, hàm lượng, ghi chú, đơn vị tính) khi không tìm thấy trong Danh mục Dược tham chiếu.
* **Source BR**: [BR-MED-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-001-khoi-tao-thuoc-tu-danh-muc-vs-thuoc-tu-nhap-drug-catalog-vs-custom-drug)
* **Preconditions**: Người dùng đang ở màn hình Thêm thuốc và tìm kiếm trả về 0 kết quả từ catalog.
* **Testable Criteria**: Nhập "Thuốc đau đầu thảo dược" và bấm lưu $\rightarrow$ Tạo thành công bản ghi trong SQLite với `IsCustomDrug = TRUE`.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-002: Nút bấm Tồn kho & Tự động Trừ lùi (Stock Stepper & Auto-Deduction)
* **Description**: Hiển thị widget nút bấm nhanh `[-] Quantity [+]` trên thẻ thuốc để điều chỉnh tồn kho, đồng thời tự động trừ tồn kho khi xác nhận uống thuốc.
* **Source BR**: [BR-MED-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-002-quan-ly-ton-kho--tu-dong-tru-lui-khi-uong-thuoc-stock-auto-deduction)
* **Preconditions**: Danh sách tủ thuốc được hiển thị hoặc người dùng bấm xác nhận uống thuốc.
* **Testable Criteria**: Bấm `+` hoặc xác nhận cữ uống $\rightarrow$ Số lượng tồn kho được cập nhật tức thì trong CSDL cục bộ dưới 100ms.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-003: Cổng Cấp quyền Trợ lý AI theo Phiên 24h (AI Consent Gate 24h)
* **Description**: Trước khi gửi câu hỏi đầu tiên tới Trợ lý AI trong phiên mới, hiển thị Bottom Sheet yêu cầu cấp quyền dữ liệu tạm thời (Tủ thuốc, Đơn thuốc) với mặc định là TẮT, hiệu lực chính xác trong 24 giờ.
* **Source BR**: [BR-AI-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-001-cap-quyen-tam-thoi-theo-phien-24-gio-ai-session-consent-gate)
* **Preconditions**: Người dùng mở phiên chat AI mới.
* **Testable Criteria**: Checkbox mặc định ở trạng thái Unchecked. Token consent hết hạn đúng sau 24h (`ExpiresAt = CreatedAt + 24h`).
* **Status**: `DEFINED / PLANNED`

---

### FR-PAT-004: Màn hình Kiểm duyệt Đơn thuốc OCR (OCR Verification Screen)
* **Description**: Khi thêm đơn thuốc qua quét ảnh camera, hệ thống hiển thị màn hình Verification Form điền sẵn dữ liệu bóc tách, chặn việc lưu tự động dữ liệu thô.
* **Source BR**: [BR-RX-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-001-kiem-duyet-bat-buoc-ket-qua-quet-anh-human-in-the-loop-ocr-gate)
* **Preconditions**: Camera quét ảnh và gửi về Backend OCR thành công.
* **Testable Criteria**: Mọi trường dữ liệu trên form đều có thể chỉnh sửa; người dùng bấm Lưu mới ghi nhận vào DB.
* **Status**: `DEFINED / PLANNED`

---

### FR-PAT-005: Đo lường Tuân thủ & Chuỗi Streak (Adherence Analytics & Streaks)
* **Description**: Tính toán Tỷ lệ Tuân thủ điều trị (%) và Chuỗi ngày liên tục (`Adherence Streak`) từ bảng `INTAKE_LOG` và hiển thị trên Dashboard.
* **Source BR**: [BR-ADH-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-001-cong-thuc-tinh-ty-le-tuan-thu-adherence-rate-calculation), [BR-ADH-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-002-thuat-toan-chuoi-ngay-tuan-thu-adherence-streak--reset-rule)
* **Preconditions**: Tồn tại dữ liệu trong nhật ký uống thuốc `INTAKE_LOG`.
* **Testable Criteria**: Bấm xác nhận uống hết các cữ trong ngày $\rightarrow$ Streak tăng thêm 1 ngày. Bỏ lỡ 1 cữ $\rightarrow$ Streak reset về 0.
* **Status**: `DEFINED / PLANNED`

---

### FR-PAT-006: Cảnh báo Người thân Khẩn cấp (Caregiver Missed Dose Alert)
* **Description**: Khi hệ thống ghi nhận người bệnh hoặc người phụ thuộc bỏ lỡ 2 cữ thuốc liên tiếp, tự động gửi thông báo đẩy khẩn cấp FCM đến người chăm sóc.
* **Source BR**: [BR-ALT-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-001-dieu-kien-kich-hoat-canh-bao-2-lieu-lien-tiep-consecutive-missed-dose-alert), [BR-ALT-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-002-co-che-chong-spam--gioi-han-tan-suat-canh-bao-alert-rate-limiting)
* **Preconditions**: Người bệnh có 2 cữ thuốc liên tiếp chuyển sang trạng thái `Missed`.
* **Testable Criteria**: Giả lập 2 cữ missed liên tiếp $\rightarrow$ Payload FCM kích hoạt gửi tới tài khoản Caregiver, áp dụng Cooldown 4 giờ.
* **Status**: `DEFINED / PLANNED`

---

### FR-PAT-007: Cấu hình Lịch trình Uống thuốc (Schedule Configuration)
* **Description**: Thiết lập lịch uống thuốc theo tần suất (hàng ngày, cách ngày, ngày trong tuần), bữa ăn và kiểm tra cảnh báo khoảng cách cữ $<4$ giờ.
* **Source BR**: [BR-SCH-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-001-quy-tac-cau-hinh-lich-trinh-dung-thuoc-schedule-configuration-rules), [BR-SCH-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-002-kiem-soat-xung-dot-gio-uong--khoang-cach-lieu-schedule-conflict-check)
* **Preconditions**: Người dùng chọn thuốc và mở form tạo lịch uống.
* **Testable Criteria**: Đặt 2 cữ của cùng 1 thuốc cách nhau 2 giờ $\rightarrow$ Hiển thị cảnh báo màu vàng.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-008: Nhắc nhở Ngoại tuyến & Báo thức Cục bộ (Offline Alarm Notification)
* **Description**: Đăng ký Exact Alarms cục bộ vào hệ điều hành cho 7 ngày tiếp theo để phát thông báo kèm chuông ngay cả khi ngoại tuyến.
* **Source BR**: [BR-REM-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-001-co-che-kich-hoat-thong-bao--ngoai-tuyen-offline-first-triggering), [BR-REM-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-002-co-che-nhac-lai--leo-thang-nhac-nho-snooze--escalation)
* **Preconditions**: Đến mốc thời gian `ScheduleTime`.
* **Testable Criteria**: Ngắt mạng Internet $\rightarrow$ Báo thức vẫn kích hoạt chuẩn xác đến từng phút.
* **Status**: `IMPLEMENTED`

---

### FR-PAT-009: Phân loại Trạng thái Cữ thuốc theo Cửa sổ Xác nhận (Intake Status Logging)
* **Description**: Tự động phân loại trạng thái cữ thuốc thành `Taken` (trong $[-30\text{m}, +30\text{m}]$), `Taken Late` (trong $(+30\text{m}, +120\text{m}]$), `Missed` ($>120\text{m}$) và `Skipped` (kèm lý do).
* **Source BR**: [BR-INT-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-int-001-dinh-nghia-trang-thai--cua-so-xac-nhan-confirmation-window)
* **Preconditions**: Cữ thuốc đến giờ nhắc nhở.
* **Testable Criteria**: Bấm sau 45 phút kể từ giờ nhắc $\rightarrow$ Ghi nhận `Taken Late`.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-010: Tủ thuốc Dùng chung Gia đình (Family Shared Cabinet)
* **Description**: Cho phép tất cả các thành viên trong nhóm gia đình có quyền bình đẳng xem, thêm, sửa tồn kho và xóa thuốc trong tủ thuốc chung.
* **Source BR**: [BR-FAM-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-001-quyen-binh-dang-trong-tu-thuoc-gia-dinh-shared-cabinet-rights)
* **Preconditions**: Người dùng là thành viên hợp lệ của nhóm gia đình.
* **Testable Criteria**: Thành viên sửa tồn kho thuốc gia đình $\rightarrow$ Bản ghi cập nhật thành công và ghi vết audit.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-011: Quản lý Người phụ thuộc Đại diện (Dependent Management)
* **Description**: Cho phép Caregiver được gán quyền `CanManage` tạo đơn thuốc, thiết lập lịch uống và bấm xác nhận uống thuốc thay cho Người phụ thuộc (trẻ nhỏ, người già).
* **Source BR**: [BR-FAM-003](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-003-quan-ly-nguoi-phu-thuoc--quyen-canmanage-dependent-management)
* **Preconditions**: Hồ sơ Dependent đã được tạo bởi Family Manager.
* **Testable Criteria**: Caregiver chuyển hồ sơ sang Dependent $\rightarrow$ Có thể quét đơn và tạo lịch thuốc thành công.
* **Status**: `IMPLEMENTED` in UI

---

### FR-PAT-012: Đồng bộ Ngoại tuyến Hai chiều (Two-Way Batch Sync)
* **Description**: Tự động lưu mọi thay đổi ngoại tuyến vào `CHANGE_LOG` và đẩy batch lên máy chủ khi có mạng Internet trở lại.
* **Source BR**: [00-tai-lieu-chuan-du-an.md](file:///d:/AISC26/docs/00-tai-lieu-chuan-du-an.md#3-co-che-online---offline-va-dong-bo-du-lieu)
* **Preconditions**: Thiết bị phục hồi kết nối mạng.
* **Testable Criteria**: Tạo 3 bản ghi khi offline $\rightarrow$ Bật mạng $\rightarrow$ Toàn bộ 3 bản ghi được đồng bộ lên PostgreSQL.
* **Status**: `DEFINED / PLANNED`

---

## 2. Doctor Mobile App (`AdminDoctorUI`)

### FR-DOC-001: Chuyển hướng Bảo vệ Bác sĩ Chưa Duyệt (Verification Guard Redirect)
* **Description**: Router ứng dụng chặn truy cập các tab chính và chuyển hướng Bác sĩ về trang Hồ sơ/Xác thực nếu trạng thái chuyên môn chưa phải là `verified`.
* **Source BR**: [BR-DOC-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-002-kiem-soat-huy-hieu-bac-si-chuyen-khoa-doctor-verification-badge)
* **Preconditions**: Tài khoản đăng nhập có vai trò Doctor với `DOCTOR_VERIFICATION.Status = 'pending'`.
* **Testable Criteria**: Cố gắng truy cập `/chat` hoặc `/forum` $\rightarrow$ Tự động chuyển hướng về `/verification`.
* **Status**: `IMPLEMENTED`

---

### FR-DOC-002: Yêu cầu Nhắn tin Tư vấn Khởi tạo (Direct Chat Request States)
* **Description**: Khi Bác sĩ chủ động tìm kiếm và bắt đầu cuộc trò chuyện với Bệnh nhân, trạng thái hội thoại được khởi tạo là `pending`. Bác sĩ bị chặn gửi thêm tin nhắn cho đến khi Bệnh nhân bấm "Chấp nhận".
* **Source BR**: [BR-DOC-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-001-kenh-bat-dau-tro-chuyen--chia-se-the-don-thuoc-consultation-channel)
* **Preconditions**: Bác sĩ tìm kiếm và chọn hồ sơ bệnh nhân.
* **Testable Criteria**: Tạo cuộc trò chuyện với `Status = 'pending'`. Khung nhập tin nhắn bị vô hiệu hóa cho đến khi trạng thái chuyển sang `active`.
* **Status**: `IMPLEMENTED`

---

### FR-DOC-003: Xem Thẻ Đơn thuốc Chia sẻ trong Chat (Shared Medical Card Review)
* **Description**: Cho phép Bác sĩ xem nội dung đơn thuốc được Bệnh nhân chủ động đính kèm thành Thẻ dữ liệu trong phòng chat. Bác sĩ không có quyền tự ý xem các đơn thuốc khác.
* **Source BR**: [BR-DOC-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-001-kenh-bat-dau-tro-chuyen--chia-se-the-don-thuoc-consultation-channel)
* **Preconditions**: Bệnh nhân gửi thẻ đơn thuốc vào cuộc trò chuyện.
* **Testable Criteria**: Bấm vào thẻ $\rightarrow$ Hiển thị chi tiết danh mục thuốc của đơn thuốc đó.
* **Status**: `IMPLEMENTED` in Doctor UI

---

### FR-DOC-004: Gắn Huy hiệu Bác sĩ Chuyên khoa trên Diễn đàn (Forum Doctor Badge)
* **Description**: Tự động gắn Huy hiệu Bác sĩ Chuyên khoa bên cạnh tên tác giả khi Bác sĩ đã xác thực trả lời bài viết trên Diễn đàn hỏi đáp.
* **Source BR**: [BR-DOC-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-002-kiem-soat-huy-hieu-bac-si-chuyen-khoa-doctor-verification-badge)
* **Preconditions**: Tài khoản có `DOCTOR_VERIFICATION.Status = 'verified'`.
* **Testable Criteria**: Bình luận của bác sĩ hiển thị tích xanh và dòng chữ "Bác sĩ Chuyên khoa".
* **Status**: `IMPLEMENTED` in UI

---

## 3. Web Admin Dashboard (`admin_web`)

### FR-ADM-001: Bắt buộc Nhập Lý do khi Từ chối Bác sĩ (Rejection Reason Constraint)
* **Description**: Khi từ chối hồ sơ chứng chỉ hành nghề của Bác sĩ, hệ thống bắt buộc Quản trị viên phải nhập lý do từ chối.
* **Source BR**: [vai-tro-actor.md](file:///d:/AISC26/docs/01-nghiep-vu/vai-tro-actor.md#52-trang-thai-xac-thuc-bac-si-doctor_verificationstatus)
* **Preconditions**: Admin nhấn nút "Từ chối" (Reject).
* **Testable Criteria**: Bấm xác nhận từ chối khi để trống lý do $\rightarrow$ Báo lỗi validation. Nhập lý do hợp lệ $\rightarrow$ Ghi nhận vào `RejectReason` và chuyển trạng thái sang `rejected`.
* **Status**: `IMPLEMENTED`

---

### FR-ADM-002: Khóa & Mở khóa Tài khoản Người dùng (User Account Moderation)
* **Description**: Cho phép Admin chuyển trạng thái tài khoản người dùng sang `disabled` khi vi phạm quy chuẩn cộng đồng, ngay lập tức thu hồi mọi token phiên đăng nhập.
* **Source BR**: [vai-tro-actor.md](file:///d:/AISC26/docs/01-nghiep-vu/vai-tro-actor.md#51-trang-thai-tai-khoan-nguoi-dung-userstatus)
* **Preconditions**: Admin mở danh sách người dùng trên web.
* **Testable Criteria**: Bấm khóa tài khoản $\rightarrow$ Người dùng bị logout lập tức trên ứng dụng di động.
* **Status**: `IMPLEMENTED`

---

### FR-ADM-003: Quản lý Chủ đề & Kiểm duyệt Diễn đàn (Forum Moderation)
* **Description**: Cho phép Admin thêm/sửa/xóa Chủ đề y tế (`TOPIC`) và xóa các bài viết/bình luận vi phạm tiêu chuẩn y khoa.
* **Source BR**: [vai-tro-actor.md](file:///d:/AISC26/docs/01-nghiep-vu/vai-tro-actor.md#23-system-admin-quan-tri-vien-he-thong)
* **Preconditions**: Admin đăng nhập vào trang Quản trị Diễn đàn.
* **Testable Criteria**: Tạo chủ đề mới $\rightarrow$ Chủ đề xuất hiện ngay lập tức trên Mobile Feed.
* **Status**: `IMPLEMENTED`
