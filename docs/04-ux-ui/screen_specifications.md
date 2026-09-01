# Screen Specifications & Responsive Standards - MediTwin

> [!NOTE]
> Tài liệu này đặc tả chi tiết thiết kế bố cục giao diện, luồng tương tác và 5 trạng thái UI chuẩn (Loading, Empty, Error, Validation, Permission) cho toàn bộ các màn hình cốt lõi của hệ sinh thái MediTwin.

---

## 1. Patient App Screens (`MediTwinUI`)

### 1.1. Màn hình Trang chủ & Lịch thuốc Hôm nay (`HomeScreen` / `TodayView`)
* **Purpose**: Hiển thị tổng quan các cữ thuốc cần uống trong ngày, chuỗi ngày tuân thủ (Streak), cảnh báo tồn kho/hạn dùng và nút thao tác nhanh.
* **Actor**: User (Patient), Family Member, Family Manager, Caregiver.
* **Entry Point**: Tab 1 thanh điều hướng dưới ("Trang chủ").
* **Available Actions**:
  - Vuốt ngang xem các cữ thuốc theo buổi: Sáng, Trưa, Chiều, Tối.
  - Bấm nút "Đã uống" $\rightarrow$ Kích hoạt `UC13`, chuyển trạng thái `Taken` và trừ tồn kho.
  - Bấm nút "Bỏ qua" $\rightarrow$ Mở popup chọn lý do y tế.
  - Bấm Floating Action Button (FAB) $\rightarrow$ Mở menu tạo nhanh: Thêm thuốc, Quét đơn, Tạo lịch.
* **UI States**:
  - *Loading*: Shimmer skeleton giả lập danh sách thẻ cữ thuốc.
  - *Empty*: Minh họa vui nhộn kèm chữ: *"Tuyệt vời! Bạn không có cữ thuốc nào cần uống hôm nay."*
  - *Error*: Banner màu đỏ: *"Không thể tải lịch nhắc. Đang hiển thị dữ liệu ngoại tuyến."*
* **Related Feature & FR**: `FEAT-INT-001`, `FR-PAT-002`, `FR-PAT-009`.

---

### 1.2. Màn hình Tủ thuốc & Nút Stepper Tồn kho (`MedicineListScreen`)
* **Purpose**: Tra cứu, quản lý số lượng tồn kho và hạn dùng của thuốc cá nhân/gia đình.
* **Actor**: User, Family Member, Family Manager.
* **Entry Point**: Tab 2 ("Sức khỏe") $\rightarrow$ Chọn mục "Tủ thuốc".
* **Available Actions**:
  - Ô tìm kiếm mờ Trigram trên danh mục thuốc cục bộ.
  - Bấm nút `[-] / [+]` stepper trực tiếp trên thẻ thuốc để tăng/giảm tồn kho.
  - Bấm nút "+ Thêm thuốc" $\rightarrow$ Mở form tìm kiếm catalog hoặc tự nhập.
* **UI States**:
  - *Validation*: Khi số lượng tồn kho $\le \text{Ngưỡng cảnh báo}$, thẻ thuốc hiển thị badge màu vàng cam. Khi quá hạn dùng $\rightarrow$ Hiển thị badge đỏ: *"ĐÃ HẾT HẠN - CẤM UỐNG"*.
  - *Empty*: Text ở giữa: *"Tủ thuốc đang trống. Nhấn '+' để thêm thuốc đầu tiên."*
* **Related Feature & FR**: `FEAT-MED-001`, `FEAT-MED-002`, `FR-PAT-001`, `FR-PAT-002`.

---

### 1.3. Màn hình Tạo Lịch trình Uống thuốc (`ScheduleCreateScreen`)
* **Purpose**: Cấu hình phác đồ uống thuốc (thuốc, liều lượng, tần suất, giờ uống, bữa ăn).
* **Actor**: User, Caregiver (cho Dependent).
* **Entry Point**: FAB Trang chủ $\rightarrow$ Chọn "Tạo lịch uống thuốc" hoặc sau khi quét đơn OCR.
* **Available Actions**:
  - Chọn thuốc từ Tủ thuốc hoặc Đơn thuốc.
  - Chọn tần suất (Hàng ngày, Cách ngày, Ngày cố định trong tuần).
  - Thêm các mốc giờ uống (Time Picker) và chọn thời điểm bữa ăn.
  - Bấm "Hoàn tất & Kích hoạt".
* **UI States**:
  - *Validation*: Nếu 2 cữ của cùng 1 thuốc cách nhau $<4$ giờ $\rightarrow$ Hiển thị hộp thoại cảnh báo màu vàng: *"Khoảng cách giữa 2 cữ dưới 4 giờ. Bạn có chắc chắn muốn lưu?"*.
* **Related Feature & FR**: `FEAT-SCH-001`, `FR-PAT-007`.

---

### 1.4. Màn hình Báo cáo Tuân thủ & Chuỗi Streak (`AdherenceReportScreen`)
* **Purpose**: Trực quan hóa tỷ lệ tuân thủ điều trị định lượng theo tuần/tháng và chuỗi ngày liên tục.
* **Actor**: User, Family Manager, Caregiver.
* **Entry Point**: Tab "Báo cáo" hoặc bấm vào huy hiệu Streak trên Trang chủ.
* **Available Actions**:
  - Chọn khoảng thời gian: 7 ngày qua, 30 ngày qua, theo đơn thuốc.
  - Xem Biểu đồ tròn phân bố tỷ lệ (`Taken`, `Taken Late`, `Missed`, `Skipped`).
  - Xem Chuỗi ngày hiện tại (`Current Streak`) và Kỷ lục dài nhất (`Longest Streak`).
* **UI States**:
  - *Data Presentation*: Điểm $\ge 90\%$ hiển thị màu Xanh lục; $75\%-89\%$ hiển thị màu Vàng; $<75\%$ hiển thị màu Đỏ.
* **Related Feature & FR**: `FEAT-ADH-001`, `FR-PAT-005`.

---

### 1.5. Màn hình Kiểm duyệt Đơn thuốc OCR (`OCRReviewScreen`)
* **Purpose**: Hiển thị toàn bộ kết quả bóc tách từ ảnh chụp đơn thuốc giấy để người dùng đối soát và chỉnh sửa trước khi lưu.
* **Actor**: User (Patient), Caregiver.
* **Entry Point**: Tab Sức khỏe $\rightarrow$ Quét đơn thuốc bằng Camera $\rightarrow$ Backend trả về kết quả.
* **Available Actions**:
  - Chỉnh sửa tên bác sĩ, cơ sở khám, chẩn đoán.
  - Chỉnh sửa, thêm/xóa dòng trong bảng danh mục thuốc bóc tách được.
  - Bấm "Xác nhận & Lưu đơn thuốc" $\rightarrow$ Ghi vào CSDL và gợi ý tạo lịch nhắc.
* **UI States**:
  - *Loading*: Màn hình làm mờ kèm dòng chữ: *"AI đang bóc tách và đối soát dữ liệu y khoa..."*.
  - *Validation*: Các trường nhận diện độ tin cậy thấp được viền vàng cảnh báo.
* **Related Feature & FR**: `FEAT-OCR-001`, `FR-PAT-004`.

---

### 1.6. Màn hình Trợ lý AI & Cổng Cấp quyền 24h (`AIChatScreen`)
* **Purpose**: Hỏi đáp thông tin thuốc với Trợ lý AI có kiểm soát quyền riêng tư theo phiên kéo dài đúng 24 giờ.
* **Actor**: User (Patient).
* **Entry Point**: Tab 5 ("Trợ lý AI").
* **Available Actions**:
  - Bottom Sheet hiển thị các checkbox phạm vi dữ liệu: `[ ] Tủ thuốc`, `[ ] Đơn thuốc` (mặc định TẮT).
  - Người dùng bấm "Bắt đầu phiên (24h)" $\rightarrow$ Gửi câu hỏi văn bản.
* **UI States**:
  - *Permission*: Chặn gửi câu hỏi đầu tiên nếu người dùng chưa xác nhận Bottom Sheet.
  - *Chat Bubble*: Mọi câu trả lời của AI đều đính kèm dòng chữ Tuyên bố miễn trừ trách nhiệm y tế và nguồn tham khảo Dược chính thống.
* **Related Feature & FR**: `FEAT-AI-001`, `FR-PAT-003`.

---

## 2. Doctor Mobile App (`AdminDoctorUI`)

### 2.1. Màn hình Chờ Phê duyệt Hồ sơ (`DoctorVerificationScreen`)
* **Purpose**: Hiển thị trạng thái hồ sơ chứng chỉ hành nghề của Bác sĩ và khóa các route chính cho đến khi được duyệt.
* **Actor**: Doctor.
* **Entry Point**: Router tự động chuyển hướng khi Bác sĩ đăng nhập với trạng thái `pending`.
* **UI States**:
  - *Pending*: Hiển thị thẻ vàng: *"Hồ sơ của bạn đang được Ban Quản trị xét duyệt. Chúng tôi sẽ thông báo ngay khi hoàn tất."*
  - *Rejected*: Hiển thị thẻ đỏ kèm lý do từ chối cụ thể của Admin và nút "Cập nhật lại hồ sơ".
* **Related Feature & FR**: `FEAT-ADM-001`, `FR-DOC-001`.

---

### 2.2. Màn hình Tư vấn & Xem Thẻ Đơn thuốc (`DoctorChatDetailScreen`)
* **Purpose**: Nhắn tin tư vấn 1-1 với Bệnh nhân và xem các Thẻ Đơn thuốc được đính kèm.
* **Actor**: Verified Doctor.
* **Entry Point**: Danh sách hội thoại $\rightarrow$ Chọn một cuộc trò chuyện.
* **Available Actions**:
  - Soạn và gửi tin nhắn tư vấn chuyên môn.
  - Bấm vào Thẻ Đơn thuốc (`PrescriptionCard`) trong bong bóng chat để mở xem chi tiết phác đồ.
* **UI States**:
  - *Pending State*: Nếu là yêu cầu do Bác sĩ chủ động gửi, khung nhập tin nhắn bị vô hiệu hóa kèm thông báo: *"Đang chờ bệnh nhân chấp nhận kết nối."*
* **Related Feature & FR**: `FEAT-MSG-001`, `FR-DOC-002`, `FR-DOC-003`.

---

## 3. Admin Web Dashboard (`admin_web`)

### 3.1. Màn hình Xét duyệt Bác sĩ (`AdminDoctorVerificationScreen`)
* **Purpose**: Xem danh sách hồ sơ chứng chỉ hành nghề đang chờ duyệt và thực hiện phê duyệt/từ chối.
* **Actor**: System Admin.
* **Entry Point**: Web Menu `/admin/verifications`.
* **Available Actions**:
  - Xem ảnh phóng to Chứng chỉ hành nghề, số CCCD, nơi công tác.
  - Bấm nút "Phê duyệt" $\rightarrow$ Kích hoạt tài khoản và cấp Huy hiệu Bác sĩ Chuyên khoa.
  - Bấm nút "Từ chối" $\rightarrow$ Hộp thoại bắt buộc nhập lý do từ chối theo `FR-ADM-001`.
* **Related Feature & FR**: `FEAT-ADM-001`, `FR-ADM-001`.

---

### 3.2. Màn hình Quản lý Người dùng & Khóa Tài khoản (`AdminUserManagementScreen`)
* **Purpose**: Quản trị danh sách người dùng toàn hệ thống, tìm kiếm theo số điện thoại/email và khóa tài khoản vi phạm.
* **Actor**: System Admin.
* **Entry Point**: Web Menu `/admin/users`.
* **Available Actions**:
  - Chuyển trạng thái người dùng từ `active` sang `disabled`.
  - Thu hồi tức thì toàn bộ JWT Access Token của tài khoản bị khóa.
* **Related Feature & FR**: `FEAT-ADM-001`, `FR-ADM-002`.
