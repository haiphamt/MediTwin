# YÊU CẦU CHỨC NĂNG HỆ THỐNG (FUNCTIONAL REQUIREMENTS - MEDITWIN)

Tài liệu này chuẩn hóa toàn bộ các Yêu cầu Chức năng (**Functional Requirements - FR**) cho từng thành phần ứng dụng của hệ sinh thái **MediTwin**, bảo đảm tính kiểm thử được (100% Testable) và liên kết trực tiếp với các Quy tắc Nghiệp vụ.

---

## 1. Ứng dụng Di động Bệnh nhân (MediTwinUI)

### FR-PAT-001: Đăng ký Thuốc Tự nhập ngoài Danh mục
* **Mô tả**: Cho phép người dùng nhập thủ công thông tin một loại thuốc (tên, hàm lượng, ghi chú, đơn vị tính) khi không tìm thấy trong danh mục thuốc chuẩn.
* **Quy tắc liên quan**: `BR-MED-001`.
* **Tiền điều kiện**: Người dùng đang ở màn hình Thêm thuốc và tìm kiếm trả về 0 kết quả từ danh mục.
* **Tiêu chí kiểm thử**: Nhập thông tin thuốc và bấm lưu $\rightarrow$ Bản ghi được tạo thành công trong SQLite với `IsCustomDrug = TRUE`.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-002: Bộ đếm Tồn kho & Tự động Trừ lùi khi Uống thuốc
* **Mô tả**: Hiển thị nút bấm nhanh `[-] Số lượng [+]` trên thẻ thuốc để điều chỉnh tồn kho, đồng thời tự động trừ số lượng khi người dùng xác nhận đã uống thuốc.
* **Quy tắc liên quan**: `BR-MED-002`.
* **Tiền điều kiện**: Thẻ thuốc đang hiển thị trên danh sách tủ hoặc người dùng bấm xác nhận uống thuốc.
* **Tiêu chí kiểm thử**: Bấm `+` hoặc xác nhận cữ uống $\rightarrow$ Số lượng tồn kho được cập nhật tức thì trong cơ sở dữ liệu cục bộ dưới 100ms.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-003: Cổng Cấp quyền Trợ lý AI theo Phiên 24 Giờ
* **Mô tả**: Trước khi gửi câu hỏi đầu tiên tới Trợ lý AI trong phiên mới, hiển thị hộp thoại yêu cầu cấp quyền dữ liệu tạm thời (Tủ thuốc, Đơn thuốc) với mặc định là TẮT, hiệu lực chính xác trong 24 giờ.
* **Quy tắc liên quan**: `BR-AI-001`.
* **Tiền điều kiện**: Người dùng mở phiên hỏi đáp AI mới.
* **Tiêu chí kiểm thử**: Nút tích chọn mặc định ở trạng thái Tắt. Quyền truy cập hết hạn chính xác sau 24 giờ (`ExpiresAt = CreatedAt + 24h`).
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-004: Màn hình Kiểm duyệt Đơn thuốc Quét OCR
* **Mô tả**: Khi thêm đơn thuốc qua chụp ảnh camera, hệ thống hiển thị màn hình biểu mẫu điền sẵn dữ liệu bóc tách, bắt buộc người dùng rà soát trước khi lưu.
* **Quy tắc liên quan**: `BR-RX-001`.
* **Tiền điều kiện**: Camera quét ảnh và gửi về dịch vụ OCR bóc tách thành công.
* **Tiêu chí kiểm thử**: Toàn bộ các trường dữ liệu trên biểu mẫu đều chỉnh sửa được; chỉ khi người dùng bấm Lưu mới ghi nhận vào cơ sở dữ liệu.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-005: Đo lường Tuân thủ & Chuỗi ngày Streak
* **Mô tả**: Tính toán Tỷ lệ Tuân thủ điều trị (%) và Chuỗi ngày liên tục (`Adherence Streak`) từ nhật ký uống thuốc và hiển thị trực quan trên Bảng điều khiển.
* **Quy tắc liên quan**: `BR-ADH-001`, `BR-ADH-002`.
* **Tiền điều kiện**: Có dữ liệu trong nhật ký uống thuốc.
* **Tiêu chí kiểm thử**: Xác nhận uống hết các cữ trong ngày $\rightarrow$ Streak tăng thêm 1 ngày. Bỏ lỡ 1 cữ $\rightarrow$ Streak reset về 0.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-006: Cảnh báo Người thân Khẩn cấp khi Bỏ lỡ 2 Cữ
* **Mô tả**: Khi hệ thống ghi nhận người bệnh bỏ lỡ 2 cữ thuốc liên tiếp, tự động gửi thông báo đẩy khẩn cấp đến điện thoại của Người chăm sóc.
* **Quy tắc liên quan**: `BR-ALT-001`, `BR-ALT-002`.
* **Tiền điều kiện**: Người bệnh có 2 cữ thuốc liên tiếp chuyển sang trạng thái Bỏ lỡ (Missed).
* **Tiêu chí kiểm thử**: Phát sinh 2 cữ bỏ lỡ liên tiếp $\rightarrow$ Thông báo đẩy được kích hoạt gửi tới Người chăm sóc, áp dụng thời gian chờ Cooldown 4 giờ.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-007: Cấu hình Lịch trình Uống thuốc
* **Mô tả**: Thiết lập kế hoạch uống thuốc theo tần suất (hàng ngày, cách ngày, ngày trong tuần), gắn với bữa ăn và kiểm tra cảnh báo khoảng cách cữ dưới 4 giờ.
* **Quy tắc liên quan**: `BR-SCH-001`, `BR-SCH-002`.
* **Tiền điều kiện**: Người dùng chọn thuốc và mở biểu mẫu tạo lịch uống.
* **Tiêu chí kiểm thử**: Đặt 2 cữ của cùng 1 loại thuốc cách nhau 2 giờ $\rightarrow$ Hệ thống hiển thị hộp thoại cảnh báo màu vàng.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-008: Nhắc nhở Ngoại tuyến & Báo thức Cục bộ
* **Mô tả**: Đăng ký lịch báo thức cục bộ trên hệ điều hành thiết bị cho 7 ngày tiếp theo để phát thông báo kèm chuông ngay cả khi ngoại tuyến.
* **Quy tắc liên quan**: `BR-REM-001`, `BR-REM-002`.
* **Tiền điều kiện**: Đến mốc giờ hẹn cữ thuốc.
* **Tiêu chí kiểm thử**: Ngắt hoàn toàn kết nối Wi-Fi và 4G $\rightarrow$ Chuông báo thức vẫn kích hoạt chuẩn xác đến từng phút.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-009: Phân loại Trạng thái Cữ thuốc theo Mốc Thời gian
* **Mô tả**: Tự động phân loại trạng thái cữ thuốc thành: Đúng giờ (trong [-30 phút, +30 phút]), Uống trễ (trong (+30 phút, +120 phút]), Bỏ lỡ (>120 phút) và Bỏ qua (kèm lý do).
* **Quy tắc liên quan**: `BR-INT-001`.
* **Tiền điều kiện**: Cữ thuốc đến giờ nhắc nhở.
* **Tiêu chí kiểm thử**: Bấm xác nhận sau 45 phút kể từ giờ hẹn $\rightarrow$ Ghi nhận trạng thái Uống trễ (Taken Late).
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-010: Tủ thuốc Dùng chung Gia đình
* **Mô tả**: Cho phép tất cả các thành viên trong nhóm gia đình có quyền bình đẳng xem, thêm, sửa tồn kho và xóa thuốc trong tủ thuốc chung.
* **Quy tắc liên quan**: `BR-FAM-001`.
* **Tiền điều kiện**: Người dùng là thành viên hợp lệ của nhóm gia đình.
* **Tiêu chí kiểm thử**: Thành viên sửa tồn kho thuốc gia đình $\rightarrow$ Bản ghi cập nhật thành công và ghi vết lịch sử rõ ràng.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-011: Quản lý Người phụ thuộc Đại diện
* **Mô tả**: Cho phép Người chăm sóc được phân quyền tạo đơn thuốc, thiết lập lịch uống và bấm xác nhận uống thuốc thay cho Người phụ thuộc (trẻ nhỏ, người già).
* **Quy tắc liên quan**: `BR-FAM-003`.
* **Tiền điều kiện**: Hồ sơ Người phụ thuộc đã được tạo bởi Quản lý gia đình.
* **Tiêu chí kiểm thử**: Người chăm sóc chuyển ngữ cảnh sang Người phụ thuộc $\rightarrow$ Thao tác tạo đơn và xác nhận uống thuốc thành công.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-PAT-012: Đồng bộ Ngoại tuyến Hai chiều
* **Mô tả**: Tự động lưu mọi thay đổi phát sinh khi mất mạng vào nhật ký thay đổi cục bộ và đẩy dữ liệu lên máy chủ khi có Internet trở lại.
* **Quy tắc liên quan**: Chuẩn kiến trúc Offline-First.
* **Tiền điều kiện**: Thiết bị phục hồi kết nối mạng Internet.
* **Tiêu chí kiểm thử**: Tạo 3 bản ghi khi mất mạng $\rightarrow$ Bật mạng lại $\rightarrow$ Cả 3 bản ghi được tự động đồng bộ lên PostgreSQL trung tâm.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

## 2. Ứng dụng Di động Bác sĩ (AdminDoctorUI)

### FR-DOC-001: Chuyển hướng Bảo vệ Bác sĩ Chưa Duyệt
* **Mô tả**: Điều hướng ứng dụng chặn truy cập các tab tư vấn và chuyển hướng Bác sĩ về trang nộp/xem trạng thái hồ sơ nếu chưa được phê duyệt.
* **Quy tắc liên quan**: `BR-DOC-002`.
* **Tiền điều kiện**: Tài khoản Bác sĩ có trạng thái hồ sơ là `pending` (chờ duyệt).
* **Tiêu chí kiểm thử**: Truy cập các tab tư vấn $\rightarrow$ Hệ thống tự động chuyển hướng về trang xác thực hồ sơ.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-DOC-002: Yêu cầu Nhắn tin Tư vấn Khởi tạo
* **Mô tả**: Khi Bác sĩ chủ động bắt đầu cuộc trò chuyện với Bệnh nhân, trạng thái hội thoại được khởi tạo là `pending`. Bác sĩ chỉ được nhắn tiếp khi Bệnh nhân bấm "Chấp nhận".
* **Quy tắc liên quan**: `BR-DOC-001`.
* **Tiền điều kiện**: Bác sĩ tìm kiếm và mở hồ sơ bệnh nhân.
* **Tiêu chí kiểm thử**: Tạo cuộc trò chuyện với trạng thái `pending`. Khung nhập tin nhắn bị khóa cho đến khi bệnh nhân chấp nhận yêu cầu.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-DOC-003: Xem Thẻ Đơn thuốc Chia sẻ trong Chat
* **Mô tả**: Cho phép Bác sĩ xem nội dung đơn thuốc được Bệnh nhân chủ động đính kèm thành Thẻ dữ liệu trong phòng chat.
* **Quy tắc liên quan**: `BR-DOC-001`.
* **Tiền điều kiện**: Bệnh nhân gửi thẻ đơn thuốc vào cuộc trò chuyện.
* **Tiêu chí kiểm thử**: Nhấn vào thẻ đơn thuốc $\rightarrow$ Hiển thị chi tiết danh mục thuốc của đơn đó trong khung chat.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-DOC-004: Gắn Huy hiệu Bác sĩ Chuyên khoa trên Diễn đàn
* **Mô tả**: Tự động gắn Huy hiệu Bác sĩ Chuyên khoa (Tích xanh) bên cạnh tên tác giả khi Bác sĩ đã xác thực trả lời bài viết trên Diễn đàn y tế.
* **Quy tắc liên quan**: `BR-DOC-002`.
* **Tiền điều kiện**: Tài khoản Bác sĩ có trạng thái `verified`.
* **Tiêu chí kiểm thử**: Bình luận của bác sĩ hiển thị tích xanh và dòng chữ "Bác sĩ Chuyên khoa".
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

## 3. Trang Quản trị Web (Admin Web Portal)

### FR-ADM-001: Bắt buộc Nhập Lý do khi Từ chối Bác sĩ
* **Mô tả**: Khi từ chối hồ sơ chứng chỉ hành nghề của Bác sĩ, hệ thống bắt buộc Quản trị viên phải nhập lý do từ chối cụ thể.
* **Quy tắc liên quan**: `BR-DOC-002`.
* **Tiền điều kiện**: Quản trị viên nhấn nút "Từ chối" trên hồ sơ chờ duyệt.
* **Tiêu chí kiểm thử**: Nhấn xác nhận từ chối khi để trống ô lý do $\rightarrow$ Báo lỗi bắt buộc nhập. Nhập lý do hợp lệ $\rightarrow$ Ghi nhận lý do và chuyển trạng thái sang `rejected`.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-ADM-002: Khóa & Mở khóa Tài khoản Người dùng
* **Mô tả**: Cho phép Quản trị viên chuyển trạng thái tài khoản vi phạm sang `disabled`, lập tức thu hồi mọi phiên đăng nhập của tài khoản đó.
* **Quy tắc liên quan**: Quản trị vai trò hệ thống.
* **Tiền điều kiện**: Quản trị viên mở danh sách người dùng trên web.
* **Tiêu chí kiểm thử**: Bấm khóa tài khoản $\rightarrow$ Người dùng bị đăng xuất ngay lập tức trên ứng dụng di động.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.

---

### FR-ADM-003: Quản lý Chủ đề & Kiểm duyệt Diễn đàn
* **Mô tả**: Cho phép Quản trị viên thêm, sửa, xóa các Chủ đề y tế và xóa các bài viết, bình luận vi phạm tiêu chuẩn cộng đồng.
* **Quy tắc liên quan**: Quản trị nội dung hệ thống.
* **Tiền điều kiện**: Quản trị viên đăng nhập vào trang Quản lý Diễn đàn.
* **Tiêu chí kiểm thử**: Tạo chủ đề mới $\rightarrow$ Chủ đề xuất hiện ngay lập tức trên bảng tin của ứng dụng di động.
* **Trạng thái**: Giao diện đã dựng / Chờ nối Backend.
