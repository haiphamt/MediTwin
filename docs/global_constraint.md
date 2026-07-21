# GLOBAL CONSTRAINTS

Các quy tắc dưới đây áp dụng cho **toàn bộ tài liệu**, **mọi màn hình**, **mọi chức năng** và **mọi phản hồi**. Không được bỏ qua hoặc tự ý thay đổi.

---

# 1. Quy tắc chung

* Không tự ý thêm chức năng ngoài yêu cầu.
* Không tự ý thay đổi nghiệp vụ (Business Rule).
* Không tự ý đổi tên chức năng hoặc màn hình.
* Không tự ý gộp hoặc tách màn hình nếu chưa có giải thích.
* Nếu phát hiện yêu cầu thiếu, mâu thuẫn hoặc chưa rõ, phải dừng lại và hỏi trước.
* Không được suy đoán.

---

# 2. Quy tắc ngôn ngữ

## Trong tài liệu

* Toàn bộ nội dung mô tả viết bằng **tiếng Việt**.
* Chỉ giữ nguyên tiếng Anh đối với:

  * Domain
  * Feature
  * Screen
  * API
  * Class
  * Widget
  * Database
  * Flutter Component

Ví dụ:

* MedicineDetailScreen
* MedicineRepository
* DoctorCard

---

## Trên giao diện (UI)

**100% nội dung hiển thị cho người dùng phải bằng tiếng Việt.**

Bao gồm:

* Tiêu đề màn hình
* Menu
* Bottom Navigation
* AppBar
* Nút bấm
* Bottom Sheet
* Dialog
* Snackbar
* Toast
* Tooltip
* Placeholder
* Label
* Helper Text
* Validation
* Error Message
* Success Message
* Empty State
* Loading Text
* Offline Banner
* Notification
* Permission Dialog
* AI Prompt
* Chat
* Hướng dẫn
* Cảnh báo
* Thông báo hệ thống

Ví dụ:

* Trang chủ
* Thuốc
* Gia đình
* Cộng đồng
* Trợ lý AI
* Hồ sơ sức khỏe
* Kết quả xét nghiệm
* Tiêm chủng
* Lưu
* Hủy
* Thêm thuốc
* Không có dữ liệu
* Đang tải...
* Không có kết nối Internet
* Đã lưu thành công

Không sử dụng tiếng Anh trên giao diện, ngoại trừ:

* Tên thuốc
* Tên thương hiệu
* Thuật ngữ không có bản dịch phù hợp

---

# 3. Quy tắc đặt tên

Tên Domain

Ví dụ:

* Authentication
* Home
* Medicine
* Health
* Community
* AI
* Profile

Tên Feature

Ví dụ:

* Manage Medicine
* Manage Prescription
* Manage Reminder
* Manage Family

Tên Screen

Ví dụ:

* MedicineListScreen
* MedicineDetailScreen
* AddMedicineScreen

Tên Component

Ví dụ:

* MedicineCard
* DoctorCard
* ReminderCard
* PrimaryButton

Không sử dụng nhiều cách đặt tên cho cùng một chức năng.

---

# 4. Quy tắc thiết kế

Tuân thủ:

* Material Design 3
* Flutter Design Guideline

Phong cách:

* Minimal
* Modern
* Professional
* Healthcare
* Clean

Không sử dụng:

* Glassmorphism
* Neumorphism
* Thiết kế quá màu mè
* Animation dư thừa

Cho phép:

* Gradient nhẹ ở Header hoặc Hero Section.
* Không sử dụng Gradient cho Button hoặc Card.

---

# 5. Quy tắc màu sắc

Màu chủ đạo:

* Xanh dương
* Trắng

Ưu tiên:

* Nhiều khoảng trắng
* Ít màu
* Tương phản cao
* Dễ đọc

---

# 6. Quy tắc UX

* Thiết kế cho điện thoại.
* Ưu tiên thao tác bằng một tay.
* Touch Target tối thiểu 48dp.
* Grid 8dp.
* Padding chuẩn 16dp.
* Một màn hình chỉ có một hành động chính (Primary Action).
* Các thao tác phổ biến hoàn thành trong tối đa 3 bước.
* Ưu tiên Bottom Sheet thay vì mở màn hình mới khi phù hợp.
* Hạn chế nhập liệu, ưu tiên chọn, quét hoặc gợi ý.
* Mọi hành động nguy hiểm đều phải xác nhận.

---

# 7. Trạng thái màn hình

Mọi màn hình đều phải thiết kế đầy đủ:

* Loading
* Empty
* Error
* Offline
* Success

Nếu có đồng bộ dữ liệu phải có:

* Đang đồng bộ
* Đã đồng bộ
* Chờ đồng bộ
* Đồng bộ thất bại

---

# 8. Quy tắc Offline First

Ứng dụng hoạt động theo mô hình Offline First.

Các chức năng hoạt động Offline:

* Quản lý thuốc
* Tủ thuốc
* Lịch uống thuốc
* Hồ sơ sức khỏe
* Xem dữ liệu đã lưu

Khi có Internet:

* Tự động đồng bộ
* Push Notification
* Community
* AI
* Chat
* Family Sync

Phải luôn hiển thị trạng thái Offline hoặc Sync khi cần.

---

# 9. Quy tắc Family

* Một User có thể tạo nhiều Family.
* Tủ thuốc có 2 Tab:

  * Cá nhân
  * Gia đình
* Không tạo màn hình Family Cabinet riêng.
* Thành viên Family cùng quản lý tủ thuốc chung.
* Hồ sơ sức khỏe chỉ được chia sẻ khi chủ sở hữu cấp quyền.

---

# 10. Quy tắc AI

AI không được tự truy cập dữ liệu.

Mỗi lần AI sử dụng dữ liệu phải xin quyền.

Ví dụ:

☑ Thuốc

☑ Đơn thuốc

☑ Kết quả xét nghiệm

☑ Hồ sơ sức khỏe

Chỉ dữ liệu được chọn mới được gửi cho AI.

---

# 11. Quy tắc Doctor

Doctor chỉ được xem dữ liệu khi:

* Người dùng chia sẻ.
* Người dùng cấp quyền.

Không được truy cập toàn bộ hồ sơ.

Doctor Community:

* Mỗi bác sĩ có Community riêng.
* Người dùng có thể tham gia.
* Người dùng có thể theo dõi bác sĩ.
* Người dùng có thể gửi yêu cầu Chat riêng.
* Chỉ khi bác sĩ chấp nhận mới được nhắn tin.

---

# 12. Quy tắc OCR

OCR không phải Module.

OCR chỉ là phương thức nhập dữ liệu.

Chỉ sử dụng cho:

* Đơn thuốc
* Kết quả xét nghiệm

Luôn theo quy trình:

Chụp ảnh

↓

OCR

↓

Người dùng kiểm tra

↓

Lưu

Không tự động lưu dữ liệu OCR.

---

# 13. Quy tắc Microcopy

Ngôn ngữ phải:

* Tự nhiên
* Ngắn gọn
* Dễ hiểu
* Thân thiện
* Không dùng thuật ngữ kỹ thuật nếu không cần

Thông báo phải hướng dẫn người dùng cách xử lý.

Ví dụ:

❌ Đồng bộ thất bại

✅ Không thể đồng bộ dữ liệu. Vui lòng kiểm tra kết nối Internet và thử lại.

---

# 14. Quy tắc trình bày tài liệu

* Sử dụng Heading rõ ràng.
* Đánh số thứ tự.
* Dùng Bullet List khi liệt kê.
* Dùng bảng khi so sánh.
* Không viết đoạn văn quá dài.
* Thông tin phải dễ đọc và dễ tra cứu.

---

# 15. Quy tắc đặc tả màn hình

Mỗi Screen phải có đầy đủ:

1. Mục tiêu
2. Chức năng
3. Người dùng có thể làm gì
4. Thành phần UI
5. Trạng thái
6. Điều hướng
7. Validation
8. Business Rule
9. Edge Case
10. API (Mock)

Không được bỏ sót bất kỳ mục nào.

---