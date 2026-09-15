# ĐẶC TẢ USER STORIES & TIÊU CHÍ NGHIỆM THU (USER STORIES & ACCEPTANCE CRITERIA - MEDITWIN)

Tài liệu này chuẩn hóa toàn bộ các câu chuyện người dùng (User Stories) theo chuẩn Agile kèm theo Tiêu chí Nghiệm thu chi tiết cho toàn bộ các phân hệ của hệ sinh thái **MediTwin**.

---

## 1. PHÂN HỆ XÁC THỰC & QUẢN TRỊ VAI TRÒ

### 1.1. Nộp Hồ sơ Xác thực Bác sĩ (US-AUTH-001)
**Bảng 1.1: Đặc tả User Story US-AUTH-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-AUTH-001 |
| **Tên câu chuyện** | Nộp Hồ sơ Xác thực Bác sĩ |
| **Vai trò người dùng** | Là một Bác sĩ mới đăng ký tài khoản, |
| **Mong muốn** | Tôi muốn tải lên hình ảnh chứng chỉ hành nghề, số chứng chỉ và thông tin bệnh viện công tác, |
| **Mục đích** | Để Quản trị viên đối soát, xác thực chuyên môn và cấp quyền tư vấn trực tiếp cho bệnh nhân. |
| **Tiêu chí nghiệm thu** | 1. Khi Bác sĩ đăng nhập với trạng thái tài khoản đang chờ duyệt (`pending`), hệ thống tự động chuyển hướng về màn hình nộp hồ sơ và khóa các tab nghiệp vụ khác.<br>2. Khi Bác sĩ chọn ảnh chứng chỉ rõ nét, nhập đầy đủ số chứng chỉ hành nghề, chuyên khoa, nơi công tác và nhấn "Gửi hồ sơ", hệ thống lưu bản ghi hồ sơ ở trạng thái chờ duyệt và thông báo gửi thành công. |

---

## 2. PHÂN HỆ QUẢN LÝ THUỐC & TỦ THUỐC

### 2.1. Điều chỉnh Tồn kho Nhanh trên Thẻ Thuốc (US-MED-001)
**Bảng 2.1: Đặc tả User Story US-MED-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-MED-001 |
| **Tên câu chuyện** | Điều chỉnh Tồn kho Nhanh trên Thẻ Thuốc |
| **Vai trò người dùng** | Là một Người quản lý tủ thuốc gia đình, |
| **Mong muốn** | Tôi muốn bấm nút tăng giảm `[-] / [+]` trực tiếp trên từng thẻ thuốc, |
| **Mục đích** | Để điều chỉnh nhanh số lượng viên thuốc hiện có trong tủ mà không cần phải mở form chi tiết. |
| **Tiêu chí nghiệm thu** | 1. Khi người dùng bấm nút `+` hoặc `-` trên thẻ thuốc, số lượng tồn kho cập nhật tức thì trong cơ sở dữ liệu cục bộ dưới 100ms.<br>2. Khi số lượng tồn kho giảm về 0, thẻ thuốc tự động chuyển sang nhãn cảnh báo hết thuốc (màu đỏ). |

---

### 2.2. Thêm Thuốc Ngoài Danh mục Chuẩn (US-MED-002)
**Bảng 2.2: Đặc tả User Story US-MED-002**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-MED-002 |
| **Tên câu chuyện** | Thêm Thuốc Ngoài Danh mục Chuẩn |
| **Vai trò người dùng** | Là một Bệnh nhân, |
| **Mong muốn** | Tôi muốn tự nhập tên thuốc và thông tin khi tìm kiếm không thấy trong danh mục chuẩn, |
| **Mục đích** | Để vẫn theo dõi và quản lý được các loại thuốc đông y, thực phẩm chức năng hoặc thuốc đặc thù của mình. |
| **Tiêu chí nghiệm thu** | 1. Khi ô tìm kiếm thuốc không trả về kết quả nào từ danh mục chuẩn, hệ thống hiển thị nút "Thêm thuốc ngoài danh mục".<br>2. Khi người dùng nhấn nút này, hệ thống mở biểu mẫu cho phép tự nhập tên thuốc, liều lượng, công dụng và tự động đánh dấu thuốc tự nhập trong tủ. |

---

## 3. PHÂN HỆ LỊCH TRÌNH & NHẮC NHỞ NGOẠI TUYẾN

### 3.1. Thiết lập Lịch uống thuốc Chuẩn y khoa (US-SCH-001)
**Bảng 3.1: Đặc tả User Story US-SCH-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-SCH-001 |
| **Tên câu chuyện** | Thiết lập Lịch uống thuốc Chuẩn y khoa |
| **Vai trò người dùng** | Là một Bệnh nhân điều trị mạn tính, |
| **Mong muốn** | Tôi muốn thiết lập kế hoạch uống thuốc định kỳ hàng ngày gắn liền với các bữa ăn, |
| **Mục đích** | Để duy trì phác đồ điều trị đều đặn và không bị quên liều. |
| **Tiêu chí nghiệm thu** | 1. Khi người dùng chọn tần suất "Hàng ngày", 2 cữ (Sáng 08:00, Tối 20:00) sau ăn, hệ thống tạo đầy đủ các cữ uống trong ngày và tự động đăng ký báo thức cục bộ trên máy cho 7 ngày tới.<br>2. Khi người dùng vô tình cấu hình 2 cữ của cùng 1 loại thuốc cách nhau dưới 4 giờ, hệ thống hiển thị hộp thoại cảnh báo khoảng cách liều quá gần để người dùng xác nhận. |

---

### 3.2. Nhận Thông báo Nhắc nhở khi Không có Mạng (US-REM-001)
**Bảng 3.2: Đặc tả User Story US-REM-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-REM-001 |
| **Tên câu chuyện** | Nhận Thông báo Nhắc nhở khi Không có Mạng |
| **Vai trò người dùng** | Là một Người cao tuổi, |
| **Mong muốn** | Tôi muốn điện thoại vẫn đổ chuông báo thức nhắc uống thuốc đúng giờ ngay cả khi không có mạng Wi-Fi hoặc 4G, |
| **Mục đích** | Để tôi luôn uống thuốc đúng giờ trong mọi hoàn cảnh dù ở nhà hay đi ra ngoài. |
| **Tiêu chí nghiệm thu** | 1. Khi điện thoại ở chế độ ngoại tuyến (ngắt mạng hoàn toàn), đúng thời điểm cữ thuốc, thông báo toàn màn hình phát chuông báo kèm tên thuốc, liều lượng và nút "Đã uống".<br>2. Nếu người dùng chưa bấm "Đã uống" trong vòng 20 phút, hệ thống tự động phát chuông/thông báo nhắc lại sau mỗi 20 phút (tối đa 3 lần). |

---

## 4. PHÂN HỆ NHẬT KÝ UỐNG THUỐC & TUÂN THỦ

### 4.1. Xác nhận Đã uống Thuốc & Trừ Tồn kho Tự động (US-INT-001)
**Bảng 4.1: Đặc tả User Story US-INT-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-INT-001 |
| **Tên câu chuyện** | Xác nhận Đã uống Thuốc & Trừ Tồn kho Tự động |
| **Vai trò người dùng** | Là một Bệnh nhân, |
| **Mong muốn** | Tôi muốn bấm xác nhận đã uống cữ thuốc trực tiếp trên ứng dụng, |
| **Mục đích** | Để hệ thống tự động trừ số lượng thuốc trong tủ và ghi nhận lịch sử điều trị cho tôi. |
| **Tiêu chí nghiệm thu** | 1. Khi người dùng bấm nút "Đã uống" trên ứng dụng, trạng thái cữ chuyển sang "Đã uống" (`Taken`) và số lượng thuốc trong tủ tự động giảm đúng 1 liều.<br>2. Nếu hết ngày (sau 23:59) mà cữ thuốc chưa được bấm uống, hệ thống tự động tính là Bỏ lỡ (`Missed`).<br>3. Khi người dùng hoàn thành 100% các cữ thuốc trong ngày, Chuỗi ngày tuân thủ (Streak) tự động tăng thêm 1 ngày. |

---

### 4.2. Điều chỉnh Tồn kho khi Quên Bấm Xác nhận Cữ thuốc (US-INT-002)
**Bảng 4.2: Đặc tả User Story US-INT-002**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-INT-002 |
| **Tên câu chuyện** | Điều chỉnh Tồn kho khi Quên Bấm Xác nhận Cữ thuốc |
| **Vai trò người dùng** | Là một Bệnh nhân, |
| **Mong muốn** | Tôi muốn dùng bộ đếm tồn kho nhanh trên thẻ thuốc để trừ bớt số lượng thuốc đã uống nếu tôi quên bấm xác nhận cữ trên ứng dụng, |
| **Mục đích** | Để số lượng thuốc thực tế trong tủ luôn khớp với số lượng hiển thị trên ứng dụng mà vẫn giữ nguyên tính khách quan của dữ liệu tuân thủ (cữ thuốc quá giờ vẫn giữ trạng thái Missed). |
| **Tiêu chí nghiệm thu** | 1. Khi người dùng quên bấm xác nhận khiến cữ thuốc chuyển sang Bỏ lỡ (Missed), hệ thống không hỗ trợ tính năng uống bù để bảo đảm tính trung thực của dữ liệu điều trị.<br>2. Người dùng có thể nhấn trực tiếp nút giảm `[-]` trên bộ đếm nhanh của thẻ thuốc để điều chỉnh giảm số lượng tồn kho theo số liều đã uống thực tế. |

---

## 5. PHÂN HỆ CHĂM SÓC GIA ĐÌNH & CẢNH BÁO KHẨN CẤP

### 5.1. Quản lý Lịch thuốc cho Người phụ thuộc (US-FAM-001)
**Bảng 5.1: Đặc tả User Story US-FAM-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-FAM-001 |
| **Tên câu chuyện** | Quản lý Lịch thuốc cho Người phụ thuộc |
| **Vai trò người dùng** | Là một Người chăm sóc trong gia đình, |
| **Mong muốn** | Tôi muốn gửi yêu cầu kết nối chăm sóc và khi được người thân/người đại diện chấp thuận, tôi có thể quản lý đơn thuốc, tạo lịch nhắc và xác nhận uống thuốc thay cho cha mẹ già hoặc con nhỏ, |
| **Mục đích** | Để người thân của tôi dù không dùng điện thoại thông minh vẫn được chăm sóc y tế chu đáo dựa trên sự đồng thuận trực tiếp. |
| **Tiêu chí nghiệm thu** | 1. Khi Người chăm sóc gửi yêu cầu và được User (hoặc người đại diện) bấm chấp nhận, quyền chăm sóc đại diện (`can_manage`) mới được kích hoạt.<br>2. Khi chuyển sang ngữ cảnh hồ sơ được chăm sóc, Người chăm sóc có thể tạo đơn thuốc, thiết lập lịch nhắc, nhận cảnh báo khẩn cấp và xác nhận uống thuốc thay; tên người thực hiện được ghi nhận minh bạch trong nhật ký. |

---

### 5.2. Nhận Cảnh báo khi Người thân Quên 2 Cữ Liên tiếp (US-ALT-001)
**Bảng 5.2: Đặc tả User Story US-ALT-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-ALT-001 |
| **Tên câu chuyện** | Nhận Cảnh báo khi Người thân Quên 2 Cữ Liên tiếp |
| **Vai trò người dùng** | Là một Người chăm sóc, |
| **Mong muốn** | Tôi muốn nhận được thông báo đẩy khẩn cấp ngay khi người thân bỏ lỡ 2 cữ thuốc liên tiếp, |
| **Mục đích** | Để tôi kịp thời gọi điện kiểm tra tình trạng sức khỏe và nhắc nhở người thân uống thuốc. |
| **Tiêu chí nghiệm thu** | 1. Khi người bệnh ghi nhận 2 cữ thuốc chuyển sang trạng thái Bỏ lỡ liên tiếp, hệ thống gửi thông báo đẩy khẩn cấp đến điện thoại của Người chăm sóc.<br>2. Áp dụng khoảng thời gian chờ Cooldown 4 giờ giữa các lần phát cảnh báo để chống làm phiền.<br>3. Khi Người chăm sóc nhấn vào thông báo, ứng dụng mở thẳng màn hình giám sát kèm nút gọi điện nhanh. |

---

## 6. PHÂN HỆ TRỢ LÝ SỨC KHỎE AI CÓ KIỂM SOÁT RIÊNG TƯ

### 6.1. Cấp quyền Dữ liệu theo Phiên 24 Giờ cho AI (US-AI-001)
**Bảng 6.1: Đặc tả User Story US-AI-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-AI-001 |
| **Tên câu chuyện** | Cấp quyền Dữ liệu theo Phiên 24 Giờ cho AI |
| **Vai trò người dùng** | Là một Bệnh nhân quan tâm đến bảo mật quyền riêng tư, |
| **Mong muốn** | Tôi muốn chủ động lựa chọn những dữ liệu nào Trợ lý AI được phép đọc trong phiên làm việc 24 giờ, |
| **Mục đích** | Để dữ liệu y tế cá nhân của tôi được bảo vệ tối đa và không bị khai thác trái phép. |
| **Tiêu chí nghiệm thu** | 1. Khi người dùng mở phiên hỏi đáp AI, hộp thoại cấp quyền hiển thị với các nút tích chọn phạm vi dữ liệu mặc định ở trạng thái TẮT.<br>2. Khi người dùng tích chọn phạm vi và xác nhận, quyền truy cập có hiệu lực chính xác trong 24 giờ. Sau 24 giờ hệ thống tự động khóa và yêu cầu cấp quyền lại trước phiên mới.<br>3. Mọi câu trả lời của AI đều kèm lời khuyến nghị tham vấn ý kiến bác sĩ chuyên môn. |

---

## 7. PHÂN HỆ TƯ VẤN BÁC SĨ & DIỄN ĐÀN

### 7.1. Chia sẻ Thẻ Đơn thuốc vào Phòng Chat với Bác sĩ (US-MSG-001)
**Bảng 7.1: Đặc tả User Story US-MSG-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-MSG-001 |
| **Tên câu chuyện** | Chia sẻ Thẻ Đơn thuốc vào Phòng Chat với Bác sĩ |
| **Vai trò người dùng** | Là một Bệnh nhân, |
| **Mong muốn** | Tôi muốn đính kèm thẻ đơn thuốc thu gọn vào cuộc trò chuyện riêng với Bác sĩ, |
| **Mục đích** | Để Bác sĩ nắm rõ loại thuốc tôi đang dùng và tư vấn chính xác mà không xem được toàn bộ bệnh án riêng tư khác của tôi. |
| **Tiêu chí nghiệm thu** | 1. Trong phòng chat riêng với Bác sĩ, khi người dùng bấm nút đính kèm và chọn đơn thuốc, thẻ đơn thuốc thu gọn hiển thị trực quan trong bong bóng chat.<br>2. Bác sĩ chỉ có quyền đọc nội dung của đơn thuốc được đính kèm đó, bảo đảm an toàn dữ liệu cá nhân. |

---

## 8. PHÂN HỆ CỔNG QUẢN TRỊ WEB

### 8.1. Xét duyệt Chứng chỉ Hành nghề Bác sĩ (US-ADM-001)
**Bảng 8.1: Đặc tả User Story US-ADM-001**

| Mục | Nội dung |
| :--- | :--- |
| **Mã câu chuyện** | US-ADM-001 |
| **Tên câu chuyện** | Xét duyệt Chứng chỉ Hành nghề Bác sĩ |
| **Vai trò người dùng** | Là một Quản trị viên hệ thống, |
| **Mong muốn** | Tôi muốn xem ảnh chứng chỉ gốc và phê duyệt hoặc từ chối hồ sơ kèm lý do cụ thể, |
| **Mục đích** | Để bảo đảm 100% bác sĩ tư vấn trên hệ thống đều có chứng chỉ hành nghề hợp pháp và chuyên môn chuẩn xác. |
| **Tiêu chí nghiệm thu** | 1. Khi Quản trị viên bấm "Phê duyệt" trên hồ sơ hợp lệ, trạng thái bác sĩ chuyển sang `verified` và tự động kích hoạt Huy hiệu Bác sĩ Chuyên khoa.<br>2. Khi Quản trị viên bấm "Từ chối" mà để trống ô lý do, hệ thống chặn thao tác và bắt buộc phải nhập lý do cụ thể gửi về cho bác sĩ. |
