# BẢNG THUẬT NGỮ HỆ THỐNG (SYSTEM GLOSSARY - MEDITWIN)

Tài liệu này giải thích các thuật ngữ chuyên môn Y tế, Dược học và Kỹ thuật được sử dụng thống nhất trong toàn bộ hệ sinh thái **MediTwin**.

---

## 1. Thuật ngữ Y tế & Quản lý Dược

| Thuật ngữ | Tiếng Anh / Viết tắt | Định nghĩa & Giải thích |
| :--- | :--- | :--- |
| **Tủ thuốc cá nhân** | Personal Cabinet | Danh mục các loại thuốc thuộc sở hữu riêng của một tài khoản người dùng. |
| **Tủ thuốc gia đình** | Shared Cabinet | Danh mục thuốc dùng chung giữa tất cả các thành viên trong cùng một nhóm gia đình. |
| **Thuốc danh mục chuẩn** | Catalog Drug | Thuốc được định danh chính thức trong Cơ sở dữ liệu Dược tham chiếu (có mã định danh, hoạt chất, hàm lượng). |
| **Thuốc tự nhập** | Custom Drug | Thuốc hoặc thực phẩm chức năng do người dùng tự gõ thông tin khi không tìm thấy trong danh mục chuẩn (`IsCustomDrug = true`). |
| **Đơn thuốc** | Prescription | Bản ghi thông tin khám chữa bệnh của bác sĩ, bao gồm chẩn đoán, cơ sở y tế, ngày khám và danh sách thuốc chỉ định. |
| **Số hóa OCR** | OCR Digitization | Công nghệ nhận dạng ký tự quang học giúp bóc tách thông tin từ ảnh chụp đơn thuốc giấy thành dữ liệu có cấu trúc. |
| **Kiểm duyệt bắt buộc** | Human-in-the-loop Gate | Nguyên tắc bắt buộc người dùng phải kiểm tra, chỉnh sửa và bấm lưu kết quả nhận dạng OCR trước khi ghi vào cơ sở dữ liệu. |
| **Cữ thuốc** | Dose / Intake Schedule | Một lần uống thuốc cụ thể tại một thời điểm xác định trong ngày (ví dụ: Cữ sáng lúc 08:00). |
| **Uống đúng giờ** | Taken (On-time) | Cữ thuốc được người dùng bấm xác nhận trong khoảng thời gian [-30 phút, +30 phút] so với giờ hẹn. |
| **Uống trễ** | Taken Late | Cữ thuốc được xác nhận trong khoảng (+30 phút, +120 phút] so với giờ hẹn, hoặc được xác nhận uống bù trong 48 giờ. |
| **Bỏ lỡ cữ thuốc** | Missed Dose | Cữ thuốc không có bất kỳ tương tác xác nhận nào sau 120 phút kể từ giờ hẹn. |
| **Bỏ qua cữ thuốc** | Skipped Dose | Người dùng chủ động chọn không uống cữ thuốc đó và bắt buộc phải chọn lý do hợp lệ. |
| **Tỷ lệ tuân thủ** | Adherence Rate (%) | Tỷ lệ phần trăm số cữ thuốc đã uống (đúng giờ và trễ) trên tổng số cữ cần uống theo phác đồ điều trị. |
| **Chuỗi ngày tuân thủ** | Adherence Streak | Số ngày liên tục người dùng hoàn thành 100% các cữ thuốc trong ngày mà không bị bỏ lỡ bất kỳ cữ nào. |

---

## 2. Thuật ngữ Gia đình & Phân quyền

| Thuật ngữ | Tiếng Anh / Viết tắt | Định nghĩa & Giải thích |
| :--- | :--- | :--- |
| **Quản lý gia đình** | Family Manager | Người tạo lập nhóm gia đình hoặc người làm chủ nhóm, có quyền mời/xóa thành viên và quản lý người phụ thuộc. |
| **Thành viên gia đình** | Family Member | Người tham gia nhóm gia đình, có quyền xem và cập nhật tủ thuốc dùng chung của gia đình. |
| **Người phụ thuộc** | Dependent | Thành viên gia đình không dùng điện thoại thông minh (trẻ nhỏ, người cao tuổi) cần được quản lý lịch thuốc hộ. |
| **Người chăm sóc** | Caregiver | Thành viên trong gia đình được phân quyền đại diện quản lý cữ thuốc và nhận cảnh báo khẩn cấp thay cho Người phụ thuộc. |
| **Cảnh báo khẩn cấp** | Caregiver Alert | Thông báo đẩy khẩn cấp gửi đến điện thoại Người chăm sóc khi phát hiện người thân bỏ lỡ 2 cữ thuốc liên tiếp. |
| **Thời gian chờ chống spam** | Alert Cooldown | Khoảng thời gian 4 giờ bắt buộc giữa các lần gửi cảnh báo khẩn cấp nhằm tránh làm phiền người chăm sóc. |

---

## 3. Thuật ngữ Kỹ thuật & Bảo mật

| Thuật ngữ | Tiếng Anh / Viết tắt | Định nghĩa & Giải thích |
| :--- | :--- | :--- |
| **Ngoại tuyến trước** | Offline-First | Kiến trúc ưu tiên lưu trữ và xử lý dữ liệu trực tiếp trên thiết bị (SQLite), cho phép xem và thao tác đầy đủ khi không có mạng. |
| **Đồng bộ hai chiều** | Two-way Sync | Tiến trình tự động đẩy các thay đổi từ SQLite lên máy chủ và kéo dữ liệu mới từ máy chủ về máy khi có Internet. |
| **Nhật ký thay đổi** | Sync Change Log | Bảng ghi lại mọi hành động thêm, sửa, xóa cục bộ phát sinh trong lúc thiết bị mất kết nối mạng. |
| **Báo thức chính xác** | Exact Alarm | Cơ chế đặt lịch báo thức chính xác đến từng phút của hệ điều hành di động, đảm bảo phát chuông đúng giờ. |
| **Phiên cấp quyền AI 24h** | 24-hour AI Consent Gate | Cơ chế yêu cầu người dùng chọn phạm vi dữ liệu cho phép AI đọc, quyền này có hiệu lực chính xác trong 24 giờ và tự động hết hạn. |
| **Chứng chỉ hành nghề** | Medical License (CCHN) | Giấy phép hành nghề y của Bác sĩ được Quản trị viên đối soát trước khi cấp quyền tư vấn trực tiếp trên hệ thống. |
| **Huy hiệu Xác thực** | Verification Badge | Biểu tượng Tích xanh gắn cạnh tên Bác sĩ đã được Quản trị viên phê duyệt hồ sơ chuyên môn hợp lệ. |
