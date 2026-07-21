# 🩺 MediAdmin

> **MediAdmin** là ứng dụng chăm sóc sức khỏe cá nhân và gia đình, giúp người dùng quản lý thuốc, đơn thuốc, lịch uống thuốc, lịch tiêm, kết quả xét nghiệm và hồ sơ sức khỏe trên một nền tảng thống nhất.

MediAdmin được phát triển theo định hướng **Offline First**, cho phép người dùng sử dụng các chức năng quan trọng ngay cả khi không có kết nối Internet, đồng thời hỗ trợ đồng bộ dữ liệu khi có mạng.

---

# 📖 Giới thiệu

Trong quá trình khám và điều trị, mỗi người thường phải quản lý rất nhiều loại thông tin như:

- Đơn thuốc
- Thuốc đang sử dụng
- Lịch uống thuốc
- Lịch tiêm chủng
- Kết quả xét nghiệm
- Hồ sơ sức khỏe

Phần lớn các dữ liệu này thường được lưu trữ rời rạc dưới dạng giấy tờ hoặc hình ảnh, gây khó khăn trong việc tra cứu và theo dõi lâu dài.

MediAdmin hướng đến việc tập trung toàn bộ dữ liệu sức khỏe vào một ứng dụng duy nhất, giúp người dùng chủ động hơn trong việc chăm sóc sức khỏe của bản thân và gia đình.

---

# ✨ Tính năng

## 💊 Quản lý thuốc

- Thêm thuốc thủ công
- Quét đơn thuốc bằng OCR
- Chỉnh sửa thông tin sau khi OCR
- Quản lý thuốc cá nhân
- Quản lý tủ thuốc gia đình
- Theo dõi trạng thái thuốc

---

## ⏰ Nhắc uống thuốc

- Tạo lịch uống thuốc
- Local Notification
- Xác nhận đã uống
- Theo dõi lịch sử sử dụng thuốc

---

## 💉 Quản lý lịch tiêm

- Thêm lịch tiêm
- Nhắc lịch tiêm
- Theo dõi lịch sử tiêm

---

## 🧪 Quản lý kết quả xét nghiệm

- Lưu kết quả xét nghiệm
- OCR nhận diện phiếu xét nghiệm
- Chỉnh sửa dữ liệu sau OCR
- Theo dõi lịch sử xét nghiệm

---

## ❤️ Hồ sơ sức khỏe

Lưu trữ các thông tin:

- Thông tin cá nhân
- Chiều cao
- Cân nặng
- Nhóm máu
- Dị ứng
- Bệnh nền
- Thông tin sức khỏe khác

---

## 🔍 Tra cứu thuốc

Tra cứu:

- Công dụng
- Thành phần
- Liều dùng
- Tác dụng phụ
- Chống chỉ định

---

## 🤖 AI Assistant

AI hỗ trợ:

- Phân tích đơn thuốc
- Giải thích kết quả xét nghiệm
- Tóm tắt hồ sơ sức khỏe
- Trả lời câu hỏi sức khỏe

> AI chỉ được phép sử dụng dữ liệu mà người dùng đồng ý chia sẻ.

---

## 👨‍👩‍👧 Family

Cho phép chăm sóc sức khỏe theo mô hình gia đình.

Mỗi người dùng có thể:

- Tạo nhiều Family
- Tham gia nhiều Family

Mỗi Family có:

- Tủ thuốc chung
- Danh sách thành viên

Mỗi User có:

- Tủ thuốc cá nhân
- Hồ sơ sức khỏe riêng

---

## 🌍 Community

- Đăng bài viết
- Bình luận
- Hỏi đáp sức khỏe
- Chia sẻ kinh nghiệm
- Bác sĩ đã xác minh có huy hiệu riêng

---

# 👥 Vai trò người dùng

## User

- Quản lý dữ liệu sức khỏe
- Quản lý thuốc
- AI Assistant
- Community
- Family

---

## Family Manager

Ngoài quyền của User còn có:

- Tạo Family
- Đổi tên Family
- Mời thành viên
- Xóa thành viên
- Chuyển quyền quản lý

---

## Family Member

- Quản lý dữ liệu cá nhân
- Tham gia Family
- Chia sẻ dữ liệu theo quyền

---

## Doctor

- Tài khoản đã xác minh
- Trả lời Community
- Đăng bài chuyên môn
- Xem dữ liệu khi được người dùng cấp quyền

---

## Admin

- Quản lý người dùng
- Xác minh bác sĩ
- Kiểm duyệt nội dung
- Xử lý báo cáo

---

# 🔐 Quyền riêng tư

MediAdmin được thiết kế với nguyên tắc:

- Người dùng là chủ sở hữu dữ liệu.
- Family không thể xem dữ liệu nếu chưa được cấp quyền.
- Doctor không thể xem hồ sơ nếu chưa được cho phép.
- Người dùng có thể thu hồi quyền chia sẻ bất cứ lúc nào.

---

# 🤖 AI Privacy

AI không được truy cập dữ liệu mặc định.

Khi người dùng sử dụng AI, ứng dụng sẽ yêu cầu lựa chọn dữ liệu được phép sử dụng.

Ví dụ:

- ☑ Đơn thuốc
- ☑ Kết quả xét nghiệm
- ☑ Dị ứng
- ☑ Bệnh nền

AI chỉ xử lý đúng những dữ liệu được chọn.

Sau khi hoàn thành phiên làm việc:

- Quyền truy cập hết hiệu lực.
- AI không lưu dữ liệu.
- Không sử dụng lại ở các lần hỏi sau.

---

# 📱 Offline First

## Có thể sử dụng khi Offline

- Quản lý thuốc
- Quản lý đơn thuốc
- Quản lý lịch uống thuốc
- Quản lý lịch tiêm
- Hồ sơ sức khỏe
- Kết quả xét nghiệm
- Local Notification

---

## Cần Internet

- Đồng bộ dữ liệu
- AI Assistant
- OCR
- Community
- Family
- Push Notification
- Tra cứu thuốc trực tuyến

---

# 🔄 Đồng bộ dữ liệu

MediAdmin được thiết kế theo mô hình **Offline First**.

Khi thiết bị có kết nối Internet, dữ liệu sẽ được đồng bộ.

Trong trường hợp xảy ra xung đột:

- Hệ thống sẽ merge theo từng trường dữ liệu.
- Nếu cùng chỉnh sửa một trường trên nhiều thiết bị, người dùng sẽ được yêu cầu chọn phiên bản muốn giữ.

---

# 🎯 Định hướng phát triển

- Hỗ trợ đồng bộ dữ liệu giữa nhiều thiết bị.
- Tích hợp AI hỗ trợ chăm sóc sức khỏe.
- Hoàn thiện OCR cho đơn thuốc và xét nghiệm.
- Phát triển cộng đồng kết nối người dùng với bác sĩ.
- Mở rộng hệ sinh thái chăm sóc sức khỏe gia đình.

---

# 📌 Nguyên tắc thiết kế

- Offline First
- User Owns Data
- Privacy by Default
- Explicit Permission
- AI is Assistant, not Doctor
- Family-based Healthcare

---

# 📄 License

Dự án được phát triển phục vụ mục đích học tập, nghiên cứu và phát triển sản phẩm.