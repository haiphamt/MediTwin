# TỔNG QUAN DỰ ÁN MEDITWIN

Tài liệu này giới thiệu tổng thể về dự án **MediTwin - Nền tảng Quản lý Thuốc và Chăm sóc Sức khỏe Thông minh cho Cá nhân và Gia đình**, bao gồm bối cảnh bài toán, mục tiêu, đối tượng hướng đến và phạm vi giải pháp.

---

## 1. Bối cảnh & Bài toán thực tế

### 1.1. Thực trạng quản lý thuốc tại gia đình
- **Hồ sơ y tế phân tán**: Đơn thuốc, kết quả xét nghiệm và lịch sử điều trị của người bệnh thường nằm rải rác dưới dạng giấy tờ, hình ảnh hoặc trong sổ khám bệnh, dễ thất lạc và khó tra cứu lại khi cần.
- **Tình trạng quên hoặc nhầm lẫn thuốc**: Người cao tuổi và bệnh nhân mắc các bệnh không lây nhiễm mạn tính (tăng huyết áp, đái tháo đường...) thường phải sử dụng nhiều loại thuốc mỗi ngày, dẫn đến nguy cơ quên cữ, uống sai giờ hoặc uống trùng liều.
- **Khoảng cách trong việc chăm sóc từ xa**: Con cháu hoặc người chăm sóc không thể trực tiếp kiểm tra xem người thân ở nhà đã uống thuốc đúng giờ hay chưa, thiếu cơ chế cảnh báo tự động khi phát sinh sự cố bỏ lỡ liều.
- **Thiếu nguồn thông tin y khoa tin cậy**: Người dân khi gặp băn khoăn về cách dùng thuốc thường tra cứu trên mạng xã hội thiếu kiểm chứng, tiềm ẩn rủi ro sức khỏe.

### 1.2. Giải pháp MediTwin
MediTwin được xây dựng như một nền tảng chăm sóc sức khỏe chủ động, số hóa toàn bộ dữ liệu điều trị của cá nhân và gia đình:
- **Quản lý tủ thuốc thông minh**: Theo dõi số lượng tồn kho từng loại thuốc, cảnh báo khi sắp hết thuốc hoặc thuốc quá hạn sử dụng.
- **Lịch nhắc uống thuốc ngoại tuyến**: Nhắc nhở chính xác đúng giờ ngay cả khi không có mạng Internet.
- **Gắn kết gia đình**: Hỗ trợ người chăm sóc quản lý hộ lịch thuốc cho người già, trẻ nhỏ và tự động nhận cảnh báo khẩn cấp khi người thân quên thuốc 2 cữ liên tiếp.
- **Số hóa đơn thuốc bằng AI OCR**: Chụp ảnh đơn thuốc giấy để tự động nhận dạng và điền trước thông tin, có bước người dùng xác minh trước khi lưu.
- **Trợ lý AI & Kết nối Bác sĩ**: Trợ lý ảo giải thích thông tin thuốc từ nguồn Dược chính thống (bảo mật qua phiên cấp quyền 24 giờ) và kết nối tư vấn trực tiếp với bác sĩ chuyên khoa đã được xác thực.

---

## 2. Mục tiêu của dự án

1. **Chuẩn hóa & Tập trung hóa dữ liệu**: Lưu trữ toàn bộ tủ thuốc, đơn thuốc, lịch tiêm chủng và chỉ số sinh tồn trên một nền tảng thống nhất.
2. **Nâng cao tỷ lệ tuân thủ điều trị**: Giúp người bệnh duy trì thói quen uống thuốc đúng giờ thông qua hệ thống báo thức cục bộ và chuỗi ngày tuân thủ (Streak).
3. **Phối hợp chăm sóc gia đình**: Cho phép chia sẻ tủ thuốc dùng chung và giám sát việc dùng thuốc của người phụ thuộc từ xa.
4. **Bảo mật quyền riêng tư y tế**: Người dùng nắm toàn quyền kiểm soát dữ liệu cá nhân; Trợ lý AI chỉ được đọc thông tin khi người dùng cho phép và quyền tự động hết hạn sau 24 giờ.
5. **Đảm bảo tính sẵn sàng cao (Offline-First)**: Mọi thao tác xem tủ thuốc, xem lịch và xác nhận uống thuốc đều hoạt động mượt mà khi không có kết nối mạng.

---

## 3. Đối tượng sử dụng hệ thống

| Nhóm đối tượng | Nhu cầu chính | Ứng dụng tương ứng |
| :--- | :--- | :--- |
| **Bệnh nhân / Người dùng cá nhân** | Quản lý tủ thuốc, tạo lịch nhắc, xác nhận uống thuốc, hỏi đáp Trợ lý AI. | Ứng dụng di động `MediTwinUI` |
| **Người chăm sóc (Caregiver)** | Quản lý lịch thuốc hộ cho cha mẹ già, con nhỏ; nhận cảnh báo khẩn cấp khi người thân quên thuốc. | Ứng dụng di động `MediTwinUI` |
| **Bác sĩ chuyên khoa** | Nộp chứng chỉ hành nghề, tư vấn trực tiếp 1-1 với bệnh nhân, trả lời bài viết diễn đàn y tế. | Ứng dụng `AdminDoctorUI` (Mobile) |
| **Quản trị viên hệ thống** | Xét duyệt chứng chỉ bác sĩ (cấp tích xanh / từ chối), quản lý tài khoản người dùng, giám sát hệ thống. | Trang Quản trị Web `AdminDoctorUI/admin_web` |

---

## 4. Phạm vi chức năng của hệ thống

1. **Phân hệ Quản lý Thuốc & Tủ thuốc**: Danh mục thuốc chuẩn, thuốc tự nhập, điều chỉnh tồn kho nhanh, cảnh báo hết hạn và hết thuốc.
2. **Phân hệ Quản lý Đơn thuốc & OCR**: Lưu đơn thuốc khám bệnh, quét ảnh đơn thuốc tự động điền form, xác minh dữ liệu trước khi lưu.
3. **Phân hệ Lịch trình & Báo thức Ngoại tuyến**: Cấu hình giờ uống theo bữa ăn, báo thức chính xác trên máy, nhắc lại (Snooze).
4. **Phân hệ Nhật ký & Tuân thủ**: Ghi nhận trạng thái uống thuốc, đo lường tỷ lệ tuân thủ điều trị, tính chuỗi ngày liên tục (Streak).
5. **Phân hệ Nhóm Gia đình & Cảnh báo Khẩn cấp**: Tủ thuốc chung gia đình, quản lý người phụ thuộc, cảnh báo khi quên 2 cữ liên tiếp.
6. **Phân hệ Trợ lý Sức khỏe AI & Tư vấn Bác sĩ**: Hỏi đáp hướng dẫn thuốc với AI (cấp quyền phiên 24h), phòng chat tư vấn 1-1 với bác sĩ.
7. **Phân hệ Quản trị Web**: Cổng duyệt bác sĩ (kèm lý do bắt buộc khi từ chối), quản lý tài khoản người dùng vi phạm.
