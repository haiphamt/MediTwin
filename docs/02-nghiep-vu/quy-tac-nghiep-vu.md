# BỘ QUY TẮC NGHIỆP VỤ CỐT LÕI (BUSINESS RULES SPECIFICATION - MEDITWIN)

Tài liệu này chuẩn hóa toàn bộ các Quy tắc Nghiệp vụ (**Business Rules - BR**) bắt buộc của hệ sinh thái **MediTwin**. Đây là căn cứ tối cao duy nhất để các đội ngũ Lập trình, Thiết kế CSDL, Triển khai AI và Kiểm thử đối soát tính đúng đắn.

---

## 1. PHÂN HỆ QUẢN LÝ THUỐC & TỒN KHO

### BR-MED-001: Khởi tạo Thuốc từ Danh mục vs Thuốc Tự nhập
* **Mục đích**: Chuẩn hóa dữ liệu dược phẩm đồng thời cho phép người dùng lưu trữ các loại thuốc đặc thù ngoài danh mục.
* **Tác nhân áp dụng**: Bệnh nhân, Thành viên gia đình, Quản lý gia đình, Người chăm sóc.
* **Quy tắc**:
  1. Khi người dùng nhập tên thuốc tìm kiếm, hệ thống tìm kiếm trong Cơ sở dữ liệu Dược tham chiếu (`Drug Database`).
  2. Nếu tìm thấy: Hệ thống tự động điền các thông tin chuẩn hóa: Tên chuẩn, Hoạt chất, Hàm lượng, Đơn vị tính và gán mã `DrugID`.
  3. Nếu không tìm thấy hoặc người dùng chọn "Thêm thuốc tự nhập": Cho phép tự nhập tên thuốc tùy ý, gán cờ `IsCustomDrug = TRUE` và `DrugID = NULL`.
* **Ràng buộc**: Bắt buộc phải có Tên thuốc và Đơn vị tính mới cho phép lưu.

---

### BR-MED-002: Quản lý Tồn kho & Tự động Trừ lùi khi Uống thuốc
* **Mục đích**: Tự động theo dõi số lượng thuốc còn lại trong tủ, tránh tình trạng hết thuốc đột ngột.
* **Tác nhân áp dụng**: Hệ thống Backend, SQLite cục bộ, Bệnh nhân.
* **Quy tắc**:
  1. Khi người dùng xác nhận đã uống một cữ thuốc (`Taken` hoặc `Taken Late`): Hệ thống tự động trừ tồn kho: `Số lượng mới = Số lượng cũ - Liều lượng cữ uống`.
  2. Nếu số lượng sau khi trừ $\le 0$: Hệ thống ghi nhận số lượng về `0` và hiển thị cảnh báo: *"Tủ thuốc đã hết loại thuốc này, vui lòng bổ sung"*.
  3. Nếu người dùng hủy xác nhận uống thuốc: Hệ thống tự động cộng hoàn trả lại đúng số lượng liều đã trừ trước đó.
* **Ngoại lệ**: Nếu người dùng không cài đặt số lượng tồn kho (chế độ không theo dõi tồn kho) thì bỏ qua bước trừ lùi.

---

### BR-MED-003: Cảnh báo Ngưỡng Tồn kho thấp & Thuốc Hết hạn
* **Mục đích**: Ngăn ngừa nguy cơ uống phải thuốc quá hạn hoặc gián đoạn điều trị do hết thuốc.
* **Tác nhân áp dụng**: Bộ điều phối Thông báo, Bệnh nhân, Người chăm sóc.
* **Quy tắc**:
  1. **Cảnh báo tồn kho thấp**: Khi số lượng tồn kho còn dưới 3 ngày uống theo lịch hoặc dưới 5 đơn vị liều, hệ thống hiển thị biểu tượng cảnh báo màu vàng cam trên thẻ thuốc và gửi thông báo nhắc mua bổ sung.
  2. **Cảnh báo hạn sử dụng**:
     - *Sắp hết hạn*: Còn dưới 30 ngày tính đến ngày hết hạn $\rightarrow$ Hiển thị nhãn cảnh báo màu vàng.
     - *Đã quá hạn*: Ngày hiện tại lớn hơn ngày hết hạn $\rightarrow$ Hiển thị nhãn cảnh báo màu đỏ đậm: *"ĐÃ HẾT HẠN - KHÔNG ĐƯỢC UỐNG"*, đồng thời hiển thị hộp thoại cảnh báo nguy hiểm khi mở lịch uống thuốc này.

---

### BR-MED-004: Xử lý Trùng lặp Thuốc trong cùng một Tủ
* **Mục đích**: Tránh tạo nhiều bản ghi rác cho cùng một loại thuốc trong một tủ thuốc.
* **Tác nhân áp dụng**: Bệnh nhân, Thành viên gia đình.
* **Quy tắc**:
  1. Khi thêm thuốc mới nếu trùng hoàn toàn `DrugID` hoặc trùng Tên thuốc + Hàm lượng với thuốc đã có trong tủ:
  2. Hệ thống hiển thị hộp thoại: *"Thuốc này đã có trong tủ thuốc. Bạn có muốn cộng dồn số lượng tồn kho mới vào thuốc cũ không?"*.
  3. Nếu chọn "Cộng dồn": Hệ thống cộng dồn số lượng tồn kho và cập nhật lại hạn sử dụng (nếu hạn mới xa hơn).
  4. Nếu chọn "Tạo bản ghi mới": Hệ thống cho phép tạo bản ghi độc lập (phục vụ trường hợp khác số lô hoặc khác hạn dùng).

---

## 2. PHÂN HỆ ĐƠN THUỐC & SỐ HÓA OCR

### BR-RX-001: Kiểm duyệt Bắt buộc Kết quả Quét ảnh
* **Mục đích**: Đảm bảo an toàn y khoa, không để sai sót nhận dạng AI ảnh hưởng trực tiếp đến dữ liệu điều trị.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc.
* **Quy tắc**:
  1. Dữ liệu trích xuất từ OCR (Tên bác sĩ, Chẩn đoán, Danh sách thuốc, Liều dùng) **TUYỆT ĐỐI KHÔNG ĐƯỢC LƯU TRỰC TIẾP** vào cơ sở dữ liệu.
  2. Hệ thống bắt buộc điều hướng người dùng sang màn hình **Xác minh Kết quả OCR (Verification Screen)**.
  3. Tất cả các trường thông tin đều ở dạng biểu mẫu chỉnh sửa được.
  4. Chỉ khi người dùng đối chiếu với đơn gốc và bấm nút "Xác nhận & Lưu đơn thuốc", dữ liệu mới được ghi nhận chính thức vào cơ sở dữ liệu.

---

### BR-RX-002: Xử lý Thuốc Quét OCR không khớp Danh mục
* **Mục đích**: Đảm bảo trải nghiệm liền mạch ngay cả khi đơn thuốc viết tay hoặc dùng biệt dược hiếm.
* **Tác nhân áp dụng**: Bệnh nhân, Dịch vụ OCR Backend.
* **Quy tắc**:
  1. Khi OCR nhận diện một tên thuốc từ ảnh, hệ thống chạy tìm kiếm đối soát với Drug DB.
  2. Nếu độ tương đồng $\ge 80\%$: Hệ thống tự động gợi ý tên chuẩn hóa kèm nhãn *"Đã khớp danh mục"*.
  3. Nếu độ tương đồng $< 80\%$: Hệ thống giữ nguyên chuỗi văn bản nhận dạng được, gắn nhãn *"Thuốc tự nhập (Chưa khớp danh mục)"* và cho phép người dùng gõ lại hoặc giữ nguyên dạng Custom Drug.

---

### BR-RX-003: Quản lý Vòng đời & Trạng thái Đơn thuốc
* **Mục đích**: Theo dõi tính hiệu lực của đợt điều trị.
* **Các trạng thái**:
  - `active` (Đang điều trị): Đơn thuốc có ít nhất một lịch uống thuốc đang chạy.
  - `completed` (Đã hoàn thành): Tất cả các lịch uống thuốc thuộc đơn đã kết thúc thời gian điều trị.
  - `archived` (Lưu trữ): Người dùng chủ động lưu trữ đơn thuốc cũ để tra cứu lịch sử khám bệnh.
* **Quy tắc**: Khi người dùng chỉnh sửa hoặc xóa một Đơn thuốc, hệ thống hiển thị thông báo hỏi người dùng có muốn đồng thời cập nhật hoặc hủy các Lịch trình uống thuốc liên kết với đơn này hay không.

---

## 3. PHÂN HỆ LỊCH TRÌNH UỐNG THUỐC

### BR-SCH-001: Quy tắc Cấu hình Lịch trình Dùng thuốc
* **Mục đích**: Định nghĩa đầy đủ các tham số cần thiết cho một kế hoạch uống thuốc chuẩn y khoa.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc.
* **Quy tắc cấu hình bắt buộc**:
  1. **Thuốc chỉ định**: Phải chọn từ Tủ thuốc cá nhân/gia đình hoặc chọn từ Đơn thuốc đã lưu.
  2. **Liều lượng mỗi lần**: Số lượng cụ thể (ví dụ: 1 viên, 2 gói, 5 ml) và đơn vị tính $> 0$.
  3. **Tần suất dùng thuốc**: Hỗ trợ 3 chế độ:
     - *Hàng ngày*: Chọn các khung giờ uống cố định trong ngày (1 cữ, 2 cữ, 3 cữ, 4 cữ/ngày).
     - *Cách ngày*: Uống cách nhau N ngày (ví dụ: cách 1 ngày, cách 2 ngày).
     - *Ngày cố định trong tuần*: Chọn các thứ cụ thể (ví dụ: Thứ 2, Thứ 4, Thứ 6).
  4. **Thời điểm gắn với bữa ăn**: Trước ăn (30 phút), Sau ăn (30 phút), Trong khi ăn, hoặc Không phụ thuộc bữa ăn.
  5. **Thời gian điều trị**: Bắt buộc có Ngày bắt đầu. Ngày kết thúc có thể xác định (theo đơn) hoặc không thời hạn (đối với bệnh mạn tính).

---

### BR-SCH-002: Kiểm soát Xung đột Giờ uống & Khoảng cách Liều
* **Mục đích**: Hạn chế người dùng vô tình đặt lịch uống dồn dập trong khoảng thời gian quá ngắn.
* **Tác nhân áp dụng**: Giao diện người dùng, Backend Validator.
* **Quy tắc**:
  1. Nếu người dùng cài đặt 2 cữ uống của **CÙNG MỘT LOẠI THUỐC** có khoảng cách thời gian dưới 4 giờ: Hệ thống hiển thị cảnh báo màu vàng: *"Khoảng cách giữa 2 cữ uống thuốc này dưới 4 giờ. Vui lòng kiểm tra lại hướng dẫn của bác sĩ"*.
  2. Cảnh báo mang tính khuyến cáo, hệ thống không chặn hoàn toàn nếu người dùng xác nhận đó là chỉ định đặc biệt từ bác sĩ.

---

## 4. PHÂN HỆ THÔNG BÁO NHẮC NHỞ

### BR-REM-001: Cơ chế Kích hoạt Thông báo Ngoại tuyến
* **Mục đích**: Đảm bảo 100% chuông báo và thông báo nhắc nhở được kích hoạt đúng giờ ngay cả khi thiết bị không có mạng Internet.
* **Tác nhân áp dụng**: Bộ điều phối Thông báo cục bộ trên thiết bị (SQLite + Local Alarm Manager).
* **Quy tắc**:
  1. Mỗi khi Lịch trình được tạo hoặc cập nhật, ứng dụng di động tự động đăng ký các mốc báo thức cục bộ trên hệ điều hành cho 7 ngày tiếp theo.
  2. Tại đúng thời điểm hẹn cữ thuốc, ứng dụng phát thông báo toàn màn hình kèm chuông báo và nút thao tác nhanh: **[ĐÃ UỐNG]** và **[NHẮC LẠI SAU 10 PHÚT]**.

---

### BR-REM-002: Cơ chế Nhắc lại & Leo thang Nhắc nhở
* **Mục đích**: Hạn chế tối đa việc người dùng bỏ quên thuốc khi đang bận công việc.
* **Tác nhân áp dụng**: Bộ điều phối Thông báo.
* **Quy tắc**:
  1. Nếu người dùng nhấn **[NHẮC LẠI SAU 10 PHÚT]** (Snooze): Hệ thống tạm ẩn thông báo và kích hoạt lại sau đúng 10 phút. Một cữ thuốc cho phép nhắc lại tối đa 3 lần (tổng cộng 30 phút).
  2. Nếu sau 30 phút kể từ giờ hẹn mà người dùng không có tương tác: Hệ thống phát một thông báo nhắc nhở thứ hai với mức độ ưu tiên cao: *"Bạn có cữ thuốc lúc [Giờ] chưa xác nhận uống"*.

---

## 5. PHÂN HỆ NHẬT KÝ XÁC NHẬN UỐNG THUỐC

### BR-INT-001: Định nghĩa Trạng thái & Cửa sổ Xác nhận
* **Mục đích**: Phân loại chính xác hành vi tuân thủ điều trị thực tế của người dùng dựa trên trục thời gian.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc.
* **Quy tắc phân loại trạng thái**:
  1. **Cửa sổ xác nhận cho phép**: Từ trước giờ hẹn 30 phút đến sau giờ hẹn 120 phút.
  2. **Trạng thái `Taken` (Đã uống đúng giờ)**: Người dùng bấm xác nhận trong khoảng thời gian từ [-30 phút, +30 phút] so với giờ hẹn.
  3. **Trạng thái `Taken Late` (Đã uống trễ)**: Người dùng bấm xác nhận trong khoảng thời gian từ (+30 phút, +120 phút] sau giờ hẹn.
  4. **Trạng thái `Missed` (Bỏ lỡ)**: Quá 120 phút tính từ giờ hẹn mà không có thao tác xác nhận $\rightarrow$ Hệ thống tự động chuyển trạng thái cữ thuốc sang `Missed`.
  5. **Trạng thái `Skipped` (Chủ động bỏ qua)**: Người dùng bấm "Bỏ qua cữ này", bắt buộc chọn lý do: *Bị nôn ói / Quên mang thuốc / Bác sĩ chỉ định ngưng / Khác*. Cữ thuốc bỏ qua có lý do y tế hợp lệ sẽ không bị trừ điểm trong tỷ lệ tuân thủ.

---

### BR-INT-002: Quy tắc Xác nhận Bù & Chỉnh sửa Lịch sử
* **Mục đích**: Cho phép người dùng cập nhật lại đúng thực tế nếu đã uống thuốc nhưng quên bấm app tại thời điểm uống.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc.
* **Quy tắc**:
  1. Người dùng được phép bấm vào một cữ thuốc đã bị đánh dấu `Missed` trong ngày hiện tại để chuyển thành `Taken Late` (Uống bù).
  2. Khi xác nhận bù, hệ thống yêu cầu người dùng chọn giờ uống thực tế và tự động trừ tồn kho thuốc tương ứng.
  3. Người dùng không được phép sửa đổi lịch sử uống thuốc của các ngày trước đó quá 48 giờ để bảo đảm tính trung thực của dữ liệu điều trị.

---

## 6. PHÂN HỆ ĐO LƯỜNG TUÂN THỦ ĐIỀU TRỊ

### BR-ADH-001: Công thức Tính Tỷ lệ Tuân thủ
* **Mục đích**: Định lượng mức độ tuân thủ phác đồ điều trị theo tuần, tháng để người dùng và bác sĩ đánh giá hiệu quả.
* **Tác nhân áp dụng**: Bộ phân tích Dữ liệu, Bảng điều khiển.
* **Công thức chuẩn**:
  $$\text{Tỷ lệ Tuân thủ (\%)} = \frac{\text{Số cữ Đúng giờ (Taken) + Số cữ Trễ (Taken Late)}}{\text{Tổng số cữ lên lịch} - \text{Số cữ Bỏ qua có lý do y tế}} \times 100\%$$
* **Phân loại mức độ tuân thủ**:
  - $\ge 90\%$: **Rất tốt** (Màu xanh lục - Đạt mục tiêu kiểm soát bệnh).
  - $75\% - 89\%$: **Trung bình** (Màu vàng - Cần cải thiện).
  - $< 75\%$: **Kém / Nguy cơ cao** (Màu đỏ - Cần sự can thiệp và nhắc nhở từ người thân/bác sĩ).

---

### BR-ADH-002: Thuật toán Chuỗi ngày Tuân thủ
* **Mục đích**: Tạo động lực tâm lý khuyến khích người bệnh duy trì thói quen uống thuốc đều đặn.
* **Tác nhân áp dụng**: Bộ phân tích Dữ liệu.
* **Quy tắc tính toán**:
  1. Một ngày được tính là **Hoàn thành đạt chuẩn** khi và chỉ khi: 100% các cữ thuốc được lên lịch trong ngày đó ở trạng thái `Taken`, `Taken Late` hoặc `Skipped có lý do`.
  2. **Tăng chuỗi**: Nếu ngày hôm nay hoàn thành đạt chuẩn $\rightarrow \text{Streak} = \text{Streak} + 1\text{ ngày}$.
  3. **Quy tắc Reset**: Nếu trong ngày có **bất kỳ 1 cữ thuốc nào bị rơi vào trạng thái `Missed`** mà không được xác nhận bù trước 23:59 cùng ngày $\rightarrow$ Chuỗi `Streak` bị reset về `0`.
  4. Hệ thống ghi nhận kỷ lục `Longest Streak` (Chuỗi ngày dài nhất) để người dùng theo dõi tiến bộ.

---

## 7. PHÂN HỆ QUẢN LÝ GIA ĐÌNH & TỦ THUỐC CHUNG

### BR-FAM-001: Quyền Bình đẳng trong Tủ thuốc Gia đình
* **Mục đích**: Đảm bảo các thành viên trong gia đình đều có thể theo dõi và cập nhật số lượng thuốc dùng chung.
* **Tác nhân áp dụng**: Quản lý gia đình, Thành viên gia đình.
* **Quy tắc**:
  1. Mọi thành viên trong nhóm gia đình đều có quyền ngang nhau: Xem, Thêm thuốc mới, Sửa thông tin, Cập nhật tồn kho và Xóa thuốc trong **Tủ thuốc chung của gia đình**.
  2. Mọi thao tác thêm/sửa/xóa thuốc chung đều được ghi vết lịch sử rõ ràng (Ai đã sửa, vào thời gian nào, số lượng thay đổi ra sao).

---

### BR-FAM-002: Vòng đời Lời mời Gia đình
* **Mục đích**: Đảm bảo an toàn và bảo mật khi mời thành viên vào nhóm gia đình.
* **Tác nhân áp dụng**: Quản lý gia đình, Người được mời.
* **Quy tắc**:
  1. Lời mời tham gia gia đình được gửi qua Email hoặc Mã mời 6 ký tự.
  2. **Thời hạn hiệu lực**: Lời mời có giá trị trong vòng **7 ngày**. Sau 7 ngày, trạng thái tự động chuyển sang hết hạn (`expired`).
  3. Khi người được mời bấm "Chấp nhận", tài khoản được thêm vào danh sách thành viên và mở quyền truy cập tủ thuốc chung.

---

### BR-FAM-003: Quản lý Người phụ thuộc & Quyền Đại diện
* **Mục đích**: Hỗ trợ chăm sóc trẻ em và người già không có khả năng tự sử dụng ứng dụng.
* **Tác nhân áp dụng**: Quản lý gia đình, Người chăm sóc.
* **Quy tắc**:
  1. Chỉ có `Family Manager` mới có quyền tạo hồ sơ **Người phụ thuộc (Dependent)** trong nhóm gia đình.
  2. Khi tạo Người phụ thuộc, Quản lý chỉ định ít nhất một `Caregiver` (Người chăm sóc) trong gia đình và cấp quyền `CanManage = TRUE`.
  3. Người có quyền `CanManage` được quyền: Quét đơn thuốc hộ, tạo lịch uống thuốc hộ, nhận thông báo nhắc nhở hộ và bấm xác nhận đã uống thuốc hộ cho Người phụ thuộc.

---

### BR-FAM-004: Kiểm soát Chia sẻ Hồ sơ Riêng tư
* **Mục đích**: Tôn trọng quyền riêng tư cá nhân của các thành viên độc lập trong gia đình.
* **Tác nhân áp dụng**: Thành viên gia đình, Quản lý gia đình.
* **Quy tắc**:
  1. Mặc định khi tham gia gia đình, hồ sơ đơn thuốc và lịch uống thuốc cá nhân của thành viên là **HOÀN TOÀN RIÊNG TƯ**.
  2. Thành viên có thể chủ động chọn chia sẻ: Bật tùy chọn *"Chia sẻ lịch uống thuốc cho gia đình theo dõi"*.
  3. Thành viên có quyền thu hồi quyền chia sẻ bất kỳ lúc nào, khi đó các thành viên khác lập tức không còn thấy dữ liệu cá nhân của người này.

---

## 8. PHÂN HỆ CẢNH BÁO KHẨN CẤP NGƯỜI THÂN

### BR-ALT-001: Điều kiện Kích hoạt Cảnh báo 2 Liều Liên tiếp
* **Mục đích**: Phát hiện kịp thời nguy cơ bỏ điều trị ở người già hoặc bệnh nhân mạn tính để người thân can thiệp hỗ trợ.
* **Tác nhân áp dụng**: Dịch vụ Cảnh báo, Người chăm sóc, Quản lý gia đình.
* **Quy tắc đếm 2 liều liên tiếp**:
  1. Sự kiện **Caregiver Alert** được kích hoạt khi xảy ra 1 trong 2 trường hợp:
     - *Theo thuốc*: Bệnh nhân bỏ lỡ (`Missed`) **2 cữ uống liên tiếp của CÙNG MỘT LOẠI THUỐC**.
     - *Theo ngày*: Bệnh nhân bỏ lỡ **2 khung giờ uống thuốc liên tiếp bất kỳ trong cùng một ngày**.
  2. Khi điều kiện thỏa mãn: Hệ thống lập tức gửi thông báo đẩy khẩn cấp đến toàn bộ các tài khoản Người chăm sóc (`Caregiver`) và Quản lý gia đình có liên kết.
  3. Nội dung thông báo: *"CẢNH BÁO: [Tên người thân] đã bỏ lỡ 2 cữ thuốc liên tiếp. Vui lòng liên hệ kiểm tra"*.

---

### BR-ALT-002: Cơ chế Chống Spam & Giới hạn Tần suất Cảnh báo
* **Mục đích**: Tránh gây hoang mang và phiền hà cho người thân khi hệ thống gửi thông báo lặp đi lặp lại.
* **Tác nhân áp dụng**: Dịch vụ Cảnh báo.
* **Quy tắc**:
  1. Sau khi đã gửi một thông báo Caregiver Alert cho một trường hợp cụ thể, hệ thống rơi vào trạng thái chờ (Cooldown) trong vòng **4 giờ**.
  2. Trong 4 giờ này, nếu người bệnh tiếp tục bỏ lỡ liều khác, hệ thống chỉ cập nhật nhật ký mà không gửi thêm thông báo đẩy mới, trừ khi người chăm sóc chủ động mở ứng dụng để kiểm tra.

---

## 9. PHÂN HỆ TRỢ LÝ SỨC KHỎE AI

### BR-AI-001: Cấp quyền Tạm thời theo Phiên 24 Giờ
* **Mục đích**: Bảo vệ bí mật thông tin y tế cá nhân, ngăn chặn AI truy cập dữ liệu khi chưa được phép.
* **Tác nhân áp dụng**: Bệnh nhân.
* **Quy tắc**:
  1. Khi bắt đầu phiên hỏi đáp mới với Trợ lý AI yêu cầu tra cứu dựa trên dữ liệu cá nhân:
  2. Hệ thống hiển thị hộp thoại yêu cầu người dùng xác nhận các danh mục dữ liệu cho phép AI đọc: `[ ] Danh mục Tủ thuốc`, `[ ] Danh sách Đơn thuốc hiện tại` (mặc định các nút tích chọn luôn ở trạng thái **TẮT**).
  3. Quyền truy cập chỉ có giá trị hiệu lực chính xác trong vòng **24 giờ** (`ExpiresAt = CreatedAt + 24h`).
  4. Khi hết 24 giờ, quyền truy cập tự động hết hạn và hệ thống yêu cầu cấp quyền lại nếu muốn tiếp tục phân tích.

---

### BR-AI-002: Rào chắn An toàn Y tế & Tuyên bố Miễn trừ
* **Mục đích**: Ngăn ngừa rủi ro người dùng hiểu nhầm AI là bác sĩ điều trị và tự ý thay đổi liều lượng thuốc.
* **Tác nhân áp dụng**: Dịch vụ AI Backend.
* **Quy tắc an toàn bắt buộc**:
  1. **Tuyên bố miễn trừ trách nhiệm**: Mọi câu trả lời của Trợ lý AI đều bắt buộc kèm dòng lưu ý: *"Thông tin do AI cung cấp chỉ mang tính chất tham khảo từ tài liệu Dược chính thống, không thay thế chỉ định và chẩn đoán của Bác sĩ chuyên khoa"*.
  2. **Cấm chẩn đoán & Kê đơn**: Nếu người dùng hỏi câu hỏi yêu cầu chẩn đoán bệnh lý, AI bắt buộc phải từ chối đưa ra kết luận bệnh và hướng dẫn người dùng: *"Triệu chứng của bạn cần được thăm khám trực tiếp tại cơ sở y tế. Vui lòng đến bệnh viện hoặc liên hệ bác sĩ chuyên khoa ngay"*.
  3. **Không khuyến cáo đổi liều**: AI không được phép hướng dẫn người dùng tự ý tăng hoặc giảm liều thuốc đã được bác sĩ kê trong đơn.

---

## 10. PHÂN HỆ BÁC SĨ & TƯ VẤN CHUYÊN MÔN

### BR-DOC-001: Kênh Bắt đầu Trò chuyện & Chia sẻ Thẻ Đơn thuốc
* **Mục đích**: Bảo vệ bác sĩ khỏi bị quấy rối và bảo vệ bệnh nhân khỏi bị lộ dữ liệu nhạy cảm.
* **Tác nhân áp dụng**: Bệnh nhân, Bác sĩ đã xác thực.
* **Quy tắc**:
  1. **Khởi tạo từ Bệnh nhân**: Bệnh nhân nhấn "Nhắn tin tư vấn" từ câu trả lời của Bác sĩ trên Diễn đàn $\rightarrow$ Cuộc hội thoại được kích hoạt ở trạng thái `active`.
  2. **Khởi tạo từ Bác sĩ**: Bác sĩ tìm kiếm bệnh nhân và gửi tin nhắn $\rightarrow$ Cuộc trò chuyện ở trạng thái `pending` (Yêu cầu tin nhắn). Bác sĩ chỉ được nhắn tiếp khi Bệnh nhân bấm "Chấp nhận".
  3. **Chia sẻ dữ liệu qua Thẻ**: Bác sĩ **KHÔNG THỂ** tự động xem hồ sơ của bệnh nhân. Bệnh nhân chỉ chia sẻ thông tin bằng cách đính kèm **Thẻ Đơn thuốc (Medical Card)** cụ thể vào khung chat. Bác sĩ chỉ có quyền xem nội dung hiển thị trên thẻ đó trong phạm vi phòng chat.

---

### BR-DOC-002: Kiểm soát Huy hiệu Bác sĩ Chuyên khoa
* **Mục đích**: Đảm bảo chỉ những chuyên gia y tế có chứng chỉ hợp lệ mới được cấp quyền phát ngôn chuyên môn.
* **Tác nhân áp dụng**: Quản trị viên hệ thống, Bác sĩ.
* **Quy tắc**:
  1. **Huy hiệu Bác sĩ Chuyên khoa (Tích xanh)** chỉ xuất hiện bên cạnh tên tác giả khi tài khoản Bác sĩ có `Status = 'verified'`.
  2. Nếu tài khoản Bác sĩ bị chuyển sang `suspended` hoặc `rejected`: Hệ thống lập tức gỡ bỏ toàn bộ Huy hiệu trên các bài viết cũ và khóa quyền đăng bài/bình luận mới trên Diễn đàn.
