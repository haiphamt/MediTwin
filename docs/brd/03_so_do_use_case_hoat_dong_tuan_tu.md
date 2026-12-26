# 3 (tiếp). Sơ đồ Use Case, hoạt động và tuần tự

Nguồn: `docs/so-do/` (PlantUML) và `docs/so-do/MediTwin.mdj` (StarUML). Sơ đồ hoạt động chia làn theo tác nhân, hệ thống,
dữ liệu; sơ đồ tuần tự theo mức Boundary – Control – Entity. UC23 là **thiết kế mục tiêu**.

## 3.4. Sơ đồ Use Case

![Hình 3.1. Use Case tổng quát](../hinh/brd/02_uc_tong_quat.png)

*Hình 3.1. Use Case tổng quát*

![Hình 3.2. Use Case phân hệ Tủ thuốc và đơn thuốc](../hinh/brd/02_uc_tu_thuoc.png)

*Hình 3.2. Use Case phân hệ Tủ thuốc và đơn thuốc*

![Hình 3.3. Use Case phân hệ Lịch uống và tuân thủ](../hinh/brd/02_uc_lich_uong.png)

*Hình 3.3. Use Case phân hệ Lịch uống và tuân thủ*

![Hình 3.4. Use Case phân hệ Tài khoản và hồ sơ](../hinh/brd/02_uc_tai_khoan.png)

*Hình 3.4. Use Case phân hệ Tài khoản và hồ sơ*

![Hình 3.5. Use Case phân hệ Gia đình và chăm sóc](../hinh/brd/02_uc_gia_dinh.png)

*Hình 3.5. Use Case phân hệ Gia đình và chăm sóc*

![Hình 3.6. Use Case phân hệ AI, tư vấn và diễn đàn](../hinh/brd/02_uc_ai_cong_dong.png)

*Hình 3.6. Use Case phân hệ AI, tư vấn và diễn đàn*

![Hình 3.7. Use Case phân hệ Quản trị](../hinh/brd/02_uc_quan_tri.png)

*Hình 3.7. Use Case phân hệ Quản trị*

## 3.5. Sơ đồ hoạt động và tuần tự theo Use Case

### 3.5.1. UC01 – Quản lý tủ thuốc

![Hình 3.8. Hoạt động – Quản lý tủ thuốc](../hinh/brd/03_hd_uc01.png)

*Hình 3.8. Hoạt động – Quản lý tủ thuốc*

Màn hình đọc thẳng SQLite nên không phụ thuộc mạng.

![Hình 3.9. Tuần tự – Quản lý tủ thuốc](../hinh/brd/04_sd_uc01.png)

*Hình 3.9. Tuần tự – Quản lý tủ thuốc*

Số tồn là tổng các biến động (view current_stock), không phải một cột sửa trực tiếp.

### 3.5.2. UC02 – Thêm thuốc vào tủ

![Hình 3.10. Hoạt động – Thêm thuốc vào tủ](../hinh/brd/03_hd_uc02.png)

*Hình 3.10. Hoạt động – Thêm thuốc vào tủ*

Nhánh trùng tên chỉ thêm biến động, không tạo lô mới.

![Hình 3.11. Tuần tự – Thêm thuốc vào tủ](../hinh/brd/04_sd_uc02.png)

*Hình 3.11. Tuần tự – Thêm thuốc vào tủ*

Lô, biến động và lịch dùng chung một mã nên nhắc thuốc trừ đúng lô.

### 3.5.3. UC03 – Cập nhật tồn kho

![Hình 3.12. Hoạt động – Cập nhật tồn kho](../hinh/brd/03_hd_uc03.png)

*Hình 3.12. Hoạt động – Cập nhật tồn kho*

Kiểm tra tồn âm trước khi ghi.

![Hình 3.13. Tuần tự – Cập nhật tồn kho](../hinh/brd/04_sd_uc03.png)

*Hình 3.13. Tuần tự – Cập nhật tồn kho*

Mỗi thay đổi là một dòng insert, giữ được lịch sử.

### 3.5.4. UC04 – Xóa thuốc

![Hình 3.14. Hoạt động – Xóa thuốc](../hinh/brd/03_hd_uc04.png)

*Hình 3.14. Hoạt động – Xóa thuốc*

Chỉ cữ tương lai bị hủy để không làm sai tỷ lệ tuân thủ.

![Hình 3.15. Tuần tự – Xóa thuốc](../hinh/brd/04_sd_uc04.png)

*Hình 3.15. Tuần tự – Xóa thuốc*

Toàn bộ thao tác nằm trong một giao dịch SQLite.

### 3.5.5. UC05 – Xem đơn thuốc

![Hình 3.16. Hoạt động – Xem đơn thuốc](../hinh/brd/03_hd_uc05.png)

*Hình 3.16. Hoạt động – Xem đơn thuốc*

Đơn và thuốc ghép theo prescription_id.

![Hình 3.17. Tuần tự – Xem đơn thuốc](../hinh/brd/04_sd_uc05.png)

*Hình 3.17. Tuần tự – Xem đơn thuốc*

Không có lời gọi mạng.

### 3.5.6. UC06 – Quét đơn thuốc (OCR)

![Hình 3.18. Hoạt động – Quét đơn thuốc (OCR)](../hinh/brd/03_hd_uc06.png)

*Hình 3.18. Hoạt động – Quét đơn thuốc (OCR)*

Ảnh và kết quả đọc không được lưu trên máy chủ.

![Hình 3.19. Tuần tự – Quét đơn thuốc (OCR)](../hinh/brd/04_sd_uc06.png)

*Hình 3.19. Tuần tự – Quét đơn thuốc (OCR)*

Người dùng là bước kiểm duyệt bắt buộc trước khi ghi.

### 3.5.7. UC07 – Tạo đơn thuốc thủ công

![Hình 3.20. Hoạt động – Tạo đơn thuốc thủ công](../hinh/brd/03_hd_uc07.png)

*Hình 3.20. Hoạt động – Tạo đơn thuốc thủ công*

Tạo đơn đồng thời tạo lô thuốc và lịch.

![Hình 3.21. Tuần tự – Tạo đơn thuốc thủ công](../hinh/brd/04_sd_uc07.png)

*Hình 3.21. Tuần tự – Tạo đơn thuốc thủ công*

Trigger SQLite tự đưa các dòng mới vào hàng đợi đồng bộ.

### 3.5.8. UC08 – Điều chỉnh, xóa đơn thuốc

![Hình 3.22. Hoạt động – Điều chỉnh, xóa đơn thuốc](../hinh/brd/03_hd_uc08.png)

*Hình 3.22. Hoạt động – Điều chỉnh, xóa đơn thuốc*

Hai thao tác hiện có: đổi số lượng và xóa.

![Hình 3.23. Tuần tự – Điều chỉnh, xóa đơn thuốc](../hinh/brd/04_sd_uc08.png)

*Hình 3.23. Tuần tự – Điều chỉnh, xóa đơn thuốc*

Đơn bị xóa được giữ lại với deleted_at.

### 3.5.9. UC09 – Xem lịch uống hôm nay

![Hình 3.24. Hoạt động – Xem lịch uống hôm nay](../hinh/brd/03_hd_uc09.png)

*Hình 3.24. Hoạt động – Xem lịch uống hôm nay*

Việc sinh cữ và chốt missed chạy ngay khi mở trang chủ.

![Hình 3.25. Tuần tự – Xem lịch uống hôm nay](../hinh/brd/04_sd_uc09.png)

*Hình 3.25. Tuần tự – Xem lịch uống hôm nay*

Mã cữ là uuid5 xác định nên máy và máy chủ sinh trùng khớp.

### 3.5.10. UC10 – Tạo lịch uống thuốc

![Hình 3.26. Hoạt động – Tạo lịch uống thuốc](../hinh/brd/03_hd_uc10.png)

*Hình 3.26. Hoạt động – Tạo lịch uống thuốc*

Cảnh báo 4 giờ chỉ mang tính khuyến cáo.

![Hình 3.27. Tuần tự – Tạo lịch uống thuốc](../hinh/brd/04_sd_uc10.png)

*Hình 3.27. Tuần tự – Tạo lịch uống thuốc*

Thông báo được đặt trên thiết bị sau khi lưu.

### 3.5.11. UC11 – Điều chỉnh, tạm ngưng lịch

![Hình 3.28. Hoạt động – Điều chỉnh, tạm ngưng lịch](../hinh/brd/03_hd_uc11.png)

*Hình 3.28. Hoạt động – Điều chỉnh, tạm ngưng lịch*

Trạng thái lịch suy ra từ việc còn giờ nhắc hay không.

![Hình 3.29. Tuần tự – Điều chỉnh, tạm ngưng lịch](../hinh/brd/04_sd_uc11.png)

*Hình 3.29. Tuần tự – Điều chỉnh, tạm ngưng lịch*

Cữ đã uống không bị tính lại.

### 3.5.12. UC12 – Nhận nhắc uống thuốc

![Hình 3.30. Hoạt động – Nhận nhắc uống thuốc](../hinh/brd/03_hd_uc12.png)

*Hình 3.30. Hoạt động – Nhận nhắc uống thuốc*

Nhắc lại do thiết bị tự đặt, không cần máy chủ.

![Hình 3.31. Tuần tự – Nhận nhắc uống thuốc](../hinh/brd/04_sd_uc12.png)

*Hình 3.31. Tuần tự – Nhận nhắc uống thuốc*

Hành động từ tài khoản cũ bị bỏ qua trước khi ghi.

### 3.5.13. UC13 – Xác nhận uống thuốc

![Hình 3.32. Hoạt động – Xác nhận uống thuốc](../hinh/brd/03_hd_uc13.png)

*Hình 3.32. Hoạt động – Xác nhận uống thuốc*

Mọi điều kiện được kiểm tra trong cùng giao dịch.

![Hình 3.33. Tuần tự – Xác nhận uống thuốc](../hinh/brd/04_sd_uc13.png)

*Hình 3.33. Tuần tự – Xác nhận uống thuốc*

Ghi cục bộ trước, đẩy lên máy chủ sau; máy chủ kiểm tra lại.

### 3.5.14. UC14 – Trừ tồn khi quên xác nhận

![Hình 3.34. Hoạt động – Trừ tồn khi quên xác nhận](../hinh/brd/03_hd_uc14.png)

*Hình 3.34. Hoạt động – Trừ tồn khi quên xác nhận*

Lịch sử cữ được giữ trung thực.

![Hình 3.35. Tuần tự – Trừ tồn khi quên xác nhận](../hinh/brd/04_sd_uc14.png)

*Hình 3.35. Tuần tự – Trừ tồn khi quên xác nhận*

Chỉ có biến động tồn kho.

### 3.5.15. UC15 – Theo dõi tuân thủ

![Hình 3.36. Hoạt động – Theo dõi tuân thủ](../hinh/brd/03_hd_uc15.png)

*Hình 3.36. Hoạt động – Theo dõi tuân thủ*

Tỷ lệ tính trên cữ đã đến hạn.

![Hình 3.37. Tuần tự – Theo dõi tuân thủ](../hinh/brd/04_sd_uc15.png)

*Hình 3.37. Tuần tự – Theo dõi tuân thủ*

Phép tính nằm trong AdherenceSummary, máy chủ có API tương đương.

### 3.5.16. UC16 – Quản lý gia đình

![Hình 3.38. Hoạt động – Quản lý gia đình](../hinh/brd/03_hd_uc16.png)

*Hình 3.38. Hoạt động – Quản lý gia đình*

Ba thao tác chính: tạo, mời, nhập mã.

![Hình 3.39. Tuần tự – Quản lý gia đình](../hinh/brd/04_sd_uc16.png)

*Hình 3.39. Tuần tự – Quản lý gia đình*

Gia đình là chức năng trực tuyến, máy chủ kiểm tra quyền ở từng API.

### 3.5.17. UC17 – Kết nối chăm sóc

![Hình 3.40. Hoạt động – Kết nối chăm sóc](../hinh/brd/03_hd_uc17.png)

*Hình 3.40. Hoạt động – Kết nối chăm sóc*

Chỉ người được chăm sóc mới bật được quyền, và chỉ cho hồ sơ của chính mình.

![Hình 3.41. Tuần tự – Kết nối chăm sóc](../hinh/brd/04_sd_uc17.png)

*Hình 3.41. Tuần tự – Kết nối chăm sóc*

Quyền cũng tự thu hồi khi hai người không còn chung nhóm gia đình nào (trigger của migration `system_0008`).

### 3.5.18. UC18 – Nhận cảnh báo người thân

![Hình 3.42. Hoạt động – Nhận cảnh báo người thân](../hinh/brd/03_hd_uc18.png)

*Hình 3.42. Hoạt động – Nhận cảnh báo người thân*

Kiểm tra cooldown trước khi tạo thông báo.

![Hình 3.43. Tuần tự – Nhận cảnh báo người thân](../hinh/brd/04_sd_uc18.png)

*Hình 3.43. Tuần tự – Nhận cảnh báo người thân*

Outbox tách việc phát hiện khỏi việc gửi, chống trùng bằng khóa duy nhất.

### 3.5.19. UC19 – Hỏi trợ lý AI

![Hình 3.44. Hoạt động – Hỏi trợ lý AI](../hinh/brd/03_hd_uc19.png)

*Hình 3.44. Hoạt động – Hỏi trợ lý AI*

Phân loại câu hỏi trước khi tra cứu.

![Hình 3.45. Tuần tự – Hỏi trợ lý AI](../hinh/brd/04_sd_uc19.png)

*Hình 3.45. Tuần tự – Hỏi trợ lý AI*

Đơn thuốc chỉ được gửi kèm khi người dùng bật chia sẻ.

### 3.5.20. UC20 – Tư vấn với bác sĩ

![Hình 3.46. Hoạt động – Tư vấn với bác sĩ](../hinh/brd/03_hd_uc20.png)

*Hình 3.46. Hoạt động – Tư vấn với bác sĩ*

Thẻ đơn là bản chụp tại thời điểm gửi.

![Hình 3.47. Tuần tự – Tư vấn với bác sĩ](../hinh/brd/04_sd_uc20.png)

*Hình 3.47. Tuần tự – Tư vấn với bác sĩ*

Tin nhắn ghi qua REST, WebSocket chỉ báo tin mới.

### 3.5.21. UC21 – Tham gia diễn đàn

![Hình 3.48. Hoạt động – Tham gia diễn đàn](../hinh/brd/03_hd_uc21.png)

*Hình 3.48. Hoạt động – Tham gia diễn đàn*

Kiểm tra quyền viết rồi mới kiểm tra nội dung.

![Hình 3.49. Tuần tự – Tham gia diễn đàn](../hinh/brd/04_sd_uc21.png)

*Hình 3.49. Tuần tự – Tham gia diễn đàn*

Dịch vụ cộng đồng chịu trách nhiệm validation.

### 3.5.22. UC22 – Xét duyệt bác sĩ

![Hình 3.50. Hoạt động – Xét duyệt bác sĩ](../hinh/brd/03_hd_uc22.png)

*Hình 3.50. Hoạt động – Xét duyệt bác sĩ*

Quyết định dựa trên đúng phiên bản hồ sơ đang xem.

![Hình 3.51. Tuần tự – Xét duyệt bác sĩ](../hinh/brd/04_sd_uc22.png)

*Hình 3.51. Tuần tự – Xét duyệt bác sĩ*

Huy hiệu đi theo doctor_verifications.status.

### 3.5.23. UC23 – Khóa, mở khóa tài khoản *(thiết kế mục tiêu)*

![Hình 3.52. Hoạt động – Khóa, mở khóa tài khoản](../hinh/brd/03_hd_uc23.png)

*Hình 3.52. Hoạt động – Khóa, mở khóa tài khoản*

Thiết kế mục tiêu cho phần còn thiếu.

![Hình 3.53. Tuần tự – Khóa, mở khóa tài khoản](../hinh/brd/04_sd_uc23.png)

*Hình 3.53. Tuần tự – Khóa, mở khóa tài khoản*

Cần API PATCH /admin/users/{id}/status và ghi audit.

### 3.5.24. UC24 – Đăng ký

![Hình 3.54. Hoạt động – Đăng ký](../hinh/brd/03_hd_uc24.png)

*Hình 3.54. Hoạt động – Đăng ký*

Đăng ký xong là đăng nhập luôn.

![Hình 3.55. Tuần tự – Đăng ký](../hinh/brd/04_sd_uc24.png)

*Hình 3.55. Tuần tự – Đăng ký*

Mật khẩu không lưu dạng rõ.

### 3.5.25. UC25 – Đăng nhập

![Hình 3.56. Hoạt động – Đăng nhập](../hinh/brd/03_hd_uc25.png)

*Hình 3.56. Hoạt động – Đăng nhập*

Khóa tạm được kiểm tra trước mật khẩu.

![Hình 3.57. Tuần tự – Đăng nhập](../hinh/brd/04_sd_uc25.png)

*Hình 3.57. Tuần tự – Đăng nhập*

Mỗi phiên gắn với một thiết bị.

### 3.5.26. UC26 – Đăng xuất

![Hình 3.58. Hoạt động – Đăng xuất](../hinh/brd/03_hd_uc26.png)

*Hình 3.58. Hoạt động – Đăng xuất*

Xóa phiên cục bộ trước để mất mạng vẫn an toàn.

![Hình 3.59. Tuần tự – Đăng xuất](../hinh/brd/04_sd_uc26.png)

*Hình 3.59. Tuần tự – Đăng xuất*

Máy chủ thu hồi refresh token của thiết bị.

### 3.5.27. UC27 – Quản lý hồ sơ sức khỏe

![Hình 3.60. Hoạt động – Quản lý hồ sơ sức khỏe](../hinh/brd/03_hd_uc27.png)

*Hình 3.60. Hoạt động – Quản lý hồ sơ sức khỏe*

Hai nhóm dữ liệu dùng hai cách ghi khác nhau.

![Hình 3.61. Tuần tự – Quản lý hồ sơ sức khỏe](../hinh/brd/04_sd_uc27.png)

*Hình 3.61. Tuần tự – Quản lý hồ sơ sức khỏe*

Hồ sơ sức khỏe đi thẳng qua REST.

### 3.5.28. UC28 – Đồng bộ ngoại tuyến

![Hình 3.62. Hoạt động – Đồng bộ ngoại tuyến](../hinh/brd/03_hd_uc28.png)

*Hình 3.62. Hoạt động – Đồng bộ ngoại tuyến*

Kết quả từng mục được trả riêng.

![Hình 3.63. Tuần tự – Đồng bộ ngoại tuyến](../hinh/brd/04_sd_uc28.png)

*Hình 3.63. Tuần tự – Đồng bộ ngoại tuyến*

Con trỏ server_seq bảo đảm không kéo lại dữ liệu cũ.

### 3.5.29. UC29 – Nộp hồ sơ xác minh bác sĩ

![Hình 3.64. Hoạt động – Nộp hồ sơ xác minh bác sĩ](../hinh/brd/03_hd_uc29.png)

*Hình 3.64. Hoạt động – Nộp hồ sơ xác minh bác sĩ*

Ảnh được tải lên trước, hồ sơ tham chiếu mã minh chứng.

![Hình 3.65. Tuần tự – Nộp hồ sơ xác minh bác sĩ](../hinh/brd/04_sd_uc29.png)

*Hình 3.65. Tuần tự – Nộp hồ sơ xác minh bác sĩ*

Ảnh lưu kèm chủ sở hữu, chỉ quản trị viên xem được.

### 3.5.30. UC30 – Kiểm duyệt báo cáo diễn đàn

![Hình 3.66. Hoạt động – Kiểm duyệt báo cáo diễn đàn](../hinh/brd/03_hd_uc30.png)

*Hình 3.66. Hoạt động – Kiểm duyệt báo cáo diễn đàn*

Kiểm tra lạc quan tránh ẩn nhầm nội dung đã sửa.

![Hình 3.67. Tuần tự – Kiểm duyệt báo cáo diễn đàn](../hinh/brd/04_sd_uc30.png)

*Hình 3.67. Tuần tự – Kiểm duyệt báo cáo diễn đàn*

Ẩn là xử lý mềm, không xóa vật lý.
