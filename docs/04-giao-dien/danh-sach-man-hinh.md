# DANH SÁCH MÀN HÌNH HỆ THỐNG (SCREEN SPECIFICATIONS - MEDITWIN)

Tài liệu này liệt kê và mô tả toàn bộ danh sách các màn hình giao diện thực tế của ứng dụng **MediTwinUI** (Bệnh nhân), **AdminDoctorUI Mobile** (Bác sĩ) và **AdminDoctorUI Web** (Quản trị viên).

---

## 1. Ứng dụng Di động Bệnh nhân (MediTwinUI)

### 1.1. Khởi động & Xác thực
1. **Màn hình Chào mừng (Onboarding Screen)**: Giới thiệu các giá trị cốt lõi (Số hóa đơn thuốc, Quản lý tủ thuốc, Trợ lý AI).
2. **Màn hình Đăng nhập (Login Screen)**: Nhập số điện thoại/email và mật khẩu, hỗ trợ đăng nhập nhanh bằng sinh trắc học (vân tay/Face ID).
3. **Màn hình Đăng ký (Register Screen)**: Đăng ký tài khoản mới kèm lựa chọn vai trò Bệnh nhân.
4. **Màn hình Quên mật khẩu (Forgot Password Screen)**: Nhập email để nhận mã OTP khôi phục mật khẩu.

### 1.2. Trang chủ & Lịch uống thuốc
5. **Màn hình Trang chủ (Today View Screen)**:
   - Thẻ theo dõi tâm trạng và cảm xúc trong ngày.
   - Thẻ hiển thị Chuỗi ngày tuân thủ liên tục (`Adherence Streak`).
   - Danh sách các cữ thuốc trong ngày gom nhóm theo buổi: Sáng, Trưa, Chiều, Tối kèm nút bấm nhanh "Đã uống" / "Bỏ qua".
6. **Màn hình Chi tiết Cữ thuốc (Intake Detail Dialog)**: Xem thông tin loại thuốc, liều lượng, hướng dẫn uống trước/sau ăn và nút xác nhận uống bù.
7. **Màn hình Tạo Lịch uống mới (Schedule Create Screen)**: Chọn thuốc từ tủ, cấu hình tần suất (hàng ngày/cách ngày/thứ trong tuần), cài đặt khung giờ và khoảng cách cữ.

### 1.3. Quản lý Tủ thuốc & Đơn thuốc
8. **Màn hình Danh sách Tủ thuốc (Medicine List Screen)**:
   - Bộ lọc tab: "Tủ thuốc cá nhân" và "Tủ thuốc gia đình".
   - Danh sách thẻ thuốc kèm bộ tăng giảm tồn kho nhanh `[-] Số lượng [+]` và nhãn cảnh báo hết hạn/hết thuốc.
9. **Màn hình Thêm thuốc mới (Add Medicine Screen)**: Ô tìm kiếm gợi ý từ danh mục chuẩn, chế độ tự nhập thuốc ngoài danh mục, nhập số lượng ban đầu và hạn dùng.
10. **Hộp thoại Nhập thêm thuốc nhanh (Add Stock Bottom Sheet)**: Các nút chọn nhanh +5, +10, +20 viên để cộng dồn tồn kho.
11. **Màn hình Danh sách Đơn thuốc (Prescription List Screen)**: Danh sách các đơn thuốc khám bệnh phân theo đợt điều trị.
12. **Màn hình Quét ảnh Đơn thuốc (OCR Camera Screen)**: Chụp ảnh đơn thuốc giấy hoặc chọn ảnh từ thư viện.
13. **Màn hình Xác minh Kết quả OCR (OCR Review Screen)**: Biểu mẫu điền sẵn dữ liệu bóc tách từ ảnh để người dùng đối chiếu đơn gốc trước khi lưu.

### 1.4. Hồ sơ Sức khỏe & Nhóm Gia đình
14. **Màn hình Hồ sơ Sức khỏe (Health Profile Screen)**: Quản lý chỉ số sinh tồn (huyết áp, đường huyết, cân nặng), lịch tiêm chủng và kết quả xét nghiệm.
15. **Màn hình Quản lý Nhóm Gia đình (Family Screen)**:
    - Danh sách các thành viên trong gia đình.
    - Hồ sơ Người phụ thuộc (trẻ nhỏ, người già) và chỉ định Người chăm sóc (`Caregiver`).
    - Nút tạo mã mời và chia sẻ liên kết tham gia nhóm.
16. **Màn hình Giám sát Sức khỏe Gia đình (Family Monitor Screen)**: Xem tỷ lệ tuân thủ điều trị của người thân và nhận cảnh báo khẩn cấp khi người thân quên thuốc.

### 1.5. Trợ lý AI, Cộng đồng & Cài đặt
17. **Hộp thoại Cấp quyền Trợ lý AI (AI Consent Bottom Sheet)**: Tích chọn cho phép AI đọc Tủ thuốc hoặc Đơn thuốc với thời hạn 24 giờ.
18. **Màn hình Trò chuyện với Trợ lý AI (AI Chat Screen)**: Khung chat hỏi đáp cách dùng thuốc, giải thích thuật ngữ y khoa kèm tuyên bố miễn trừ y tế.
19. **Màn hình Diễn đàn Hỏi đáp Y tế (Community Feed Screen)**: Bảng tin hỏi đáp sức khỏe với các câu trả lời gắn Huy hiệu Bác sĩ Xác thực.
20. **Màn hình Tư vấn 1-1 với Bác sĩ (Doctor Chat Screen)**: Phòng chat trao đổi riêng kèm tính năng đính kèm Thẻ Đơn thuốc vào khung chat.
21. **Màn hình Cài đặt & Hồ sơ Cá nhân (Settings Screen)**: Chuyển đổi ngôn ngữ Tiếng Việt / Tiếng Anh, cài đặt âm thanh thông báo và quản lý thông tin cá nhân.

---

## 2. Ứng dụng Di động Bác sĩ (AdminDoctorUI Mobile)

1. **Màn hình Nộp Hồ sơ Bác sĩ (Doctor Verification Screen)**: Điền số Chứng chỉ hành nghề (CCHN), nơi công tác, chuyên khoa và tải ảnh chụp giấy phép.
2. **Màn hình Chờ Duyệt (Pending Verification Screen)**: Thông báo hồ sơ đang được quản trị viên đối soát.
3. **Màn hình Danh sách Tư vấn (Doctor Consultation List Screen)**: Danh sách các cuộc trò chuyện và yêu cầu tư vấn từ bệnh nhân.
4. **Màn hình Phòng Chat Tư vấn (Doctor Chat Conversation Screen)**: Nhắn tin hướng dẫn bệnh nhân và xem Thẻ Đơn thuốc được bệnh nhân đính kèm.

---

## 3. Trang Quản trị Web (Admin Web Portal)

1. **Bảng điều khiển Tổng quan (Dashboard Overview Screen)**:
   - Các thẻ KPI: Tổng số người dùng, số lượng bác sĩ đã duyệt, số đơn thuốc được số hóa, tỷ lệ tuân thủ trung bình toàn hệ thống.
   - Biểu đồ tăng trưởng người dùng đăng ký mới theo thời gian.
2. **Màn hình Xét duyệt Bác sĩ (Doctor Verification Management Screen)**:
   - Bảng danh sách hồ sơ bác sĩ chờ duyệt.
   - Xem ảnh phóng to chứng chỉ hành nghề.
   - Nút Phê duyệt (cấp tích xanh) và Nút Từ chối (mở hộp thoại bắt buộc nhập lý do từ chối).
3. **Màn hình Quản lý Tài khoản Người dùng (User Management Screen)**: Danh sách tài khoản, bộ lọc trạng thái và nút thao tác Khóa / Mở khóa tài khoản.
4. **Màn hình Cài đặt Quản trị (Admin Settings Screen)**: Quản lý thông tin quản trị viên và cấu hình danh mục hệ thống.
