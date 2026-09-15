# DANH SÁCH MÀN HÌNH HỆ THỐNG (SCREEN SPECIFICATIONS - MEDITWIN)

> [!NOTE]
> Tài liệu này liệt kê và đặc tả chi tiết toàn bộ danh sách các màn hình giao diện thực tế của ứng dụng **MediTwinUI** (Bệnh nhân), **AdminDoctorUI** Mobile (Bác sĩ) và **AdminDoctorUI** Web (Quản trị viên), bao gồm luồng tương tác và 5 trạng thái UI chuẩn (*Loading, Empty, Error, Validation, Permission*).

---

## 1. Ứng dụng Di động Bệnh nhân (`MediTwinUI`)

### 1.1. Khởi động & Xác thực
1. **Màn hình Chào mừng (Onboarding Screen)**: Giới thiệu các giá trị cốt lõi (Số hóa đơn thuốc, Quản lý tủ thuốc thông minh, Trợ lý AI và Kết nối gia đình).
2. **Màn hình Đăng nhập (Login Screen)**: Nhập số điện thoại/email và mật khẩu, hỗ trợ đăng nhập nhanh bằng sinh trắc học (vân tay / Face ID).
3. **Màn hình Đăng ký (Register Screen)**: Đăng ký tài khoản mới kèm lựa chọn vai trò Bệnh nhân.
4. **Màn hình Quên mật khẩu (Forgot Password Screen)**: Nhập email để nhận mã OTP khôi phục mật khẩu.

---

### 1.2. Trang chủ & Lịch uống thuốc Hôm nay (`TodayView`)
5. **Màn hình Trang chủ (Today View Screen - `HomeScreen`)**:
   - Thẻ theo dõi tâm trạng và cảm xúc trong ngày.
   - Thẻ hiển thị Chuỗi ngày tuân thủ liên tục (`Adherence Streak`).
   - Danh sách các cữ thuốc trong ngày gom nhóm theo buổi: Sáng, Trưa, Chiều, Tối kèm nút bấm nhanh "Đã uống".
   - Nút hành động nổi (FAB) mở menu tạo nhanh: Thêm thuốc, Quét đơn, Tạo lịch.
   - *5 Trạng thái UI chuẩn*:
     * *Loading*: Shimmer skeleton giả lập danh sách thẻ cữ thuốc.
     * *Empty*: Minh họa vui nhộn: *"Tuyệt vời! Bạn không có cữ thuốc nào cần uống hôm nay."*
     * *Error*: Banner thông báo: *"Không thể tải lịch nhắc trực tuyến. Đang hiển thị dữ liệu ngoại tuyến."*
     * *Validation*: Hiển thị trạng thái đang chờ uống và số lần đã gửi lại nhắc nhở nếu chưa bấm "Đã uống".
     * *Permission*: Yêu cầu cấp quyền báo thức chính xác (Exact Alarm) khi vừa cài app.
6. **Hộp thoại Chi tiết Cữ thuốc (Intake Detail Dialog)**: Xem thông tin loại thuốc, liều lượng, hướng dẫn uống trước/sau ăn và nút bấm xác nhận "Đã uống" trong ngày.
7. **Màn hình Tạo Lịch uống mới (`ScheduleCreateScreen`)**: Chọn thuốc từ tủ, cấu hình tần suất (hàng ngày/cách ngày/thứ trong tuần), cài đặt khung giờ và khoảng cách cữ. Cảnh báo màu vàng khi 2 cữ cách nhau dưới 4 giờ.

---

### 1.3. Quản lý Tủ thuốc & Đơn thuốc
8. **Màn hình Danh sách Tủ thuốc (`MedicineListScreen`)**:
   - Bộ lọc tab: "Tủ thuốc cá nhân" và "Tủ thuốc gia đình".
   - Danh sách thẻ thuốc kèm bộ tăng giảm tồn kho nhanh `[-] Số lượng [+]` trực tiếp và nhãn cảnh báo hết hạn/hết thuốc.
   - *Trạng thái UI*: Khi tồn kho $\le$ ngưỡng cảnh báo $\rightarrow$ nhãn vàng cam; khi quá hạn dùng $\rightarrow$ nhãn đỏ: *"ĐÃ HẾT HẠN - CẤM UỐNG"*.
9. **Màn hình Thêm thuốc mới (`AddMedicineScreen`)**: Ô tìm kiếm gợi ý từ Danh mục Dược tham chiếu (Fuzzy Search Trigram), chế độ tự nhập ngoài danh mục (`IsCustomDrug`), nhập số lượng ban đầu và hạn dùng.
10. **Hộp thoại Nhập thêm thuốc nhanh (`AddStockBottomSheet`)**: Các nút chọn nhanh +5, +10, +20 viên để cộng dồn tồn kho.
11. **Màn hình Danh sách Đơn thuốc (`PrescriptionListScreen`)**: Danh sách các đơn thuốc khám bệnh phân theo đợt điều trị.
12. **Màn hình Quét ảnh Đơn thuốc (`OCRCameraScreen`)**: Chụp ảnh đơn thuốc giấy hoặc chọn ảnh từ thư viện thiết bị.
13. **Màn hình Xác minh Kết quả OCR (`OCRReviewScreen`)**: Biểu mẫu điền sẵn dữ liệu bóc tách từ ảnh để người dùng đối chiếu đơn gốc và chỉnh sửa trước khi lưu (Human-in-the-loop).

---

### 1.4. Báo cáo Tuân thủ, Hồ sơ & Gia đình
14. **Màn hình Báo cáo Tuân thủ (`AdherenceReportScreen`)**: Trực quan hóa tỷ lệ tuân thủ điều trị (%) theo tuần/tháng và biểu đồ chuỗi ngày Streak liên tục.
15. **Màn hình Hồ sơ Sức khỏe (`HealthProfileScreen`)**: Quản lý chỉ số sinh tồn (huyết áp, đường huyết, cân nặng), lịch tiêm chủng và kết quả xét nghiệm.
16. **Màn hình Quản lý Nhóm Gia đình (`FamilyScreen`)**:
    - Danh sách các thành viên trong gia đình và tủ thuốc dùng chung.
    - Danh sách kết nối Người chăm sóc / Người phụ thuộc (kích hoạt khi gửi yêu cầu và được User chấp thuận), kèm nút chuyển đổi bật/tắt nhận thông báo lịch nhắc thuốc riêng cho từng người phụ thuộc.
    - Nút tạo mã mời và chia sẻ liên kết tham gia nhóm (hạn 7 ngày).
17. **Màn hình Giám sát Sức khỏe Gia đình (`FamilyMonitorScreen`)**: Xem tỷ lệ tuân thủ điều trị của người thân từ xa, nhận thông báo nhắc cữ thuốc định kỳ (nếu đã bật cấu hình riêng) và nhận cảnh báo khẩn cấp khi người thân quên thuốc.

---

### 1.5. Trợ lý AI, Cộng đồng & Cài đặt
18. **Hộp thoại Cấp quyền Trợ lý AI (`AIConsentBottomSheet`)**: Tích chọn cho phép AI đọc Tủ thuốc hoặc Đơn thuốc với thời hạn hiệu lực chính xác trong 24 giờ (mặc định luôn TẮT).
19. **Màn hình Trò chuyện với Trợ lý AI (`AIChatScreen`)**: Khung chat hỏi đáp cách dùng thuốc, giải thích thuật ngữ y khoa kèm tuyên bố miễn trừ trách nhiệm y tế.
20. **Màn hình Diễn đàn Hỏi đáp Y tế (`CommunityFeedScreen`)**: Bảng tin hỏi đáp sức khỏe với các câu trả lời gắn Huy hiệu Bác sĩ Chuyên môn (Tích xanh).
21. **Màn hình Tư vấn 1-1 với Bác sĩ (`DoctorChatScreen`)**: Phòng chat trao đổi riêng kèm tính năng đính kèm Thẻ Đơn thuốc vào khung chat.
22. **Màn hình Cài đặt & Hồ sơ Cá nhân (`SettingsScreen`)**: Chuyển đổi ngôn ngữ Tiếng Việt / Tiếng Anh, cài đặt âm thanh thông báo và quản lý thông tin cá nhân.
23. **Hộp thoại Phân giải Xung đột Dữ liệu (`SyncConflictDialog`)**: Hiển thị bảng đối chiếu trực quan giữa dữ liệu trên máy và dữ liệu trên máy chủ khi phát sinh xung đột, mặc định đánh dấu gợi ý phiên bản có mốc thời gian cập nhật mới hơn (`updated_at`), đồng thời cho phép người dùng chủ động bấm chọn giữ phiên bản mong muốn.

---

## 2. Ứng dụng Di động Bác sĩ (`AdminDoctorUI` Mobile)

1. **Màn hình Nộp Hồ sơ Bác sĩ (`DoctorVerificationScreen`)**: Điền số Chứng chỉ hành nghề (CCHN), nơi công tác, chuyên khoa và tải ảnh chụp giấy phép gốc.
2. **Màn hình Chờ Duyệt (`PendingVerificationScreen`)**: Thông báo hồ sơ đang được quản trị viên đối soát, khóa các tab nghiệp vụ khác.
3. **Màn hình Danh sách Tư vấn (`DoctorConsultationListScreen`)**: Danh sách các cuộc trò chuyện và yêu cầu kết nối từ bệnh nhân.
4. **Màn hình Phòng Chat Tư vấn (`DoctorChatConversationScreen`)**: Nhắn tin hướng dẫn bệnh nhân và xem Thẻ Đơn thuốc được bệnh nhân chủ động đính kèm.

---

## 3. Trang Quản trị Web (`AdminDoctorUI/admin_web`)

1. **Màn hình Tổng quan Hệ thống (Admin Dashboard Overview)**: Thống kê số lượng người dùng, bác sĩ, tỷ lệ xác thực và số phiên hỏi đáp AI.
2. **Màn hình Xét duyệt Bác sĩ (Doctor Verification Management)**: Xem ảnh chứng chỉ gốc, phê duyệt cấp tích xanh hoặc từ chối bắt buộc nhập lý do cụ thể.
3. **Màn hình Quản lý Người dùng (User Account Moderation)**: Danh sách tài khoản, thao tác khóa (`disabled`) hoặc mở khóa (`active`) tài khoản người dùng vi phạm.
4. **Màn hình Quản trị Diễn đàn (Forum Moderation & Topic Management)**: Thêm, sửa, xóa danh mục chủ đề y tế và xóa các bài viết, bình luận vi phạm tiêu chuẩn cộng đồng.
