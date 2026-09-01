# User Stories & Acceptance Criteria - MediTwin

> [!NOTE]
> Tài liệu này chuẩn hóa toàn bộ các User Stories theo chuẩn Agile (As a... I want... So that...) kèm Tiêu chí Nghiệm thu (Acceptance Criteria - AC) dạng Given-When-Then cho tất cả các phân hệ của MediTwin.

---

## 1. Phân hệ: Xác thực & Quản trị Vai trò (Auth & Onboarding)

### US-AUTH-001: Nộp Hồ sơ Xác thực Bác sĩ (Doctor Verification Upload)
* **User Story**: Là một Bác sĩ mới đăng ký, tôi muốn tải lên chứng chỉ hành nghề và thông tin nơi công tác để Quản trị viên đối soát và cấp quyền tư vấn.
* **Acceptance Criteria**:
  1. **Given** Bác sĩ đăng nhập với trạng thái `pending`, **When** mở ứng dụng, **Then** tự động chuyển hướng về màn hình `/verification` và khóa các tab khác.
  2. **When** Bác sĩ chọn ảnh chứng chỉ, nhập số CCHN, chuyên khoa, nơi làm việc và bấm "Gửi hồ sơ", **Then** bản ghi `DOCTOR_VERIFICATION` được tạo ở trạng thái `pending`.

---

## 2. Phân hệ: Quản lý Thuốc & Tủ thuốc (Medication & Inventory)

### US-MED-001: Điều chỉnh Tồn kho Nhanh trên Thẻ Thuốc (Stock Stepper)
* **User Story**: Là một Người quản lý gia đình, tôi muốn bấm nút `[-] / [+]` trực tiếp trên thẻ thuốc để điều chỉnh nhanh số lượng tồn kho mà không cần vào chi tiết.
* **Acceptance Criteria**:
  1. **Given** danh sách tủ thuốc đang hiển thị, **When** người dùng bấm nút `+` hoặc `-`, **Then** số lượng tồn kho cập nhật tức thì trong SQLite cục bộ dưới 100ms.
  2. **When** số lượng tồn kho giảm về 0, **Then** thẻ thuốc hiển thị nhãn cảnh báo hết thuốc.

### US-MED-002: Thêm Thuốc Ngoài Danh mục (Register Custom Drug)
* **User Story**: Là một Bệnh nhân, tôi muốn tự nhập tên thuốc khi không tìm thấy trong danh mục chuẩn để vẫn quản lý được các loại thuốc đặc thù của mình.
* **Acceptance Criteria**:
  1. **Given** ô tìm kiếm thuốc trả về 0 kết quả từ catalog, **When** người dùng chọn "Thêm thuốc ngoài danh mục", **Then** hệ thống mở form cho phép tự gõ tên thuốc và gán cờ `IsCustomDrug = TRUE`.

---

## 3. Phân hệ: Lịch trình & Nhắc nhở Ngoại tuyến (Schedules & Offline Alarms)

### US-SCH-001: Thiết lập Lịch uống thuốc Chuẩn y khoa
* **User Story**: Là một Bệnh nhân mạn tính, tôi muốn thiết lập lịch uống thuốc hàng ngày gắn với các bữa ăn để không bị quên liều.
* **Acceptance Criteria**:
  1. **Given** form tạo lịch uống thuốc, **When** người dùng chọn tần suất "Hàng ngày", 2 cữ (Sáng 08:00, Tối 20:00) sau ăn, **Then** hệ thống tạo 2 bản ghi `SCHEDULE_TIME` và đăng ký báo thức Exact Alarm cho 7 ngày tới.
  2. **When** người dùng vô tình đặt 2 cữ của cùng 1 thuốc cách nhau dưới 4 giờ, **Then** hệ thống hiển thị hộp thoại cảnh báo khoảng cách liều quá gần.

### US-REM-001: Nhận Thông báo Nhắc nhở khi Không có Mạng (Offline Alarm)
* **User Story**: Là một Người cao tuổi, tôi muốn điện thoại vẫn đổ chuông nhắc uống thuốc đúng giờ ngay cả khi không có mạng Wi-Fi/4G.
* **Acceptance Criteria**:
  1. **Given** điện thoại ở chế độ ngoại tuyến (Offline), **When** đến đúng thời điểm `ScheduleTime`, **Then** thông báo toàn màn hình phát chuông báo thức kèm nút [ĐÃ UỐNG] và [NHẮC LẠI 10 PHÚT].
  2. **When** người dùng bấm [NHẮC LẠI 10 PHÚT], **Then** thông báo tạm ẩn và kích hoạt lại sau đúng 10 phút (tối đa 3 lần).

---

## 4. Phân hệ: Nhật ký Uống thuốc & Tuân thủ (Intake & Adherence)

### US-INT-001: Xác nhận Đã uống Thuốc & Trừ Tồn kho Tự động
* **User Story**: Là một Bệnh nhân, tôi muốn bấm xác nhận đã uống thuốc để hệ thống tự động trừ lùi tồn kho và ghi nhận lịch sử điều trị.
* **Acceptance Criteria**:
  1. **Given** cữ thuốc đang ở trạng thái `Scheduled`, **When** người dùng bấm "Đã uống" trong vòng 30 phút kể từ giờ hẹn, **Then** trạng thái chuyển sang `Taken` và tồn kho của thuốc đó tự động giảm đúng 1 liều.
  2. **When** người dùng hoàn thành 100% các cữ thuốc trong ngày, **Then** chuỗi ngày liên tục `Adherence Streak` tự động tăng thêm 1 ngày.

### US-INT-002: Xác nhận Uống bù Cữ thuốc Bỏ lỡ (Late Compensation)
* **User Story**: Là một Bệnh nhân, tôi muốn xác nhận uống bù cữ thuốc đã uống nhưng quên bấm app để dữ liệu thống kê phản ánh đúng thực tế.
* **Acceptance Criteria**:
  1. **Given** một cữ thuốc bị đánh dấu `Missed` trong vòng 48 giờ qua, **When** người dùng chọn "Uống bù" và nhập giờ uống thực tế, **Then** trạng thái chuyển thành `Taken Late` và hệ thống trừ tồn kho tương ứng.

---

## 5. Phân hệ: Chăm sóc Gia đình & Cảnh báo Khẩn cấp (Family & Caregiver)

### US-FAM-001: Quản lý Lịch thuốc cho Người phụ thuộc (Dependent Care)
* **User Story**: Là một Người con (Caregiver), tôi muốn quản lý đơn thuốc và xác nhận uống thuốc thay cho cha mẹ già không dùng smartphone.
* **Acceptance Criteria**:
  1. **Given** tài khoản Caregiver được cấp quyền `CanManage`, **When** chuyển sang hồ sơ Người phụ thuộc, **Then** Caregiver có toàn quyền tạo đơn, thiết lập lịch và nhận thông báo nhắc nhở hộ.

### US-ALT-001: Nhận Cảnh báo khi Người thân Quên uống 2 Liều Liên tiếp
* **User Story**: Là một Người chăm sóc, tôi muốn nhận thông báo khẩn cấp khi người thân bỏ lỡ 2 liều thuốc liên tiếp để kịp thời gọi điện kiểm tra.
* **Acceptance Criteria**:
  1. **Given** người bệnh ghi nhận 2 cữ thuốc chuyển sang `Missed` liên tiếp, **When** sự kiện xảy ra ngoài khoảng Cooldown 4 giờ, **Then** hệ thống lập tức bắn Push Notification khẩn cấp đến điện thoại của Người chăm sóc.

---

## 6. Phân hệ: Trợ lý AI có Kiểm soát Riêng tư (AI Assistant)

### US-AI-001: Cấp quyền Dữ liệu theo Phiên 24 Giờ cho AI (AI Privacy Gate)
* **User Story**: Là một Bệnh nhân chú trọng quyền riêng tư, tôi muốn chủ động chọn dữ liệu cho phép AI đọc trong phiên làm việc kéo dài 24 giờ.
* **Acceptance Criteria**:
  1. **Given** người dùng bắt đầu phiên chat AI mới, **When** bấm gửi câu hỏi đầu tiên, **Then** Bottom Sheet cấp quyền hiển thị với các checkbox mặc định là **TẮT**.
  2. **When** người dùng tích chọn "Tủ thuốc" và xác nhận, **Then** quyền truy cập được lưu với thời hạn hiệu lực chính xác trong **24 giờ** (`ExpiresAt = CreatedAt + 24h`).

---

## 7. Phân hệ: Tư vấn Chuyên môn & Diễn đàn (Doctor Chat & Forum)

### US-MSG-001: Chia sẻ Thẻ Đơn thuốc vào Cuộc trò chuyện với Bác sĩ
* **User Story**: Là một Bệnh nhân, tôi muốn đính kèm Thẻ Đơn thuốc vào khung chat riêng với Bác sĩ để Bác sĩ nắm rõ phác đồ điều trị mà không xem được toàn bộ bệnh án cá nhân của tôi.
* **Acceptance Criteria**:
  1. **Given** phòng chat riêng với Bác sĩ đang mở, **When** người dùng bấm "[+] Đính kèm" và chọn một đơn thuốc, **Then** một `PrescriptionCard` thu gọn được hiển thị trong bong bóng chat.
  2. **Then** Bác sĩ chỉ có quyền đọc nội dung của đơn thuốc được đính kèm đó.

---

## 8. Phân hệ: Cổng Quản trị Web (Admin Web Portal)

### US-ADM-001: Xét duyệt Chứng chỉ Hành nghề Bác sĩ
* **User Story**: Là một Quản trị viên, tôi muốn xem ảnh chứng chỉ và duyệt hoặc từ chối kèm lý do để bảo đảm tính chính danh của đội ngũ chuyên môn.
* **Acceptance Criteria**:
  1. **Given** trang duyệt bác sĩ trên Web Admin, **When** Admin chọn một hồ sơ và bấm "Duyệt", **Then** trạng thái Bác sĩ chuyển sang `verified` và tự động kích hoạt Huy hiệu Bác sĩ Chuyên khoa.
  2. **When** Admin bấm "Từ chối" mà để trống lý do, **Then** hệ thống báo lỗi validation bắt buộc nhập lý do.
