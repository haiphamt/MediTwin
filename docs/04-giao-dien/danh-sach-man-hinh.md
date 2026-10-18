# DANH SÁCH MÀN HÌNH HỆ THỐNG (SCREEN SPECIFICATIONS - MEDITWIN)

> [!NOTE]
> Tài liệu này liệt kê và đặc tả chi tiết toàn bộ danh sách các màn hình giao diện thực tế của ứng dụng **MediTwinUI** (Bệnh nhân), **AdminDoctorUI** Mobile (Bác sĩ) và **AdminDoctorUI** Web (`admin_web` - Quản trị viên), bao gồm luồng tương tác và 5 trạng thái UI chuẩn (*Loading, Empty, Error, Validation, Permission*).

---

## 1. Ứng dụng Di động Bệnh nhân (`MediTwinUI`)

### 1.1. Khởi động & Xác thực
1. **Màn hình Chào mừng (Onboarding Screen)**: Giới thiệu các giá trị cốt lõi (Số hóa đơn thuốc, Quản lý tủ thuốc thông minh, Trợ lý AI và Kết nối gia đình).
2. **Màn hình Đăng nhập (Login Screen)**: Nhập số điện thoại hoặc email và mật khẩu tài khoản.
3. **Màn hình Đăng ký (Register Screen)**: Đăng ký tài khoản mới kèm lựa chọn vai trò Bệnh nhân.
4. **Màn hình Quên mật khẩu (Forgot Password Screen)**: Nhập email để nhận mã OTP khôi phục mật khẩu.

---

### 1.2. Trang chủ & Lịch uống thuốc Hôm nay (`TodayView`)
5. **Màn hình Trang chủ (Today View Screen - `HomeScreen`)**:
   - Thẻ theo dõi tâm trạng và cảm xúc trong ngày (`MoodTrackerSection`).
   - Thẻ hiển thị Chuỗi ngày tuân thủ liên tục (`Adherence Streak` - `BR-ADH-002`).
   - Danh sách các cữ thuốc trong ngày gom nhóm theo buổi: Sáng, Trưa, Chiều, Tối kèm nút bấm nhanh "Đã uống".
   - Danh sách Lịch hẹn tiêm chủng trong ngày (`UpcomingScheduleSection`) giúp người dùng theo dõi liền mạch cả lịch uống thuốc và lịch tiêm phòng.
   - Nút hành động nổi (FAB) mở menu tạo nhanh: Thêm thuốc vào tủ, Quét đơn thuốc, Tạo lịch uống thuốc mới, Thêm kết quả xét nghiệm, Thêm lịch tiêm.
   - *5 Trạng thái UI chuẩn*:
     * *Loading*: Shimmer skeleton giả lập danh sách thẻ cữ thuốc.
     * *Empty*: Minh họa vui nhộn: *"Tuyệt vời! Bạn không có cữ thuốc nào cần uống hôm nay."*
     * *Error*: Banner thông báo: *"Không thể tải lịch nhắc trực tuyến. Đang hiển thị dữ liệu ngoại tuyến."*
     * *Validation*: Hiển thị trạng thái đang chờ uống và số lần đã gửi lại nhắc nhở nếu chưa bấm "Đã uống".
     * *Permission*: Yêu cầu cấp quyền báo thức chính xác (Exact Alarm) khi vừa cài app.
6. **Hộp thoại Chi tiết Cữ thuốc (Intake Detail Dialog / Bottom Sheet)**: Xem thông tin loại thuốc, liều lượng, hướng dẫn uống trước/sau ăn và nút bấm xác nhận "Đã uống" trong ngày.
7. **Màn hình Tạo Lịch uống mới (`ScheduleCreateScreen`)**: Chọn thuốc từ tủ hoặc đơn thuốc, cấu hình tần suất (hàng ngày/cách ngày/thứ trong tuần), cài đặt khung giờ và khoảng cách cữ. Cảnh báo màu vàng khi 2 cữ cách nhau dưới 4 giờ (`BR-SCH-002`).

---

### 1.3. Quản lý Tủ thuốc & Đơn thuốc Cá nhân (Tại tab Sức khỏe - `Health`)
8. **Màn hình Tủ thuốc & Đơn thuốc Cá nhân (`MedicineCabinetView` / `HealthScreen`)**:
   - Quản lý độc lập tại **tab Sức khỏe (`Health`)** cho người dùng cá nhân.
   - **Phân khu Đơn thuốc (`Prescriptions`)**: Hiển thị danh sách các thẻ đơn thuốc (`PrescriptionCard`) có liên kết bác sĩ, ngày kê, chẩn đoán, kèm nút `+` để tạo đơn mới hoặc quét OCR.
   - **Phân khu Thuốc không kê đơn (`OTC Medicines`)**: Hiển thị danh sách thẻ thuốc lẻ (`MedicineCard`) kèm bộ đếm tăng giảm tồn kho nhanh `[-] Số lượng [+]`, liều dùng, đơn vị tính, hạn dùng và nút `+` thêm thuốc lẻ.
   - *Quy tắc Lịch sử*: Giao diện Tủ thuốc cá nhân không hiển thị lịch sử thao tác để đảm bảo tính tối giản, nhưng toàn bộ lịch sử biến động tồn kho và nhật ký intake đều được hệ thống lưu trữ đầy đủ phục vụ báo cáo Tuân thủ điều trị và Chuỗi ngày Streak.
   - *Trạng thái UI*: Khi tồn kho $\le$ ngưỡng cảnh báo $\rightarrow$ nhãn vàng cam; khi quá hạn dùng $\rightarrow$ nhãn đỏ: *"ĐÃ HẾT HẠN - CẤM UỐNG"*.
9. **Màn hình Thêm thuốc mới (`AddMedicineScreen`)**: Ô tìm kiếm gợi ý từ Danh mục Dược tham chiếu (Fuzzy Search Trigram), chế độ tự nhập ngoài danh mục (`IsCustomDrug`), chọn phân loại (Kê đơn / OTC), cấu hình liều lượng mỗi cữ, đơn vị tính, thời điểm uống so với bữa ăn, số lượng tồn kho ban đầu, hạn dùng và Ngày mở nắp & Hạn sau mở nắp đối với dạng siro / thuốc nhỏ mắt (`BR-MED-003`). Có hộp thoại kiểm tra trùng lặp thuốc để hỏi cộng dồn tồn kho (`BR-MED-004`).
10. **Hộp thoại Nhập nhanh Tồn kho (`QuickStockInputDialog`)**: Chạm trực tiếp vào phần số lượng trên bộ đếm thẻ thuốc để mở hộp thoại nhập số lượng mới bằng bàn phím; hệ thống tự động tính toán và hiển thị độ chênh lệch tăng/giảm (`delta = new_quantity - old_quantity`) để người dùng xác nhận và lưu vết truy vết provenance.
11. **Màn hình Chi tiết Đơn thuốc (`PrescriptionDetailScreen`)**: Xem chi tiết đơn thuốc khám bệnh, danh mục các thuốc kê đơn bên trong và trạng thái liệu trình.
12. **Màn hình Tạo Đơn thuốc & Quét ảnh OCR (`AddPrescriptionScreen`)**: Chụp ảnh đơn thuốc giấy hoặc chọn ảnh từ thư viện thiết bị, hệ thống tự động nhận dạng bóc tách thông tin.
13. **Hộp thoại Xác minh Kết quả OCR (`OCRReviewDialog`)**: Biểu mẫu điền sẵn dữ liệu bóc tách từ ảnh để người dùng đối chiếu đơn gốc và chỉnh sửa trước khi lưu (Human-in-the-loop - `BR-RX-001`).

---

### 1.4. Quản lý Nhóm Gia đình, Tủ thuốc Chung & Giám sát Sức khỏe (Tại tab Gia đình - `Family`)
14. **Màn hình Danh sách Nhóm Gia đình (`FamilyListScreen`)**:
    - Hiển thị danh sách tất cả các nhóm gia đình mà người dùng tham gia (Hỗ trợ tham gia đồng thời nhiều nhóm gia đình: Gia đình nhỏ, Gia đình nội, Gia đình ngoại theo `BR-FAM-005`).
    - Nút tạo nhóm gia đình mới và nút nhập mã mời tham gia gia đình (hạn 7 ngày).
15. **Màn hình Chi tiết Nhóm Gia đình (`FamilyDetailScreen`)**:
    - Danh sách thành viên trong nhóm, người phụ thuộc và trạng thái kết nối chăm sóc.
    - Nút truy cập **"Tủ thuốc chung & Giám sát Gia đình" (`SharedMedicineCabinetScreen`)**.
    - Nút tạo mã mời thành viên mới.
16. **Màn hình Tủ thuốc chung & Giám sát Sức khỏe Gia đình (`SharedMedicineCabinetScreen`)**:
    - Tủ thuốc dùng chung của riêng gia đình được chọn (`family_id`). Phân tách mạch lạc giữa Đơn thuốc dùng chung và Thuốc không kê đơn của cả nhà. Mọi thành viên đều có quyền bình đẳng xem, thêm thuốc, sửa thông tin và trừ tồn kho (`BR-FAM-001`).
    - **Khu vực Giám sát Sức khỏe Tích hợp (Tối giản & Hiện đại)**:
      * Thẻ Tuân thủ Điều trị: Hiển thị Tỷ lệ tuân thủ điều trị (%) và Chuỗi ngày Streak của người thân từ xa.
      * Banner Cảnh báo Khẩn cấp: Tự động kích hoạt khi người thân bỏ lỡ 2 cữ thuốc liên tiếp (`BR-ALT-001`) kèm nút bấm nhanh "Gọi điện ngay cho người thân".
      * Tùy chọn Nhận thông báo nhắc cữ: Nút gạt bật/tắt nhận thông báo nhắc cữ thuốc định kỳ riêng cho từng người phụ thuộc (`BR-ALT-003`).
    - **Phân khu Lịch sử Thuốc Gia đình**: Hiển thị chi tiết dòng thời gian lịch sử thêm thuốc, sửa thông tin và biến động số lượng tồn kho (+/- delta) của các thành viên gia đình cho cả thuốc kê đơn và không kê đơn (`BR-FAM-001`).

---

### 1.5. Trợ lý AI, Diễn đàn & Cài đặt
17. **Hộp thoại Cấp quyền Trợ lý AI (`AIConsentBottomSheet`)**: Tích chọn cho phép AI đọc `[ ] Tủ thuốc cá nhân`, `[ ] Đơn thuốc gần nhất` với thời hạn hiệu lực chính xác trong 24 giờ (mặc định luôn TẮT theo `BR-AI-001`).
18. **Màn hình Trò chuyện với Trợ lý AI (`AiAssistantScreen`)**: Khung chat hỏi đáp cách dùng thuốc, giải thích thuật ngữ y khoa kèm tuyên bố miễn trừ trách nhiệm y tế (`BR-AI-002`).
19. **Màn hình Diễn đàn Hỏi đáp Y tế (`CommunityScreen` - Tab Bài viết)**: Bảng tin hỏi đáp sức khỏe với các câu trả lời gắn Huy hiệu Bác sĩ Chuyên môn (Tích xanh - `UC21`, `BR-DOC-002`).
20. **Màn hình Tư vấn 1-1 với Bác sĩ (`ChatScreen`)**: Phòng chat trao đổi riêng kèm tính năng đính kèm Thẻ Đơn thuốc cụ thể (`PrescriptionCard`) vào khung chat (`BR-DOC-001`, `UC20`).
21. **Màn hình Cài đặt & Hồ sơ Cá nhân (`ProfileScreen`)**: Chuyển đổi ngôn ngữ Tiếng Việt / Tiếng Anh, cài đặt âm thanh thông báo và quản lý thông tin cá nhân.
22. **Hộp thoại Phân giải Xung đột Dữ liệu (`SyncConflictDialog`)**: Hiển thị bảng đối chiếu trực quan giữa dữ liệu trên máy và dữ liệu trên máy chủ khi phát sinh xung đột, mặc định đánh dấu gợi ý phiên bản có mốc thời gian cập nhật mới hơn (`updated_at`), đồng thời cho phép người dùng chủ động bấm chọn giữ phiên bản mong muốn (`BR-SYNC-001`).

---

## 2. Ứng dụng Di động Bác sĩ (`AdminDoctorUI` Mobile)

1. **Màn hình Trang chủ Bác sĩ (`HomeScreen`)**:
   - Thống kê các chỉ số KPI: Số lượt tư vấn đang mở, câu hỏi diễn đàn chưa trả lời, đánh giá tích cực.
   - Danh sách hoạt động gần đây và lối tắt nhanh đến các phòng chat mới.
2. **Màn hình Xác minh Hồ sơ Bác sĩ (`VerificationScreen`)**:
   - Điền số Chứng chỉ hành nghề (CCHN), nơi công tác, chuyên khoa và tải ảnh chụp giấy phép gốc.
   - Thẻ trạng thái xác minh động (`VerificationStatusCard`): Hiển thị trạng thái `none`, `pending` (thông báo hồ sơ đang được quản trị viên đối soát), `approved` (đã duyệt, cấp tích xanh), hoặc `rejected` (bị từ chối kèm lý do cụ thể do quản trị viên nhập).
3. **Màn hình Danh sách Bệnh nhân của tôi (`DoctorPatientsListScreen`)**:
   - Danh sách các bệnh nhân đã kết nối tư vấn hoặc đang trong phác đồ theo dõi sức khỏe kèm thông tin tuổi, giới tính và thời điểm tương tác gần nhất.
4. **Màn hình Chi tiết Bệnh nhân (`DoctorPatientsDetailScreen`)**:
   - Xem thông tin tóm tắt hồ sơ bệnh nhân kết nối phục vụ hỗ trợ tư vấn y tế.
5. **Màn hình Diễn đàn Y tế Bác sĩ (`ForumScreen` & `ForumDetailScreen`)**:
   - Danh sách các câu hỏi y tế cộng đồng từ người dùng; Bác sĩ gửi câu trả lời chuyên môn và hệ thống tự động gắn Huy hiệu Tích xanh "Bác sĩ Chuyên khoa" (`UC21`, `BR-DOC-002`).
6. **Màn hình Danh sách Tư vấn (`ChatListScreen`)**:
   - Danh sách các cuộc trò chuyện tư vấn 1-1 và yêu cầu kết nối tin nhắn từ bệnh nhân.
7. **Màn hình Phòng Chat Tư vấn (`ChatDetailScreen`)**:
   - Nhắn tin hướng dẫn bệnh nhân và xem Thẻ Đơn thuốc tương tác (`PrescriptionCard`) được bệnh nhân chủ động đính kèm vào phòng chat (`BR-DOC-001`, `UC20`).
8. **Màn hình Thông báo Bác sĩ (`NotificationScreen`)**:
   - Tiếp nhận thông báo đẩy khi có tin nhắn tư vấn mới hoặc kết quả phê duyệt hồ sơ từ quản trị viên.
9. **Màn hình Hồ sơ & Hướng dẫn Bác sĩ (`ProfileScreen`)**:
   - Các màn hình con: `PersonalInfoScreen` (Thông tin cá nhân), `CertificateScreen` (Chứng chỉ chuyên môn), `NotificationSettingsScreen` (Cài đặt thông báo), `DoctorGuideScreen` (Cẩm nang quy chuẩn tư vấn y khoa).
10. **Màn hình Khởi động & Giới thiệu Bác sĩ (`OnboardingWelcomeScreen`, `OnboardingFeaturesScreen`)**:
    - Giới thiệu các tiện ích kết nối bệnh nhân và tham gia diễn đàn y khoa.

---

## 3. Trang Quản trị Web (`AdminDoctorUI/admin_web`)

Trang Quản trị Web vận hành theo cấu trúc thanh điều hướng bên (Sidebar Navigation Shell - `AdminSidebar` + `AdminMainLayout`) gồm 5 phân hệ chuẩn:

1. **Màn hình Tổng quan Hệ thống (`AdminDashboardScreen`)**:
   - Thống kê các chỉ số KPI: Tổng số người dùng, Bác sĩ đã xác thực, Tỷ lệ duyệt hồ sơ, Số phiên hỏi đáp AI.
   - Biểu đồ tăng trưởng người dùng (`RegistrationChart`) và danh sách bác sĩ mới đăng ký gần đây (`RecentDoctorList`).
2. **Màn hình Xét duyệt Bác sĩ (`VerificationListScreen`)**:
   - Bảng danh sách hồ sơ chứng chỉ hành nghề của bác sĩ kèm bộ lọc trạng thái (Chờ duyệt, Đã duyệt, Bị từ chối).
   - Hộp thoại xem chi tiết chứng chỉ gốc (`VerificationDetailDialog`).
   - Thao tác phê duyệt cấp tích xanh hoặc từ chối bắt buộc mở hộp thoại nhập lý do cụ thể (`RejectReasonDialog` tuân thủ `BR-ADM-001`).
3. **Màn hình Quản lý Người dùng (`UserManagementScreen`)**:
   - Danh sách tài khoản người dùng toàn hệ thống kèm bộ lọc vai trò và trạng thái.
   - Thao tác khóa tài khoản (`disabled`) hoặc mở khóa (`active`) tài khoản vi phạm tiêu chuẩn cộng đồng (tuân thủ `BR-ADM-002`).
   - Hộp thoại thêm tài khoản (`AddUserDialog`) và chỉnh sửa thông tin tài khoản (`EditUserDialog`).
4. **Màn hình Kiểm duyệt Diễn đàn (`ForumModerationScreen`)**:
   - Danh sách các bài viết, bình luận bị người dùng báo cáo vi phạm tiêu chuẩn cộng đồng (`ReportedPostModel`).
   - Thao tác duyệt giữ lại hoặc xóa bài viết vi phạm, bảo vệ môi trường thông tin y tế lành mạnh.
5. **Màn hình Cài đặt Hệ thống (`AdminSettingsScreen`)**:
   - Quản lý danh mục chủ đề y tế trên Diễn đàn hỏi đáp (`AdminSettingsTopicsScreen`): thêm, sửa, xóa danh mục chuyên khoa.
   - Cài đặt cấu hình thông báo hệ thống (`AdminSettingsNotificationsScreen`) và thông tin hồ sơ quản trị (`AdminSettingsProfileScreen`).
