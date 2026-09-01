# Feature Specifications - MediTwin

> [!NOTE]
> Tài liệu này đặc tả chi tiết toàn bộ các Tính năng Chức năng (Feature Specifications) của hệ sinh thái **MediTwin**.
> Đây là căn cứ kỹ thuật để đội ngũ phát triển phần mềm triển khai chính xác các luồng xử lý trên Client (Flutter) và Server (FastAPI).

---

## FEAT-MED-001: Quản lý Tủ thuốc & Tồn kho (Medication & Inventory Management)
* **Purpose**: Quản lý danh mục thuốc trong tủ thuốc cá nhân và gia đình, hỗ trợ thêm thuốc từ danh mục chuẩn hoặc tự nhập, cảnh báo tồn kho thấp và thuốc hết hạn.
* **Actors**: User (Patient), Family Member, Family Manager, Caregiver.
* **Scope**:
  * *In-Scope*: Tra cứu Fuzzy Trigram Drug DB, thêm thuốc tự nhập (`IsCustomDrug = true`), cấu hình tồn kho, hạn sử dụng, cảnh báo hết hạn (<30 ngày) và quá hạn.
  * *Out-of-Scope*: Tự động phân tích tương tác thuốc (đã loại bỏ theo `ADR-003`).
* **Preconditions**: Người dùng đã đăng nhập và mở màn hình Tủ thuốc.
* **Main Flow**:
  1. Người dùng bấm "+ Thêm thuốc", gõ tên thuốc tìm kiếm.
  2. Hệ thống tìm kiếm mờ Trigram trên Drug DB và trả về danh sách gợi ý.
  3. Người dùng chọn thuốc danh mục $\rightarrow$ Điền sẵn tên chuẩn, hoạt chất, hàm lượng, `DrugID`.
  4. Người dùng nhập số lượng tồn kho (`Quantity`), hạn dùng (`ExpiryDate`) và bấm "Lưu".
  5. Bản ghi được lưu vào SQLite và đẩy vào `CHANGE_LOG`.
* **Alternative Flow**: Không tìm thấy trong catalog $\rightarrow$ Bấm "Thêm thuốc ngoài danh mục" $\rightarrow$ Gán `IsCustomDrug = TRUE`.
* **Business Rules**: [BR-MED-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-001-khoi-tao-thuoc-tu-danh-muc-vs-thuoc-tu-nhap-drug-catalog-vs-custom-drug), [BR-MED-003](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-003-canh-bao-nguong-ton-kho-thap--thuoc-het-han-stock--expiry-alert), [BR-MED-004](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-004-xu-ly-trung-lap-thuoc-trong-cung-mot-tu-duplicate-drug-handling).
* **Acceptance Criteria**:
  * `AC-MED-001`: Cho phép lưu thuốc ngoài danh mục khi tìm kiếm 0 kết quả.
  * `AC-MED-002`: Hiển thị nhãn cảnh báo đỏ khi ngày hiện tại $> \text{ExpiryDate}$.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-MED-002: Nút bấm Tồn kho & Tự động Trừ lùi (Stock Stepper & Auto-Deduction)
* **Purpose**: Cho phép điều chỉnh nhanh số lượng tồn kho trên thẻ thuốc và tự động trừ lùi khi người dùng xác nhận đã uống thuốc.
* **Actors**: User (Patient), Family Member, Caregiver, System Backend.
* **Scope**:
  * *In-Scope*: Nút bấm `[-] Quantity [+]` cập nhật tức thì dưới 100ms, tự động trừ $\text{Quantity} = \text{Quantity} - \text{Liều}$ khi uống thuốc, hoàn trả tồn kho khi hoàn tác.
* **Preconditions**: Bản ghi thuốc có lưu `Quantity > 0`.
* **Main Flow**:
  1. Người dùng bấm nút `+` hoặc `-` trên thẻ thuốc, hoặc bấm xác nhận `Taken` trên lịch uống.
  2. Số lượng tồn kho được cập nhật tức thì trong SQLite và ghi nhận vào `CHANGE_LOG`.
* **Business Rules**: [BR-MED-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-med-002-quan-ly-ton-kho--tu-dong-tru-lui-khi-uong-thuoc-stock-auto-deduction).
* **Acceptance Criteria**:
  * `AC-STK-001`: Tồn kho không được phép giảm dưới 0. Khi về 0 hiển thị thông báo hết thuốc.
  * `AC-STK-002`: Hoàn tác cữ thuốc `Taken` phải hoàn trả đúng số lượng liều đã trừ.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-SCH-001: Cấu hình Lịch trình Uống thuốc (Medication Scheduling)
* **Purpose**: Thiết lập kế hoạch uống thuốc chuẩn xác theo tần suất (hàng ngày, cách ngày, ngày trong tuần), bữa ăn và khoảng thời gian điều trị.
* **Actors**: User, Caregiver (cho Dependent).
* **Scope**:
  * *In-Scope*: Chọn thuốc, liều lượng, tần suất, thời điểm theo bữa ăn (trước/sau/trong ăn), cảnh báo 2 cữ cách nhau $<4$ giờ theo `BR-SCH-002`.
* **Business Rules**: [BR-SCH-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-001-quy-tac-cau-hinh-lich-trinh-dung-thuoc-schedule-configuration-rules), [BR-SCH-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-sch-002-kiem-soat-xung-dot-gio-uong--khoang-cach-lieu-schedule-conflict-check).
* **Acceptance Criteria**:
  * `AC-SCH-001`: Tự động tạo các bản ghi `SCHEDULE_TIME` tương ứng với số cữ trong ngày.
  * `AC-SCH-002`: Hiển thị cảnh báo màu vàng khi 2 cữ của cùng 1 thuốc cách nhau dưới 4 giờ.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-REM-001: Nhắc nhở Ngoại tuyến & Báo thức (Offline Reminders & Alarms)
* **Purpose**: Đảm bảo 100% thông báo nhắc uống thuốc kích hoạt đúng giờ ngay cả khi không có kết nối mạng Internet.
* **Actors**: System Notification Engine, User.
* **Scope**:
  * *In-Scope*: Đăng ký Local Exact Alarm 7 ngày trước, nút thao tác nhanh [Đã uống] / [Nhắc lại 10 phút], leo thang nhắc nhở sau 30 phút theo `BR-REM-002`.
* **Business Rules**: [BR-REM-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-001-co-che-kich-hoat-thong-bao--ngoai-tuyen-offline-first-triggering), [BR-REM-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rem-002-co-che-nhac-lai--leo-thang-nhac-nho-snooze--escalation).
* **Acceptance Criteria**:
  * `AC-REM-001`: Thông báo phát đúng giờ khi tắt Wi-Fi và 4G.
  * `AC-REM-002`: Cho phép Snooze tối đa 3 lần (30 phút).
* **Status**: `IMPLEMENTED`.

---

## FEAT-INT-001: Ghi nhận Nhật ký Uống thuốc (Intake Logging & Statuses)
* **Purpose**: Ghi nhận chính xác hành vi tuân thủ uống thuốc dựa trên trục thời gian thực tế.
* **Actors**: User, Caregiver.
* **Scope**:
  * *In-Scope*: Phân loại trạng thái: `Taken` (trong $[-30\text{m}, +30\text{m}]$), `Taken Late` (trong $(+30\text{m}, +120\text{m}]$), `Missed` ($>120\text{m}$), `Skipped` (kèm lý do). Cho phép uống bù trong vòng 48h theo `BR-INT-002`.
* **Business Rules**: [BR-INT-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-int-001-dinh-nghia-trang-thai--cua-so-xac-nhan-confirmation-window), [BR-INT-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-int-002-quy-tac-xac-nhan-bu--chinh-sua-lich-su-late-intake-compensation).
* **Acceptance Criteria**:
  * `AC-INT-001`: Cữ thuốc không xác nhận sau 120 phút tự động chuyển sang `Missed`.
  * `AC-INT-002`: Bỏ qua cữ thuốc bắt buộc phải chọn lý do hợp lệ.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-ADH-001: Đo lường Tuân thủ & Chuỗi Streak (Adherence & Streak Analytics)
* **Purpose**: Tính toán định lượng Tỷ lệ Tuân thủ (%) và Chuỗi ngày tuân thủ liên tục (`Adherence Streak`) để tạo động lực duy trì điều trị.
* **Actors**: User, Family Manager, Caregiver.
* **Scope**:
  * *In-Scope*: Công thức chuẩn $\text{Adherence Rate} = \frac{\text{Taken + Late}}{\text{Scheduled} - \text{Skipped hợp lệ}} \times 100\%$, tăng Streak khi đạt 100% trong ngày, reset Streak về 0 khi có 1 cữ Missed trước 23:59.
* **Business Rules**: [BR-ADH-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-001-cong-thuc-tinh-ty-le-tuan-thu-adherence-rate-calculation), [BR-ADH-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-adh-002-thuat-toan-chuoi-ngay-tuan-thu-adherence-streak--reset-rule).
* **Acceptance Criteria**:
  * `AC-ADH-001`: Streak tự động tăng +1 sau 23:59 nếu hoàn thành 100% cữ thuốc.
  * `AC-ADH-002`: Xuất biểu đồ tròn tỷ lệ và chuỗi ngày dài nhất `Longest Streak`.
* **Status**: `DEFINED / PLANNED`.

---

## FEAT-ALT-001: Cảnh báo Người thân Khẩn cấp (Caregiver Alert)
* **Purpose**: Tự động phát cảnh báo khẩn cấp đến Người chăm sóc khi người bệnh bỏ lỡ 2 cữ thuốc liên tiếp.
* **Actors**: System Notification Service, Caregiver, Family Manager.
* **Scope**:
  * *In-Scope*: Giám sát 2 liều missed liên tiếp (theo cùng 1 loại thuốc hoặc 2 khung giờ liên tiếp trong ngày), phát push notification khẩn cấp, cơ chế Cooldown chống spam 4 giờ theo `BR-ALT-002`.
* **Business Rules**: [BR-ALT-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-001-dieu-kien-kich-hoat-canh-bao-2-lieu-lien-tiep-consecutive-missed-dose-alert), [BR-ALT-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-alt-002-co-che-chong-spam--gioi-han-tan-suat-canh-bao-alert-rate-limiting).
* **Acceptance Criteria**:
  * `AC-ALT-001`: Phát thông báo đẩy đến Caregiver ngay khi cữ missed thứ 2 được ghi nhận.
  * `AC-ALT-002`: Áp dụng khoảng chờ Cooldown 4 giờ giữa các lần phát cảnh báo.
* **Status**: `DEFINED / PLANNED`.

---

## FEAT-FAM-001: Nhóm Gia đình & Người phụ thuộc (Family & Dependent Care)
* **Purpose**: Quản lý tủ thuốc dùng chung gia đình, phân quyền đại diện `CanManage` cho Người phụ thuộc (trẻ nhỏ, người già) và kiểm soát chia sẻ hồ sơ riêng tư.
* **Actors**: Family Manager, Family Member, Caregiver.
* **Business Rules**: [BR-FAM-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-001-quyen-binh-dang-trong-tu-thuoc-gia-dinh-shared-cabinet-rights), [BR-FAM-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-002-vong-doi-loi-moi-gia-dinh-family-invitation-expiry), [BR-FAM-003](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-003-quan-ly-nguoi-phu-thuoc--quyen-canmanage-dependent-management), [BR-FAM-004](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-fam-004-kiem-soat-chia-se-ho-so-rieng-tu-revocable-profile-sharing).
* **Acceptance Criteria**:
  * `AC-FAM-001`: Mọi thành viên trong nhóm gia đình đều có quyền ghi vào tủ thuốc chung.
  * `AC-FAM-002`: Lời mời tham gia nhóm tự động hết hạn sau 7 ngày.
  * `AC-FAM-003`: Caregiver có quyền tạo lịch và xác nhận uống thuốc thay cho Dependent.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-OCR-001: Số hóa Đơn thuốc & Màn hình Kiểm duyệt (OCR & Verification Gate)
* **Purpose**: Quét ảnh đơn thuốc giấy bằng camera, bóc tách cấu trúc và bắt buộc người dùng kiểm duyệt trước khi lưu vào CSDL.
* **Actors**: User, Caregiver.
* **Business Rules**: [BR-RX-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-001-kiem-duyet-bat-buoc-ket-qua-quet-anh-human-in-the-loop-ocr-gate), [BR-RX-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-rx-002-xu-ly-thuoc-quet-ocr-khong-khop-danh-muc-no-match-fallback).
* **Acceptance Criteria**:
  * `AC-OCR-001`: Cấm tuyệt đối việc tự động ghi thẳng kết quả OCR vào DB mà không qua màn hình Verification Form.
  * `AC-OCR-002`: Mọi trường thông tin trên Verification Form đều ở trạng thái chỉnh sửa được.
* **Status**: `DEFINED / PLANNED`.

---

## FEAT-SYNC-001: Đồng bộ Ngoại tuyến Hai chiều (Offline-First Batch Sync Engine)
* **Purpose**: Tự động phát hiện mạng để đồng bộ hai chiều giữa SQLite cục bộ và PostgreSQL System DB, giải quyết xung đột mức trường.
* **Actors**: System Sync Engine, User.
* **Acceptance Criteria**:
  * `AC-SYNC-001`: Lưu toàn bộ mutation cục bộ vào `CHANGE_LOG` khi mất mạng.
  * `AC-SYNC-002`: Đẩy batch lên `/api/sync/push` và kéo delta từ `/api/sync/pull` khi có mạng trở lại.
* **Status**: `DEFINED / PLANNED`.

---

## FEAT-AI-001: Trợ lý AI & Cấp quyền Phiên 24 Giờ (AI Assistant & 24h Privacy Gate)
* **Purpose**: Trợ lý AI giải thích hướng dẫn sử dụng thuốc từ Dược thư chính thống, áp dụng rào chắn an toàn y tế và cơ chế cấp quyền riêng tư theo phiên kéo dài đúng **24 giờ**.
* **Actors**: User (Patient).
* **Business Rules**: [BR-AI-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-001-cap-quyen-tam-thoi-theo-phien-24-gio-ai-session-consent-gate), [BR-AI-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-ai-002-rao-chan-an-toan-y-te--tuyen-bo-mien-tru-ai-medical-safety-guardrails).
* **Acceptance Criteria**:
  * `AC-AI-001`: Các checkbox phạm vi dữ liệu mặc định là **TẮT** (Privacy-by-Default).
  * `AC-AI-002`: Quyền phiên có hiệu lực chính xác trong **24 giờ** (`ExpiresAt = GrantedAt + 24h`). Sau 24h tự động yêu cầu cấp quyền lại.
  * `AC-AI-003`: Mọi câu trả lời của AI bắt buộc kèm dòng Tuyên bố miễn trừ trách nhiệm y tế và từ chối chẩn đoán bệnh lý.
* **Status**: `DEFINED / PLANNED`.

---

## FEAT-MSG-001: Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc (Doctor Consultation & Shared Cards)
* **Purpose**: Kênh chat tư vấn riêng tư giữa Bệnh nhân và Bác sĩ đã xác thực, hỗ trợ đính kèm thẻ đơn thuốc thu gọn.
* **Actors**: User, Verified Doctor.
* **Business Rules**: [BR-DOC-001](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-001-kenh-bat-dau-tro-chuyen--chia-se-the-don-thuoc-consultation-channel).
* **Acceptance Criteria**:
  * `AC-DOC-001`: Bác sĩ chủ động nhắn tin khởi tạo ở trạng thái `pending` và bị khóa gửi tin tiếp cho đến khi Bệnh nhân chấp nhận.
  * `AC-DOC-002`: Bác sĩ chỉ xem được các đơn thuốc được Bệnh nhân chủ động đính kèm thành Thẻ trong chat.
* **Status**: `IMPLEMENTED` in UI.

---

## FEAT-ADM-001: Quản trị Xác thực Bác sĩ & Kiểm duyệt (Admin Verification & Moderation)
* **Purpose**: Cổng Web Quản trị xét duyệt chứng chỉ hành nghề của Bác sĩ (bắt buộc lý do khi từ chối) và khóa tài khoản vi phạm.
* **Actors**: System Admin, Doctor.
* **Business Rules**: [BR-DOC-002](file:///d:/AISC26/docs/01-nghiep-vu/quy-tac-nghiep-vu.md#br-doc-002-kiem-soat-huy-hieu-bac-si-chuyen-khoa-doctor-verification-badge).
* **Acceptance Criteria**:
  * `AC-ADM-001`: Bắt buộc nhập `rejectReason` khi từ chối hồ sơ Bác sĩ.
  * `AC-ADM-002`: Tự động kích hoạt/thu hồi Huy hiệu Bác sĩ Chuyên khoa dựa trên trạng thái `verified`.
* **Status**: `IMPLEMENTED`.
