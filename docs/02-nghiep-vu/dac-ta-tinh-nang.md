# ĐẶC TẢ TÍNH NĂNG HỆ THỐNG (FEATURE SPECIFICATIONS - MEDITWIN)

Tài liệu này đặc tả chi tiết toàn bộ các Tính năng Chức năng của hệ sinh thái **MediTwin**, cung cấp căn cứ kỹ thuật để đội ngũ phát triển triển khai và kiểm thử các luồng xử lý trên Client và Backend.

---

## BẢNG TỔNG HỢP DANH MỤC TÍNH NĂNG (FEAT-001 ĐẾN FEAT-011)

| Mã tính năng | Tên tính năng | Phân hệ tương ứng |
| :--- | :--- | :--- |
| **FEAT-MED-001** | Quản lý Tủ thuốc & Tồn kho | Quản lý Thuốc và Tủ thuốc |
| **FEAT-MED-002** | Bộ đếm Tồn kho & Tự động Trừ lùi | Quản lý Thuốc và Tủ thuốc |
| **FEAT-SCH-001** | Cấu hình Lịch trình Uống thuốc | Lịch trình & Báo thức |
| **FEAT-REM-001** | Nhắc nhở Ngoại tuyến & Báo thức Cục bộ | Lịch trình & Báo thức |
| **FEAT-INT-001** | Ghi nhận Nhật ký Uống thuốc & Trạng thái | Nhật ký & Tuân thủ |
| **FEAT-ADH-001** | Đo lường Tỷ lệ Tuân thủ & Chuỗi ngày Streak | Nhật ký & Tuân thủ |
| **FEAT-ALT-001** | Cảnh báo Khẩn cấp & Nhắc lịch Người phụ thuộc | Gia đình & Cảnh báo |
| **FEAT-FAM-001** | Quản lý Nhóm Gia đình & Người phụ thuộc | Gia đình & Cảnh báo |
| **FEAT-OCR-001** | Số hóa Đơn thuốc & Màn hình Kiểm duyệt | Đơn thuốc & OCR |
| **FEAT-SYNC-001** | Đồng bộ Ngoại tuyến & Phân giải Xung đột | Đồng bộ & Lưu trữ Cục bộ |
| **FEAT-AI-001** | Trợ lý Sức khỏe AI & Cấp quyền Phiên 24 giờ | Trợ lý AI & An toàn Y tế |
| **FEAT-MSG-001** | Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc | Bác sĩ & Tư vấn Chuyên môn |
| **FEAT-ADM-001** | Quản trị Xét duyệt Bác sĩ & Kiểm duyệt | Quản trị Hệ thống (Admin Web) |

---

## CHI TIẾT ĐẶC TẢ CÁC TÍNH NĂNG

### 1. Quản lý Tủ thuốc & Tồn kho (FEAT-MED-001)
**Bảng 1.1: Đặc tả tính năng Quản lý Tủ thuốc & Tồn kho**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-MED-001 |
| **Tên tính năng** | Quản lý Tủ thuốc & Tồn kho |
| **Tác nhân** | Bệnh nhân, Thành viên gia đình, Quản lý gia đình, Người chăm sóc |
| **Mục đích** | Quản lý toàn bộ danh mục thuốc trong tủ thuốc cá nhân và gia đình, hỗ trợ thêm thuốc từ danh mục chuẩn hoặc tự nhập ngoài danh mục, cảnh báo khi tồn kho thấp hoặc thuốc gần hết hạn. |
| **Phạm vi** | - Trong phạm vi: Tra cứu thuốc trong danh mục chuẩn bằng tìm kiếm mờ, thêm thuốc tự nhập ngoài danh mục, cấu hình số lượng tồn kho, hạn sử dụng (không bắt buộc, lưu theo từng hộp/lô thuốc), ngày mở nắp và hạn sau mở nắp (cho siro/thuốc mở nắp), cảnh báo sắp hết hạn và quá hạn, cảnh báo tồn kho thấp (dưới 2 ngày hoặc dưới 3 đơn vị).<br>- Ngoài phạm vi: Tự động phân tích tương tác hóa học giữa các thuốc. |
| **Tiền điều kiện** | Người dùng đã đăng nhập thành công vào ứng dụng và đang ở giao diện Tủ thuốc. |
| **Luồng xử lý chính** | 1. Người dùng nhấn nút "+ Thêm thuốc" và gõ tên thuốc cần tìm kiếm.<br>2. Hệ thống tìm kiếm trong danh mục thuốc chuẩn và hiển thị danh sách gợi ý.<br>3. Người dùng chọn loại thuốc phù hợp, hệ thống tự động điền các thông tin chuẩn: tên thuốc, hoạt chất, hàm lượng, đơn vị tính.<br>4. Người dùng nhập số lượng tồn kho ban đầu, hạn sử dụng (tùy chọn), vị trí để thuốc và nhấn "Lưu thuốc".<br>5. Bản ghi được lưu vào cơ sở dữ liệu và hiển thị ngay trên danh sách tủ thuốc. |
| **Luồng rẽ nhánh** | 2a. Nếu không tìm thấy thuốc trong danh mục chuẩn, người dùng bấm "Thêm thuốc ngoài danh mục" và tự nhập thông tin thuốc.<br>4a. Đối với siro hoặc thuốc cần theo dõi sau khi mở nắp, người dùng có thể nhập thêm Ngày mở nắp và Hạn dùng sau khi mở nắp. |
| **Quy tắc nghiệp vụ** | BR-MED-001, BR-MED-003, BR-MED-004 |
| **Tiêu chí nghiệm thu** | - Cho phép lưu thuốc ngoài danh mục khi tìm kiếm không có kết quả trong danh mục chuẩn.<br>- Trường Hạn sử dụng không bắt buộc; nếu có nhập thì hiển thị nhãn cảnh báo đỏ khi ngày hiện tại vượt quá hạn sử dụng hoặc nhãn vàng khi còn dưới 30 ngày; nếu không nhập thì không cảnh báo.<br>- Phát cảnh báo tồn kho thấp khi lượng tồn còn dưới 2 ngày uống hoặc dưới 3 đơn vị liều. |

---

### 2. Bộ đếm Tồn kho & Tự động Trừ lùi (FEAT-MED-002)
**Bảng 1.2: Đặc tả tính năng Bộ đếm Tồn kho & Tự động Trừ lùi**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-MED-002 |
| **Tên tính năng** | Bộ đếm Tồn kho & Tự động Trừ lùi |
| **Tác nhân** | Bệnh nhân, Thành viên gia đình, Người chăm sóc, Hệ thống tự động |
| **Mục đích** | Cho phép điều chỉnh nhanh số lượng tồn kho thuốc bằng bộ tăng giảm trên thẻ thuốc và tự động trừ lùi tồn kho khi người dùng xác nhận đã uống thuốc. |
| **Phạm vi** | Nút bấm tăng giảm nhanh `[-] Số lượng [+]` trên thẻ thuốc, tự động trừ số lượng theo liều khi bấm "Đã uống", hoàn trả lại tồn kho nếu hoàn tác cữ thuốc. |
| **Tiền điều kiện** | Bản ghi thuốc đang có số lượng tồn kho lớn hơn hoặc bằng 0. |
| **Luồng xử lý chính** | 1. Người dùng bấm trực tiếp nút `+` hoặc `-` trên thẻ thuốc, hoặc bấm xác nhận "Đã uống" trên lịch nhắc.<br>2. Hệ thống tự động tính toán lại số lượng tồn kho: `Số lượng mới = Số lượng cũ - Liều dùng`.<br>3. Số lượng mới được cập nhật tức thì vào cơ sở dữ liệu cục bộ.<br>4. Thẻ thuốc cập nhật hiển thị số lượng mới ngay lập tức. |
| **Luồng rẽ nhánh** | 1a. Người dùng mở hộp thoại thêm tồn kho nhanh và chọn các mức gợi ý (+5, +10, +20 viên), hệ thống tự động cộng dồn số lượng. |
| **Quy tắc nghiệp vụ** | BR-MED-002 |
| **Tiêu chí nghiệm thu** | - Số lượng tồn kho không được phép giảm dưới 0. Khi về 0 phải hiển thị cảnh báo hết thuốc.<br>- Khi hoàn tác một cữ thuốc đã xác nhận uống, hệ thống phải hoàn trả chính xác số lượng liều đã trừ. |

---

### 3. Cấu hình Lịch trình Uống thuốc (FEAT-SCH-001)
**Bảng 1.3: Đặc tả tính năng Cấu hình Lịch trình Uống thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-SCH-001 |
| **Tên tính năng** | Cấu hình Lịch trình Uống thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc (thiết lập cho Người phụ thuộc) |
| **Mục đích** | Thiết lập kế hoạch uống thuốc định kỳ theo tần suất, thời điểm gắn với bữa ăn và khoảng thời gian điều trị. |
| **Phạm vi** | Chọn thuốc, liều lượng, tần suất (hàng ngày, cách ngày, ngày trong tuần), thời điểm trước/sau/trong ăn, kiểm soát khoảng cách giữa các cữ uống. |
| **Tiền điều kiện** | Đã có thuốc trong Tủ thuốc hoặc trong Đơn thuốc đã lưu. |
| **Luồng xử lý chính** | 1. Người dùng chọn "+ Tạo lịch uống thuốc".<br>2. Chọn đối tượng áp dụng (bản thân hoặc người phụ thuộc).<br>3. Chọn loại thuốc, tần suất và cấu hình các mốc giờ uống trong ngày (Sáng, Trưa, Chiều, Tối).<br>4. Chọn thời điểm uống gắn với bữa ăn (Trước ăn, Sau ăn, Trong khi ăn).<br>5. Người dùng nhấn "Hoàn tất & Kích hoạt".<br>6. Hệ thống kiểm tra khoảng cách giữa các cữ uống và lưu lịch trình vào cơ sở dữ liệu. |
| **Luồng rẽ nhánh** | 6a. Nếu 2 cữ của cùng một loại thuốc được đặt cách nhau dưới 4 giờ, hệ thống hiển thị hộp thoại cảnh báo khoảng cách liều quá gần để người dùng xác nhận. |
| **Quy tắc nghiệp vụ** | BR-SCH-001, BR-SCH-002 |
| **Tiêu chí nghiệm thu** | - Tự động tạo đầy đủ các bản ghi mốc giờ uống tương ứng với số cữ trong ngày.<br>- Hiển thị cảnh báo màu vàng khi 2 cữ uống cách nhau dưới 4 giờ. |

---

### 4. Nhắc nhở Ngoại tuyến & Báo thức Cục bộ (FEAT-REM-001)
**Bảng 1.4: Đặc tả tính năng Nhắc nhở Ngoại tuyến & Báo thức Cục bộ**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-REM-001 |
| **Tên tính năng** | Nhắc nhở Ngoại tuyến & Báo thức Cục bộ |
| **Tác nhân** | Dịch vụ Báo thức thiết bị, Bệnh nhân |
| **Mục đích** | Đảm bảo thông báo nhắc nhở uống thuốc phát chuông đúng giờ ngay cả khi điện thoại không có kết nối mạng Internet (chế độ Ngoại tuyến). |
| **Phạm vi** | Đăng ký báo thức cục bộ trên máy cho 7 ngày tiếp theo, thông báo toàn màn hình kèm chuông, tự động gửi lại thông báo nhắc nhở sau mỗi 20 phút nếu chưa uống (tối đa 3 lần). |
| **Tiền điều kiện** | Đã có lịch trình uống thuốc được kích hoạt trên ứng dụng. |
| **Luồng xử lý chính** | 1. Đến đúng thời gian cữ thuốc đã định, thiết bị phát chuông báo và hiển thị thông báo toàn màn hình kèm tên thuốc, liều lượng và hình ảnh (nếu có).<br>2. Người dùng nhấn nút "Đã uống" trên thông báo.<br>3. Hệ thống ghi nhận trạng thái `Taken` và tự động trừ tồn kho thuốc tương ứng. |
| **Luồng rẽ nhánh** | 2a. Nếu người dùng chưa bấm xác nhận trong vòng 20 phút kể từ giờ hẹn, hệ thống tự động phát lại thông báo nhắc nhở (tối đa không quá 3 lần). |
| **Quy tắc nghiệp vụ** | BR-REM-001, BR-REM-002 |
| **Tiêu chí nghiệm thu** | - Thông báo phát chuông đúng giờ chính xác khi tắt hoàn toàn Wi-Fi và mạng di động 4G.<br>- Hỗ trợ tự động nhắc lại sau mỗi 20 phút nếu chưa uống (tối đa 3 lần). |

---

### 5. Ghi nhận Nhật ký Uống thuốc & Trạng thái (FEAT-INT-001)
**Bảng 1.5: Đặc tả tính năng Ghi nhận Nhật ký Uống thuốc & Trạng thái**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-INT-001 |
| **Tên tính năng** | Ghi nhận Nhật ký Uống thuốc & Trạng thái |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mục đích** | Ghi nhận chính xác hành vi uống thuốc thực tế của người dùng làm cơ sở đánh giá tuân thủ phác đồ điều trị. |
| **Phạm vi** | Ghi nhận trạng thái Đã uống (`Taken`) khi bấm xác nhận trong ngày, và Bỏ lỡ (`Missed`) sau 23:59 nếu chưa uống. Không áp dụng trạng thái Uống trễ, không có Bỏ qua cữ, và không có Uống bù; hỗ trợ trừ tồn kho thủ công bằng Bộ đếm Stepper trên thẻ thuốc nếu quên bấm app. |
| **Tiền điều kiện** | Có cữ thuốc đang hiển thị trên Trang chủ hoặc trong danh sách cữ thuốc. |
| **Luồng xử lý chính** | 1. Người dùng nhấn nút "Đã uống" trên thẻ cữ thuốc bất kỳ lúc nào trong ngày.<br>2. Hệ thống ghi nhận trạng thái `Taken`.<br>3. Hệ thống lưu bản ghi nhật ký và trừ tồn kho thuốc. |
| **Luồng rẽ nhánh** | 1a. Nếu kết thúc ngày (sau 23:59) mà cữ thuốc chưa được bấm uống, hệ thống tự động chốt trạng thái Bỏ lỡ (`Missed`).<br>1b. Trường hợp thực tế đã uống nhưng quên bấm trong ngày khiến cữ chuyển sang `Missed`, người dùng có thể điều chỉnh giảm số lượng trong tủ thuốc bằng nút giảm `[-]` trên thẻ thuốc. |
| **Quy tắc nghiệp vụ** | BR-INT-001, BR-INT-002 |
| **Tiêu chí nghiệm thu** | - Cữ thuốc được bấm "Đã uống" trong ngày chuyển sang trạng thái `Taken` và trừ tồn kho ngay lập tức.<br>- Cữ thuốc chưa uống sau 23:59 tự động chuyển sang trạng thái Bỏ lỡ (`Missed`).<br>- Không có tùy chọn Uống trễ, Bỏ qua hay Uống bù. |

---

### 6. Đo lường Tỷ lệ Tuân thủ & Chuỗi ngày Streak (FEAT-ADH-001)
**Bảng 1.6: Đặc tả tính năng Đo lường Tỷ lệ Tuân thủ & Chuỗi ngày Streak**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-ADH-001 |
| **Tên tính năng** | Đo lường Tỷ lệ Tuân thủ & Chuỗi ngày Streak |
| **Tác nhân** | Bệnh nhân, Quản lý gia đình, Người chăm sóc |
| **Mục đích** | Tính toán định lượng Tỷ lệ Tuân thủ điều trị (%) và Chuỗi ngày uống thuốc liên tục (Streak) nhằm tạo động lực duy trì thói quen uống thuốc. |
| **Phạm vi** | Công thức tính tỷ lệ tuân thủ, tăng chuỗi ngày khi hoàn thành 100% cữ thuốc trong ngày, cài lại chuỗi về 0 nếu sau 23:59 có cữ bị bỏ lỡ (`Missed`). |
| **Tiền điều kiện** | Đã có dữ liệu nhật ký uống thuốc được ghi nhận trong hệ thống. |
| **Luồng xử lý chính** | 1. Người dùng mở mục "Báo cáo" trên ứng dụng.<br>2. Hệ thống tính toán tỷ lệ tuân thủ theo công thức: `Số cữ Đã uống (Taken) / Tổng số cữ lên lịch (Scheduled) * 100%`.<br>3. Hệ thống tổng hợp Chuỗi ngày hiện tại (Current Streak) và Kỷ lục chuỗi dài nhất (Longest Streak).<br>4. Hiển thị báo cáo và biểu đồ phân bổ trực quan cho người dùng. |
| **Luồng rẽ nhánh** | Không có. |
| **Quy tắc nghiệp vụ** | BR-ADH-001, BR-ADH-002 |
| **Tiêu chí nghiệm thu** | - Chuỗi ngày tự động tăng thêm 1 ngày sau 23:59 nếu bệnh nhân hoàn thành 100% cữ thuốc trong ngày.<br>- Nếu sau 23:59 có cữ rơi vào `Missed`, chuỗi ngày tự động reset về 0.<br>- Xuất biểu đồ phân bổ cữ thuốc theo tuần và theo tháng. |

---

### 7. Cảnh báo Khẩn cấp & Nhắc lịch Người phụ thuộc cho Người chăm sóc (FEAT-ALT-001)
**Bảng 1.7: Đặc tả tính năng Cảnh báo Khẩn cấp & Nhắc lịch Người phụ thuộc cho Người chăm sóc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-ALT-001 |
| **Tên tính năng** | Cảnh báo Khẩn cấp & Nhắc lịch Người phụ thuộc cho Người chăm sóc |
| **Tác nhân** | Dịch vụ Cảnh báo hệ thống, Dịch vụ Thông báo thiết bị, Người chăm sóc, Bệnh nhân / Người phụ thuộc |
| **Mục đích** | - Hỗ trợ Người chăm sóc theo dõi lịch uống định kỳ của Người phụ thuộc qua thông báo nhắc cữ thuốc gửi về máy (khi người chăm sóc chủ động bật tính năng này riêng cho từng người phụ thuộc).<br>- Tự động phát hiện và gửi thông báo khẩn cấp (Caregiver Alert) đến điện thoại Người chăm sóc khi người bệnh bỏ lỡ 2 cữ thuốc liên tiếp. |
| **Phạm vi** | - Quản lý cấu hình bật/tắt nhận thông báo lịch nhắc cữ thuốc riêng biệt cho từng người phụ thuộc (`enable_dependent_reminders`).<br>- Gửi thông báo nhắc nhở cữ thuốc của Người phụ thuộc đến điện thoại Người chăm sóc đúng giờ hẹn.<br>- Giám sát tình trạng bỏ lỡ 2 cữ liên tiếp, gửi thông báo đẩy khẩn cấp (Push Notification), áp dụng khoảng chờ chống gửi tin quá mức 4 giờ (Cooldown). |
| **Tiền điều kiện** | - Người chăm sóc và Người phụ thuộc đã kết nối hợp lệ (`can_manage = true`).<br>- Đối với thông báo nhắc lịch định kỳ: Người chăm sóc đã bật tùy chọn "Nhận thông báo lịch nhắc uống thuốc" riêng cho Người phụ thuộc này.<br>- Đối với cảnh báo khẩn cấp: Người bệnh phát sinh 2 cữ thuốc bỏ lỡ liên tiếp. |
| **Luồng xử lý chính** | **A. Luồng Nhắc nhở lịch uống định kỳ của Người phụ thuộc**:<br>1. Đến đúng giờ hẹn cữ thuốc theo lịch trình của Người phụ thuộc, hệ thống kiểm tra cấu hình thông báo của Người chăm sóc liên kết.<br>2. Nếu Người chăm sóc đã bật tùy chọn nhận lịch nhắc riêng cho Người phụ thuộc này: Hệ thống gửi thông báo nhắc nhở đến thiết bị Người chăm sóc với nội dung: *"Đến cữ uống thuốc của [Tên người phụ thuộc]: [Tên thuốc], [Liều lượng]"*.<br>3. Người chăm sóc nhấn vào thông báo để xem chi tiết hoặc bấm xác nhận uống thay (`Taken`).<br><br>**B. Luồng Cảnh báo khẩn cấp khi bỏ lỡ 2 cữ liên tiếp**:<br>1. Hệ thống phát hiện cữ thuốc thứ hai liên tiếp của người bệnh rơi vào trạng thái Bỏ lỡ (Missed).<br>2. Hệ thống kiểm tra khoảng chờ chống spam (Cooldown 4 giờ).<br>3. Hệ thống gửi thông báo đẩy khẩn cấp đến điện thoại của Người chăm sóc: *"CẢNH BÁO: [Tên người phụ thuộc] đã bỏ lỡ 2 cữ thuốc liên tiếp. Vui lòng liên hệ kiểm tra"*.<br>4. Người chăm sóc nhấn vào thông báo để mở màn hình giám sát và bấm nút gọi điện nhắc nhở người thân. |
| **Luồng rẽ nhánh** | 1a. Nếu Người chăm sóc TẮT tùy chọn nhận lịch nhắc cho một Người phụ thuộc cụ thể: Hệ thống sẽ không gửi thông báo cữ định kỳ của người đó về máy Người chăm sóc; luồng cảnh báo khẩn cấp khi bỏ lỡ 2 cữ liên tiếp vẫn hoạt động bình thường.<br>2a. Nếu cảnh báo khẩn cấp tương tự đã được gửi trong vòng 4 giờ trước đó, hệ thống tạm hoãn phát cảnh báo mới theo cơ chế Cooldown. |
| **Quy tắc nghiệp vụ** | BR-ALT-001, BR-ALT-002, BR-ALT-003 |
| **Tiêu chí nghiệm thu** | - Giao diện cung cấp nút bật/tắt (Toggle Switch) nhận thông báo lịch nhắc thuốc được quản lý độc lập cho từng Người phụ thuộc trong danh sách chăm sóc.<br>- Khi BẬT: Điện thoại Người chăm sóc nhận được thông báo nhắc cữ chuẩn xác vào thời điểm cữ thuốc của Người phụ thuộc đến giờ hẹn.<br>- Khi TẮT: Điện thoại Người chăm sóc không nhận thông báo cữ định kỳ nhưng vẫn nhận Cảnh báo khẩn cấp nếu người phụ thuộc bỏ lỡ 2 cữ liên tiếp.<br>- Gửi thông báo khẩn cấp ngay khi cữ bỏ lỡ thứ 2 được ghi nhận, tuân thủ đúng khoảng thời gian Cooldown 4 giờ. |

---

### 8. Quản lý Nhóm Gia đình & Người phụ thuộc (FEAT-FAM-001)
**Bảng 1.8: Đặc tả tính năng Quản lý Nhóm Gia đình & Người phụ thuộc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-FAM-001 |
| **Tên tính năng** | Quản lý Nhóm Gia đình & Kết nối Chăm sóc |
| **Tác nhân** | Quản lý gia đình, Thành viên gia đình, Người chăm sóc, Bệnh nhân / Người phụ thuộc |
| **Mục đích** | Quản lý tủ thuốc dùng chung gia đình, thiết lập liên kết Người chăm sóc dựa trên yêu cầu và sự chấp thuận của người dùng, và kiểm soát chia sẻ hồ sơ y tế riêng tư. |
| **Phạm vi** | Tạo nhóm gia đình, gửi mã mời (hết hạn 7 ngày), quản lý tủ thuốc chung, gửi/chấp thuận yêu cầu kết nối chăm sóc (`Caregiver Consent Gate`), phân quyền đại diện quản lý cữ thuốc (`can_manage`). |
| **Tiền điều kiện** | Người dùng đã đăng nhập vào hệ thống. |
| **Luồng xử lý chính** | 1. Quản lý gia đình tạo nhóm mới và gửi mã mời cho các thành viên.<br>2. Thành viên nhập mã để tham gia nhóm và cùng sử dụng tủ thuốc gia đình.<br>3. Người dùng có nhu cầu chăm sóc gửi "Yêu cầu kết nối chăm sóc" tới người thân (hoặc người đại diện người phụ thuộc).<br>4. Người nhận mở thông báo và nhấn "Chấp nhận" để kích hoạt quyền chăm sóc.<br>5. Người chăm sóc có quyền theo dõi lịch, nhận cảnh báo khẩn cấp và xác nhận uống thuốc thay khi cần. |
| **Luồng rẽ nhánh** | 1a. Thành viên có thể chủ động chia sẻ tủ thuốc cá nhân ở chế độ chỉ xem (VIEW_ONLY) cho thành viên khác trong nhóm.<br>3a. Nếu người nhận từ chối yêu cầu kết nối, quyền chăm sóc không được kích hoạt. |
| **Quy tắc nghiệp vụ** | BR-FAM-001, BR-FAM-002, BR-FAM-003, BR-FAM-004 |
| **Tiêu chí nghiệm thu** | - Tất cả thành viên trong nhóm gia đình đều có quyền bình đẳng xem, thêm và sửa tồn kho trong tủ thuốc chung.<br>- Lời mời tham gia nhóm tự động hết hạn sau đúng 7 ngày.<br>- Quản lý gia đình không có quyền tự ý gán người chăm sóc; quyền chăm sóc chỉ kích hoạt khi User mục tiêu chấp thuận yêu cầu. |

---

### 9. Số hóa Đơn thuốc & Màn hình Kiểm duyệt (FEAT-OCR-001)
**Bảng 1.9: Đặc tả tính năng Số hóa Đơn thuốc & Màn hình Kiểm duyệt**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-OCR-001 |
| **Tên tính năng** | Số hóa Đơn thuốc & Màn hình Kiểm duyệt |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mục đích** | Chụp ảnh đơn thuốc giấy bằng camera, tự động bóc tách cấu trúc và bắt buộc người dùng rà soát, kiểm tra thực tế trên màn hình kiểm duyệt trước khi lưu vào hệ thống. |
| **Phạm vi** | Quét ảnh OCR, nhận dạng tên bác sĩ, chẩn đoán, danh sách thuốc, hiển thị form xác minh có thể chỉnh sửa, cấm tự động lưu trực tiếp kết quả thô. |
| **Tiền điều kiện** | Người dùng đã đăng nhập và đang ở màn hình Đơn thuốc. |
| **Luồng xử lý chính** | 1. Người dùng chụp ảnh đơn thuốc rõ nét và tải lên hệ thống.<br>2. Dịch vụ AI OCR nhận dạng và bóc tách các trường thông tin.<br>3. Hệ thống mở màn hình "Xác minh kết quả OCR" với các trường thông tin đã được điền sẵn.<br>4. Người dùng đối chiếu với ảnh gốc, chỉnh sửa lại nếu cần và nhấn "Xác nhận & Lưu đơn thuốc".<br>5. Đơn thuốc chính thức được lưu vào cơ sở dữ liệu. |
| **Luồng rẽ nhánh** | 2a. Nếu ảnh quá mờ không thể nhận dạng, hệ thống thông báo yêu cầu chụp lại hoặc chuyển sang nhập tay thủ công. |
| **Quy tắc nghiệp vụ** | BR-RX-001, BR-RX-002 |
| **Tiêu chí nghiệm thu** | - Tuyệt đối không tự động lưu dữ liệu OCR thô vào cơ sở dữ liệu mà bắt buộc phải qua bước người dùng bấm xác nhận.<br>- Toàn bộ các trường dữ liệu trên màn hình xác minh đều cho phép người dùng chỉnh sửa được. |

---

### 10. Đồng bộ Ngoại tuyến Hai chiều & Phân giải Xung đột (FEAT-SYNC-001)
**Bảng 1.10: Đặc tả tính năng Đồng bộ Ngoại tuyến Hai chiều & Phân giải Xung đột**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-SYNC-001 |
| **Tên tính năng** | Đồng bộ Ngoại tuyến Hai chiều & Phân giải Xung đột |
| **Tác nhân** | Bộ điều phối Đồng bộ hệ thống (SyncEngine), Bệnh nhân |
| **Mục đích** | Tự động phát hiện trạng thái mạng để đồng bộ dữ liệu hai chiều giữa cơ sở dữ liệu SQLite trên điện thoại và máy chủ trung tâm PostgreSQL; ưu tiên bản ghi có mốc thời gian cập nhật mới hơn và cung cấp hộp thoại xác nhận trực tiếp với người dùng khi xảy ra xung đột. |
| **Phạm vi** | Ghi nhật ký thay đổi khi ngoại tuyến, tự động gửi dữ liệu lên máy chủ khi có mạng, kéo dữ liệu mới nhất về máy, phân giải xung đột ưu tiên mốc thời gian mới hơn kết hợp hộp thoại xác nhận lựa chọn với người dùng. |
| **Tiền điều kiện** | Ứng dụng đã được khởi tạo cơ sở dữ liệu SQLite cục bộ và có kết nối mạng trở lại sau thời gian ngoại tuyến. |
| **Luồng xử lý chính** | 1. Khi thiết bị ngoại tuyến (mất mạng), mọi thao tác thêm/sửa/xóa đều được lưu trực tiếp vào SQLite cục bộ và ghi vào bảng nhật ký thay đổi `sync_change_log`.<br>2. Khi thiết bị có kết nối mạng trở lại, bộ điều phối tự động kích hoạt tiến trình đồng bộ ngầm.<br>3. Hệ thống đóng gói dữ liệu thay đổi gửi lên máy chủ và kéo các cập nhật mới từ máy chủ về máy.<br>4. Nếu không phát sinh xung đột, dữ liệu được cập nhật thành công và hiển thị trạng thái hoàn tất. |
| **Luồng rẽ nhánh** | 3a. Nếu xảy ra xung đột dữ liệu giữa máy và máy chủ:<br>- Hệ thống tự động ưu tiên bản ghi có mốc thời gian cập nhật mới hơn (`updated_at`).<br>- Đồng thời, hệ thống hiển thị hộp thoại xác nhận xung đột để người dùng trực tiếp đối chiếu 2 phiên bản dữ liệu và chủ động lựa chọn giữ bản ghi trên thiết bị hay bản ghi trên máy chủ.<br>3b. Sau khi người dùng xác nhận lựa chọn, hệ thống cập nhật bản ghi được chọn vào cả SQLite cục bộ và PostgreSQL máy chủ. |
| **Quy tắc nghiệp vụ** | BR-SYNC-001, ADR-001 |
| **Tiêu chí nghiệm thu** | - Ghi nhận 100% các thay đổi dữ liệu cục bộ vào nhật ký khi mất mạng.<br>- Tự động ưu tiên bản ghi có mốc thời gian cập nhật mới hơn khi phát sinh xung đột.<br>- Hiển thị hộp thoại so sánh trực quan và cho phép người dùng bấm xác nhận chọn phiên bản dữ liệu mong muốn.<br>- Tự động kích hoạt đồng bộ ngầm ngay khi kết nối mạng được phục hồi mà không làm gián đoạn trải nghiệm người dùng. |

---

### 11. Trợ lý Sức khỏe AI & Cấp quyền Phiên 24 giờ (FEAT-AI-001)
**Bảng 1.11: Đặc tả tính năng Trợ lý Sức khỏe AI & Cấp quyền Phiên 24 giờ**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-AI-001 |
| **Tên tính năng** | Trợ lý Sức khỏe AI & Cấp quyền Phiên 24 giờ |
| **Tác nhân** | Bệnh nhân |
| **Mục đích** | Cung cấp Trợ lý ảo giải thích hướng dẫn sử dụng thuốc từ Dược thư chính thống, áp dụng rào chắn an toàn y tế và cơ chế bảo vệ quyền riêng tư qua phiên cấp quyền có thời hạn đúng 24 giờ. |
| **Phạm vi** | Hộp thoại cấp quyền rõ ràng (mặc định tắt), phiên làm việc tự hết hạn sau 24 giờ, rào chắn từ chối chẩn đoán bệnh lý, luôn kèm tuyên bố miễn trừ trách nhiệm y tế. |
| **Tiền điều kiện** | Người dùng đã đăng nhập vào ứng dụng và mở mục Trợ lý AI. |
| **Luồng xử lý chính** | 1. Người dùng mở mục "Trợ lý AI".<br>2. Hệ thống hiển thị hộp thoại cấp quyền riêng tư với các tùy chọn: `[ ] Tủ thuốc cá nhân`, `[ ] Đơn thuốc gần nhất` (mặc định toàn bộ ở trạng thái TẮT).<br>3. Người dùng tích chọn phạm vi dữ liệu muốn chia sẻ và nhấn "Bắt đầu phiên (24h)".<br>4. Người dùng gửi câu hỏi về cách dùng thuốc.<br>5. Trợ lý AI phân tích dựa trên tài liệu Dược chính thống và dữ liệu được cấp quyền để trả lời ngắn gọn, dễ hiểu kèm lời khuyến nghị tham khảo ý kiến bác sĩ. |
| **Luồng rẽ nhánh** | 4a. Nếu người dùng yêu cầu chẩn đoán bệnh hoặc kê đơn, Trợ lý AI từ chối trả lời chẩn đoán và hướng dẫn người dùng liên hệ bác sĩ chuyên khoa. |
| **Quy tắc nghiệp vụ** | BR-AI-001, BR-AI-002 |
| **Tiêu chí nghiệm thu** | - Các nút tích chọn cấp quyền mặc định luôn ở trạng thái TẮT.<br>- Phiên cấp quyền có hiệu lực chính xác trong 24 giờ. Hết 24 giờ hệ thống tự động yêu cầu cấp quyền lại.<br>- Mọi câu trả lời của AI đều có kèm dòng Tuyên bố miễn trừ trách nhiệm y tế. |

---

### 12. Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc (FEAT-MSG-001)
**Bảng 1.12: Đặc tả tính năng Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-MSG-001 |
| **Tên tính năng** | Tư vấn Bác sĩ & Chia sẻ Thẻ Đơn thuốc |
| **Tác nhân** | Bệnh nhân, Bác sĩ đã xác thực |
| **Mục đích** | Tạo kênh trò chuyện tư vấn riêng tư giữa Bệnh nhân và Bác sĩ chuyên khoa đã được xác thực, hỗ trợ đính kèm thẻ đơn thuốc thu gọn vào phòng chat. |
| **Phạm vi** | Gửi yêu cầu tư vấn, chấp nhận/từ chối kết nối, nhắn tin thời gian thực, đính kèm thẻ đơn thuốc hoặc kết quả xét nghiệm. |
| **Tiền điều kiện** | Bệnh nhân và Bác sĩ đều đã đăng nhập; Bác sĩ đã được Quản trị viên phê duyệt xác thực. |
| **Luồng xử lý chính** | 1. Bệnh nhân tìm bác sĩ theo chuyên khoa và gửi yêu cầu tư vấn.<br>2. Bác sĩ nhận yêu cầu và bấm "Chấp nhận".<br>3. Phòng chat 1-1 được kích hoạt giữa hai bên.<br>4. Bệnh nhân bấm nút đính kèm thẻ y tế, chọn đơn thuốc cần hỏi.<br>5. Hệ thống đóng gói đơn thuốc thành thẻ trực quan hiển thị trong khung chat để Bác sĩ xem và tư vấn chính xác. |
| **Luồng rẽ nhánh** | 2a. Nếu bác sĩ từ chối yêu cầu, hệ thống gửi thông báo cho bệnh nhân và đóng luồng kết nối. |
| **Quy tắc nghiệp vụ** | BR-DOC-001, BR-DOC-002 |
| **Tiêu chí nghiệm thu** | - Bác sĩ chỉ có thể xem được các đơn thuốc hoặc kết quả xét nghiệm mà bệnh nhân chủ động đính kèm vào khung chat.<br>- Chỉ mở phòng chat khi có sự đồng thuận kết nối giữa hai bên. |

---

### 13. Quản trị Xét duyệt Bác sĩ & Kiểm duyệt (FEAT-ADM-001)
**Bảng 1.13: Đặc tả tính năng Quản trị Xét duyệt Bác sĩ & Kiểm duyệt**

| Mục | Nội dung |
| :--- | :--- |
| **Mã tính năng** | FEAT-ADM-001 |
| **Tên tính năng** | Quản trị Xét duyệt Bác sĩ & Kiểm duyệt |
| **Tác nhân** | Quản trị viên hệ thống, Bác sĩ |
| **Mục đích** | Cung cấp cổng Web Quản trị để xét duyệt chứng chỉ hành nghề của Bác sĩ (bắt buộc nhập lý do khi từ chối) và quản lý khóa/mở khóa tài khoản người dùng vi phạm. |
| **Phạm vi** | Danh sách hồ sơ bác sĩ chờ duyệt, xem ảnh chứng chỉ gốc, phê duyệt cấp tích xanh, từ chối kèm lý do bắt buộc, quản lý trạng thái tài khoản người dùng. |
| **Tiền điều kiện** | Quản trị viên đã đăng nhập vào Trang Quản trị Web (Admin Web Portal). |
| **Luồng xử lý chính** | 1. Quản trị viên mở danh sách "Xét duyệt Bác sĩ" trên trang quản trị.<br>2. Nhấn xem chi tiết hồ sơ và ảnh chứng chỉ hành nghề gốc của bác sĩ.<br>3. Nếu hồ sơ hợp lệ: Bấm "Phê duyệt", hệ thống cập nhật trạng thái `verified` và gắn Huy hiệu Tích xanh.<br>4. Nếu hồ sơ không hợp lệ: Bấm "Từ chối", hệ thống hiển thị hộp thoại bắt buộc nhập lý do từ chối.<br>5. Quản trị viên nhập lý do và bấm xác nhận, hệ thống lưu lý do và thông báo phản hồi cho bác sĩ. |
| **Luồng rẽ nhánh** | 1a. Quản trị viên có thể tìm kiếm tài khoản người dùng vi phạm và thực hiện khóa tài khoản để vô hiệu hóa quyền truy cập ngay lập tức. |
| **Quy tắc nghiệp vụ** | BR-ADM-001, BR-ADM-002, BR-DOC-002 |
| **Tiêu chí nghiệm thu** | - Bắt buộc phải nhập lý do cụ thể khi thực hiện từ chối hồ sơ bác sĩ.<br>- Tự động kích hoạt hoặc thu hồi Huy hiệu Bác sĩ Chuyên khoa tương ứng với trạng thái phê duyệt. |
