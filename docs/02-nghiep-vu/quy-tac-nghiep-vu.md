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
  4. **Cơ chế Nhập nhanh Tồn kho qua Bộ đếm Stepper**: Khi người dùng chạm trực tiếp vào phần số lượng trên thẻ thuốc, hệ thống mở hộp thoại cho phép nhập trực tiếp số lượng tồn kho mới bằng bàn phím. Hệ thống tự động tính toán độ chênh lệch tăng hoặc giảm (`delta = new_quantity - old_quantity`), hiển thị xác nhận trực quan (ví dụ: *"Tăng thêm 5 viên"* hoặc *"Giảm 2 viên"*) và ghi nhận bản ghi thay đổi kèm `delta` phục vụ lưu vết truy vết dữ liệu (provenance / audit change log).
* **Ngoại lệ**: Nếu người dùng không cài đặt số lượng tồn kho (chế độ không theo dõi tồn kho) thì bỏ qua bước trừ lùi.

---

### BR-MED-003: Cảnh báo Ngưỡng Tồn kho thấp & Hạn Sử dụng Thuốc
* **Mục đích**: Ngăn ngừa nguy cơ uống phải thuốc quá hạn hoặc gián đoạn điều trị do hết thuốc.
* **Tác nhân áp dụng**: Bộ điều phối Thông báo, Bệnh nhân, Người chăm sóc.
* **Quy tắc**:
  1. **Cảnh báo tồn kho thấp**: Khi số lượng tồn kho còn dưới 2 ngày uống theo lịch hoặc dưới 3 đơn vị liều, hệ thống hiển thị biểu tượng cảnh báo màu vàng cam trên thẻ thuốc và gửi thông báo nhắc mua bổ sung.
  2. **Quy tắc Hạn sử dụng (HSD)**:
     - Hạn sử dụng là trường **không bắt buộc**, được lưu theo từng hộp/lô thuốc trong tủ thuốc (do cùng một loại thuốc có thể có nhiều hạn sử dụng khác nhau).
     - Nếu người dùng nhập HSD:
       * *Sắp hết hạn*: Còn dưới 30 ngày tính đến ngày hết hạn $\rightarrow$ Hiển thị nhãn cảnh báo màu vàng.
       * *Đã quá hạn*: Ngày hiện tại lớn hơn ngày hết hạn $\rightarrow$ Hiển thị nhãn cảnh báo màu đỏ đậm: *"ĐÃ HẾT HẠN - KHÔNG ĐƯỢC UỐNG"*, đồng thời hiển thị hộp thoại cảnh báo nguy hiểm khi mở xem hoặc lên lịch uống thuốc này.
     - Nếu người dùng không nhập HSD: Hệ thống vẫn lưu trữ thông tin thuốc bình thường và không đưa ra cảnh báo hạn sử dụng.
     - Với dạng siro hoặc thuốc đã mở nắp: Cho phép bổ sung thêm thông tin **Ngày mở nắp** và **Hạn dùng sau khi mở nắp** riêng biệt để hệ thống tính toán cảnh báo hạn dùng sau mở nắp.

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

### BR-MED-005: Phân loại Thuốc trong Đơn vs Thuốc Không kê đơn & Ràng buộc Thuộc tính
* **Mục đích**: Chuẩn hóa dữ liệu dược lâm sàng, bảo đảm an toàn khi phân liều và trừ tồn kho.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc, Bác sĩ.
* **Quy tắc phân loại**:
  1. **Thuốc trong đơn (Prescription / Rx)**:
     - Bắt buộc liên kết với `prescription_id`.
     - Chỉ được thêm thông qua quét OCR hoặc tạo đơn thuốc; không thêm trực tiếp từng viên thuốc kê đơn vào tủ để tránh thiếu sót ngữ cảnh điều trị.
  2. **Thuốc không kê đơn (OTC / Thuốc ngoài đơn)**:
     - `prescription_id = NULL`, được thêm trực tiếp vào Tủ thuốc cá nhân (tab Sức khỏe) hoặc Tủ thuốc gia đình (tab Gia đình).
* **Ràng buộc thuộc tính bắt buộc của bản ghi thuốc**:
  - **Liều dùng mỗi cữ (`dosage` / `dose_amount`)**: Bắt buộc phải có giá trị $> 0$ và đi kèm **Đơn vị tính (`unit`)** (Viên, Gói, Chai, ml...). Đây là tham số bắt buộc để hệ thống tự động trừ lùi tồn kho khi người dùng xác nhận đã uống.
  - **Mối liên hệ với bữa ăn (`meal_relation`)**: Bắt buộc phải chọn 1 trong 4 trạng thái: Trước ăn (`before`), Trong ăn (`during`), Sau ăn (`after`), hoặc Không phụ thuộc bữa ăn (`independent`).
  - **Tần suất & Khung giờ nhắc**: Bắt buộc cấu hình ít nhất 1 khung giờ nhắc trong ngày.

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

### BR-RX-004: Giới hạn Phạm vi Quét & Bảo toàn Nguồn gốc Dữ liệu (Data Provenance & OCR Scope)
* **Mục đích**: Đảm bảo an toàn y tế và tính toàn vẹn dữ liệu, truy vết nguồn gốc 100%.
* **Tác nhân áp dụng**: Bệnh nhân, Hệ thống ETL Pipeline, Quản trị viên.
* **Quy tắc**:
  1. **Phạm vi áp dụng OCR**: Tính năng quét OCR chỉ được kích hoạt cho luồng nhập Đơn thuốc và Kết quả xét nghiệm. Không hỗ trợ nhận diện trực tiếp vỏ thuốc ngoài đời thực để tự động thêm vào tủ thuốc tránh nhận diện nhầm loại dược phẩm nguy hiểm.
  2. **Bảo toàn tính toàn vẹn**: Toàn bộ tệp ảnh đơn thuốc/xét nghiệm sau khi tải lên máy chủ đều được tính mã băm SHA-256 để bảo vệ tính toàn vẹn, chống giả mạo.
  3. **Lưu vết nguồn gốc (Data Provenance)**: Mọi dữ liệu trích xuất từ đơn thuốc đều bắt buộc lưu vết metadata nguồn gốc (mã tệp ảnh, ngày giờ quét, tài khoản người duyệt) phục vụ kiểm toán và đối soát.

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
  2. Tại đúng thời điểm hẹn cữ thuốc, ứng dụng phát thông báo toàn màn hình kèm chuông báo và nút thao tác nhanh: **[ĐÃ UỐNG]** (nếu người dùng chưa bấm xác nhận, hệ thống tự động kích hoạt chu kỳ gửi lại lịch nhắc sau mỗi 20 phút theo [BR-REM-002](#br-rem-002-co-che-nhac-lai--chu-ky-bao-cu-thuoc)).

---

### BR-REM-002: Cơ chế Nhắc lại & Chu kỳ Báo cữ thuốc
* **Mục đích**: Hạn chế tối đa việc người dùng bỏ quên thuốc khi đang bận công việc hoặc chưa kịp uống đúng giờ hẹn.
* **Tác nhân áp dụng**: Bộ điều phối Thông báo, Báo thức cục bộ.
* **Quy tắc**:
  1. Đến giờ hẹn, hệ thống kích hoạt thông báo hoặc phát chuông báo thức cữ thuốc.
  2. Nếu trong vòng **20 phút** kể từ giờ hẹn mà người dùng chưa bấm "Đã uống", hệ thống sẽ tự động gửi lại thông báo nhắc nhở.
  3. Cơ chế gửi lại thông báo thực hiện tối đa **không quá 3 lần** (mỗi lần cách nhau 20 phút).

---

## 5. PHÂN HỆ NHẬT KÝ XÁC NHẬN UỐNG THUỐC

### BR-INT-001: Định nghĩa Trạng thái Cữ thuốc trong Nhật ký
* **Mục đích**: Tinh gọn và minh bạch hóa vòng đời cữ thuốc, phản ánh chính xác hành vi uống thuốc thực tế của người dùng.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc, Hệ thống tự động.
* **Quy tắc phân loại trạng thái**:
  1. **Trạng thái `Scheduled` (Lên lịch)**: Cữ thuốc được khởi tạo tự động theo phác đồ điều trị đã cài đặt.
  2. **Trạng thái `Taken` (Đã uống)**: Người dùng bấm xác nhận "Đã uống" trên ứng dụng bất kỳ lúc nào trong ngày diễn ra cữ thuốc. Hệ thống tự động chuyển trạng thái sang `Taken` và thực hiện trừ tồn kho tủ thuốc tương ứng (`BR-MED-002`).
  3. **Trạng thái `Missed` (Bỏ lỡ / Uống thiếu)**: Sau ngày hôm đó (sau 23:59), nếu cữ thuốc vẫn chưa được bấm "Đã uống", hệ thống tự động chốt và chuyển trạng thái cữ thuốc sang `Missed`.
  4. **Quy tắc loại trừ**: Hệ thống **không** sử dụng trạng thái Uống trễ (`Taken Late`), **không** hỗ trợ chức năng Bỏ qua cữ thuốc (`Skipped`), và **không** có cơ chế Uống bù (`Late Compensation`).

---

### BR-INT-002: Xử lý Khi Quên Bấm Xác nhận Uống thuốc
* **Mục đích**: Định rõ quy tắc xử lý khi người dùng đã uống thuốc thực tế nhưng quên bấm xác nhận trên ứng dụng, đồng thời giữ vững tính toàn vẹn của lịch sử điều trị.
* **Tác nhân áp dụng**: Bệnh nhân, Người chăm sóc, Tủ thuốc cục bộ.
* **Quy tắc**:
  1. **Trong ngày diễn ra cữ thuốc**: Người dùng có thể mở ứng dụng và bấm "Đã uống" bất kỳ lúc nào trước 23:59; hệ thống ghi nhận cữ thành công và tự động trừ tồn kho.
  2. **Sau ngày hôm đó (sau 23:59)**: Cữ thuốc chưa uống đã chuyển sang trạng thái Bỏ lỡ (`Missed`) và được cố định, không thể chỉnh sửa hay uống bù nhằm bảo đảm tính trung thực của dữ liệu phác đồ điều trị.
  3. **Đồng bộ tồn kho thực tế qua Bộ đếm Stepper**: Trường hợp người dùng thực tế đã uống thuốc nhưng quên bấm app trong suốt cả ngày khiến cữ thuốc bị chuyển sang `Missed`, người dùng chủ động truy cập danh mục Tủ thuốc và bấm nút giảm `[-]` trên Bộ đếm tồn kho nhanh (`Stock Stepper`) trên thẻ thuốc để trừ bớt số lượng tương ứng với liều đã uống, đảm bảo tồn kho thực tế khớp với số liệu trên ứng dụng.

---

## 6. PHÂN HỆ ĐO LƯỜNG TUÂN THỦ ĐIỀU TRỊ

### BR-ADH-001: Công thức Tính Tỷ lệ Tuân thủ
* **Mục đích**: Định lượng mức độ tuân thủ phác đồ điều trị theo tuần, tháng để người dùng và bác sĩ đánh giá hiệu quả.
* **Tác nhân áp dụng**: Bộ phân tích Dữ liệu, Bảng điều khiển.
* **Công thức chuẩn**:
  $$\text{Tỷ lệ Tuân thủ (\%)} = \frac{\text{Số cữ Đã uống (Taken)}}{\text{Tổng số cữ lên lịch (Scheduled)}} \times 100\%$$
* **Phân loại mức độ tuân thủ**:
  - $\ge 90\%$: **Rất tốt** (Màu xanh lục - Đạt mục tiêu kiểm soát bệnh).
  - $75\% - 89\%$: **Trung bình** (Màu vàng - Cần cải thiện).
  - $< 75\%$: **Kém / Nguy cơ cao** (Màu đỏ - Cần sự can thiệp và nhắc nhở từ người thân/bác sĩ).

---

### BR-ADH-002: Thuật toán Chuỗi ngày Tuân thủ
* **Mục đích**: Tạo động lực tâm lý khuyến khích người bệnh duy trì thói quen uống thuốc đều đặn.
* **Tác nhân áp dụng**: Bộ phân tích Dữ liệu.
* **Quy tắc tính toán**:
  1. Một ngày được tính là **Hoàn thành đạt chuẩn** khi và chỉ khi: 100% các cữ thuốc được lên lịch trong ngày đó ở trạng thái `Taken`.
  2. **Tăng chuỗi**: Nếu ngày hôm nay hoàn thành đạt chuẩn $\rightarrow \text{Streak} = \text{Streak} + 1\text{ ngày}$.
  3. **Quy tắc Reset**: Nếu sau 23:59 cùng ngày có **bất kỳ 1 cữ thuốc nào chưa được uống (rơi vào trạng thái `Missed`)** $\rightarrow$ Chuỗi `Streak` bị reset về `0`.
  4. Hệ thống ghi nhận kỷ lục `Longest Streak` (Chuỗi ngày dài nhất) để người dùng theo dõi tiến bộ.

**Làm rõ triển khai 03/11/2026 (BR-ADH-001/002):** báo cáo thời gian thực chỉ lấy
các cữ đã đến giờ và các cữ được xác nhận sớm hợp lệ vào mẫu số; cữ hủy/xóa được
loại. Không có cữ thì tỷ lệ là chưa có dữ liệu, không mặc định 100%. Một ngày
không có lịch không cộng và không ngắt chuỗi. Ngày hiện tại đang chờ hoàn tất giữ
chuỗi trước đó; sự kiện intake cuối cùng (`taken`/`taken_late`, hoặc `void`/`skipped`
ghi đè) là bằng chứng xác nhận. Lịch sử còn thiếu occurrence không được tự xem là
đã uống. [Chi tiết quy tắc và giới hạn nghiệm thu](../../reports/completion-audit-2026-11-03.md).

---

## 7. PHÂN HỆ QUẢN LÝ GIA ĐÌNH & TỦ THUỐC CHUNG

### BR-FAM-001: Quyền Bình đẳng trong Tủ thuốc Gia đình
* **Mục đích**: Đảm bảo các thành viên trong gia đình đều có thể theo dõi và cập nhật số lượng thuốc dùng chung.
* **Tác nhân áp dụng**: Quản lý gia đình, Thành viên gia đình.
* **Quy tắc**:
  1. Mọi thành viên trong nhóm gia đình đều có quyền ngang nhau: Xem, Thêm thuốc mới, Sửa thông tin, Cập nhật tồn kho và Xóa thuốc trong **Tủ thuốc chung của gia đình**.
  2. Mọi thao tác thêm/sửa/xóa thuốc chung đều được ghi vết lịch sử rõ ràng (Ai đã sửa, vào thời gian nào, số lượng thay đổi +/- delta ra sao) và **hiển thị trực quan trên giao diện Tủ thuốc chung Gia đình** cho cả thuốc kê đơn và không kê đơn.
  3. Đối với **Tủ thuốc cá nhân**, giao diện không hiển thị lịch sử thao tác để bảo đảm tính tối giản, nhưng hệ thống vẫn lưu trữ toàn bộ bản ghi biến động tồn kho và tính toán báo cáo Tuân thủ điều trị / Chuỗi ngày Streak cho cả cá nhân và gia đình.

---

### BR-FAM-002: Vòng đời Lời mời Gia đình
* **Mục đích**: Đảm bảo an toàn và bảo mật khi mời thành viên vào nhóm gia đình.
* **Tác nhân áp dụng**: Quản lý gia đình, Người được mời.
* **Quy tắc**:
  1. Lời mời tham gia gia đình được gửi qua Email hoặc Mã mời 6 ký tự.
  2. **Thời hạn hiệu lực**: Lời mời có giá trị trong vòng **7 ngày**. Sau 7 ngày, trạng thái tự động chuyển sang hết hạn (`expired`).
  3. Khi người được mời bấm "Chấp nhận", tài khoản được thêm vào danh sách thành viên và mở quyền truy cập tủ thuốc chung.

---

### BR-FAM-003: Cơ chế Kết nối Người chăm sóc & Người phụ thuộc
* **Mục đích**: Bảo đảm tính bảo mật y tế và quyền tự quyết của người dùng; liên kết chăm sóc được thiết lập dựa trên sự đồng thuận trực tiếp.
* **Tác nhân áp dụng**: Bệnh nhân/Người dùng (`ACT-USER`), Người phụ thuộc (`ROL-DEP`), Người chăm sóc (`ROL-CG`).
* **Quy tắc**:
  1. **Không phân công từ Quản lý gia đình**: Vai trò Quản lý gia đình (`Family Manager`) **KHÔNG** có quyền tự ý khởi tạo hồ sơ Người phụ thuộc và **KHÔNG** có quyền phân công Người chăm sóc (`can_manage`).
  2. **Cơ chế Yêu cầu & Chấp thuận (Request & Consent Gate)**:
     - Khi một người dùng muốn đóng vai trò Người chăm sóc (`Caregiver`), người đó gửi **Yêu cầu kết nối chăm sóc** đến tài khoản của người cần chăm sóc (User hoặc người phụ thuộc).
     - Trạng thái liên kết ban đầu là `pending` (Chờ chấp thuận).
     - Chỉ khi Người dùng (hoặc người đại diện hợp pháp) bấm **Chấp nhận (Accept)**, liên kết chăm sóc mới chính thức kích hoạt.
  3. **Quyền hạn của Người chăm sóc khi được chấp thuận**:
     - Người chăm sóc có đầy đủ quyền hạn đồng hành: theo dõi lịch uống thuốc, nhận thông báo Cảnh báo khẩn cấp (**Caregiver Alert**) khi người thân bỏ lỡ 2 cữ liên tiếp, hỗ trợ quét đơn thuốc, tạo lịch uống và xác nhận uống thuốc thay (`can_manage = true`).
  4. **Quyền Thu hồi**: Người dùng có thể hủy liên kết chăm sóc bất kỳ lúc nào để bảo vệ quyền riêng tư cá nhân.

---

### BR-FAM-004: Kiểm soát Chia sẻ Hồ sơ Riêng tư
* **Mục đích**: Tôn trọng quyền riêng tư cá nhân của các thành viên độc lập trong gia đình.
* **Tác nhân áp dụng**: Thành viên gia đình, Quản lý gia đình.
* **Quy tắc**:
  1. Mặc định khi tham gia gia đình, hồ sơ đơn thuốc và lịch uống thuốc cá nhân của thành viên là **HOÀN TOÀN RIÊNG TƯ**.
  2. Thành viên có thể chủ động chọn chia sẻ: Bật tùy chọn *"Chia sẻ lịch uống thuốc cho gia đình theo dõi"*.
  3. Thành viên có quyền thu hồi quyền chia sẻ bất kỳ lúc nào, khi đó các thành viên khác lập tức không còn thấy dữ liệu cá nhân của người này.

---

### BR-FAM-005: Tham gia Nhiều Nhóm Gia đình (Multi-Family Membership) & Tách biệt Tủ thuốc
* **Mục đích**: Hỗ trợ mô hình cấu trúc gia đình thực tế trong xã hội (người dùng vừa thuộc gia đình nhỏ, vừa thuộc gia đình bố mẹ nội, gia đình ngoại).
* **Tác nhân áp dụng**: Toàn bộ người dùng.
* **Quy tắc**:
  1. **Quan hệ Nhiều - Nhiều (Multi-Family Membership)**: Một tài khoản người dùng có quyền tạo hoặc tham gia đồng thời vào **nhiều nhóm gia đình khác nhau**.
  2. **Độc lập vai trò**: Người dùng có thể giữ vai trò Quản lý (`Family Manager`) ở gia đình này, nhưng đồng thời là Thành viên (`Member`) hoặc Người chăm sóc (`Caregiver`) ở gia đình khác.
  3. **Tách biệt Không gian Tủ thuốc**:
     - **Tủ thuốc cá nhân** (`cabinet_type = 'personal'`, `family_id = NULL`): Được quản lý độc lập tại **tab Sức khỏe (`Health Profile`)**. Thành viên gia đình khác không thể can thiệp trừ khi được cấp quyền chia sẻ hồ sơ (`PROFILE_SHARE`).
     - **Tủ thuốc gia đình** (`cabinet_type = 'family'`, `family_id = ID_Gia_Dinh`): Được quản lý tại **tab Gia đình (`Family`)**. Mỗi nhóm gia đình sở hữu một tủ thuốc dùng chung riêng biệt. Khi chuyển đổi xem giữa các nhóm gia đình, tủ thuốc dùng chung tương ứng sẽ được nạp theo `family_id` của nhóm đó.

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

### BR-ALT-003: Nhắc nhở Lịch uống của Người phụ thuộc cho Người chăm sóc
* **Mục đích**: Hỗ trợ Người chăm sóc theo dõi sát sao và chủ động nhắc nhở hoặc cho Người phụ thuộc uống thuốc đúng giờ.
* **Tác nhân áp dụng**: Người chăm sóc (`ROL-CG`), Dịch vụ Thông báo thiết bị.
* **Quy tắc quản lý riêng biệt theo từng Người phụ thuộc**:
  1. Tính năng nhận thông báo lịch uống định kỳ của Người phụ thuộc **mặc định ở trạng thái TẮT** và **được cấu hình/quản lý hoàn toàn riêng biệt cho từng hồ sơ Người phụ thuộc**.
  2. Người chăm sóc có thể truy cập hồ sơ chi tiết của từng Người phụ thuộc để BẬT hoặc TẮT tùy chọn *"Nhận thông báo lịch nhắc uống thuốc của người này"*.
  3. **Khi BẬT**: Tại đúng thời điểm đến giờ hẹn cữ thuốc của Người phụ thuộc đó, hệ thống sẽ tự động gửi thông báo đẩy/nhắc nhở đến thiết bị của Người chăm sóc kèm thông tin: Tên người phụ thuộc, tên thuốc, liều lượng và thời điểm uống (trước/sau ăn).
  4. **Khi TẮT**: Hệ thống không gửi thông báo nhắc cữ định kỳ của Người phụ thuộc đó đến máy Người chăm sóc để tránh gây phiền hà nếu người bệnh có thể tự giác uống. Tuy nhiên, cơ chế **Cảnh báo khẩn cấp khi bỏ lỡ 2 cữ liên tiếp** ([BR-ALT-001](#br-alt-001-dieu-kien-kich-hoat-canh-bao-2-lieu-lien-tiep)) vẫn luôn hoạt động độc lập bất kể tùy chọn này bật hay tắt.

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
  4. **Quản lý Danh sách Bệnh nhân Kết nối (`DoctorPatients`)**: Bác sĩ có thể xem danh sách các bệnh nhân đã từng kết nối tư vấn hoặc đang trong phác đồ theo dõi sức khỏe (`DoctorPatientsListScreen`, `DoctorPatientsDetailScreen`) kèm thông tin cơ bản (tuổi, giới tính, thời điểm tương tác) để phục vụ việc thăm hỏi, tái khám hoặc tiếp tục phiên tư vấn.

---

### BR-DOC-002: Kiểm soát Huy hiệu Bác sĩ Chuyên khoa
* **Mục đích**: Đảm bảo chỉ những chuyên gia y tế có chứng chỉ hợp lệ mới được cấp quyền phát ngôn chuyên môn.
* **Tác nhân áp dụng**: Quản trị viên hệ thống, Bác sĩ.
* **Quy tắc**:
  1. **Huy hiệu Bác sĩ Chuyên khoa (Tích xanh)** chỉ xuất hiện bên cạnh tên tác giả khi tài khoản Bác sĩ có `Status = 'verified'`.
  2. Nếu tài khoản Bác sĩ bị chuyển sang `suspended` hoặc `rejected`: Hệ thống lập tức gỡ bỏ toàn bộ Huy hiệu trên các bài viết cũ và khóa quyền đăng bài/bình luận mới trên Diễn đàn.

---

## 11. PHÂN HỆ QUẢN TRỊ HỆ THỐNG (ADMIN WEB)

### BR-ADM-001: Bắt buộc Nhập Lý do khi Từ chối Duyệt Bác sĩ (Doctor Rejection Reason Constraint)
* **Mục đích**: Đảm bảo tính minh bạch, hỗ trợ bác sĩ biết rõ lý do hồ sơ chưa đạt (ví dụ: ảnh mờ, số CCHN sai) để cập nhật lại.
* **Tác nhân áp dụng**: Quản trị viên hệ thống (System Admin).
* **Quy tắc**:
  1. Khi Quản trị viên bấm nút "Từ chối" hồ sơ xác thực của Bác sĩ: Hệ thống bắt buộc mở hộp thoại yêu cầu nhập **Lý do từ chối (Rejection Reason)**.
  2. Trường lý do không được để trống hoặc chứa toàn khoảng trắng (độ dài tối thiểu 10 ký tự).
  3. Khi gửi từ chối, bản ghi `DOCTOR_VERIFICATION` chuyển sang trạng thái `rejected` và lưu trường `reject_reason`. Bác sĩ sẽ nhìn thấy chính xác lý do này khi mở ứng dụng để bổ sung hồ sơ.

---

### BR-ADM-002: Khóa Tài khoản & Thu hồi Phiên Tức thì (User Account Lock & Instant Session Revocation)
* **Mục đích**: Ngăn chặn kịp thời các hành vi phát tán thông tin sai lệch hoặc vi phạm quy chuẩn cộng đồng.
* **Tác nhân áp dụng**: Quản trị viên hệ thống, Dịch vụ Xác thực Backend.
* **Quy tắc**:
  1. Khi Quản trị viên thực hiện khóa tài khoản người dùng (`Status` chuyển từ `active` sang `disabled`):
  2. Hệ thống lập tức đưa toàn bộ JWT Access Token và Refresh Token của tài khoản đó vào danh sách đen thu hồi (Token Blacklist).
  3. Mọi kết nối WebSocket và phiên làm việc đang chạy trên ứng dụng của người dùng bị đóng lập tức; ứng dụng tự động đăng xuất và điều hướng về màn hình đăng nhập kèm thông báo tài khoản đã bị khóa.

---

## 12. PHÂN HỆ ĐỒNG BỘ NGOẠI TUYẾN & PHÂN GIẢI XUNG ĐỘT

### BR-SYNC-001: Nguyên tắc Phân giải Xung đột Dữ liệu Ngoại tuyến
* **Mục đích**: Đảm bảo tính nhất quán dữ liệu điều trị y tế giữa cơ sở dữ liệu cục bộ trên thiết bị và máy chủ trung tâm mà không tự ý làm mất mát thông tin quan trọng.
* **Tác nhân áp dụng**: Bộ điều phối Đồng bộ ngoại tuyến (`SyncEngine`), Bệnh nhân / Người dùng (`ACT-USER`).
* **Quy tắc phân giải xung đột**:
  1. **Ưu tiên mốc thời gian cập nhật mới hơn (Timestamp Priority)**: Khi phát sinh xung đột giữa bản ghi cục bộ trên máy và bản ghi trên máy chủ (cùng một thực thể nhưng dữ liệu khác nhau), hệ thống mặc định ưu tiên bản ghi có mốc thời gian `updated_at` mới hơn.
  2. **Cơ chế Hộp thoại Xác nhận với Người dùng (User Confirmation Dialog)**: Đồng thời với việc phân giải tự động theo thời gian, hệ thống cung cấp giao diện/hộp thoại xác nhận xung đột để người dùng có thể trực tiếp so sánh phiên bản dữ liệu trên máy và phiên bản trên máy chủ, cho phép người dùng chủ động lựa chọn:
     - Giữ nguyên bản ghi trên thiết bị và ghi đè lên máy chủ.
     - Đồng ý lấy bản ghi mới hơn từ máy chủ về thiết bị.
  3. **Lưu vết Lịch sử Đồng bộ**: Mọi quyết định phân giải xung đột đều được lưu nhật ký vết trong bảng `sync_change_log` để phục vụ đối soát và kiểm toán dữ liệu.

---

## 13. CÁC QUY TRÌNH NGHIỆP VỤ CỐT LÕI (CORE BUSINESS FLOWS)

### BF-001: Quy trình Quét và Kiểm duyệt Đơn thuốc (OCR Verification Flow)
* **Kích hoạt (Trigger)**: Người dùng nhấn chọn "Quét đơn thuốc bằng camera" trong luồng thêm đơn thuốc.
* **Tiền điều kiện (Preconditions)**: Thiết bị di động có camera hoạt động và có mạng internet để kết nối OCR Engine.
* **Luồng chính (Main Flow)**:
  1. Ứng dụng mở Camera; người dùng chụp ảnh đơn thuốc rõ nét.
  2. Ứng dụng tải ảnh lên `/api/ocr/upload` để tạo một `OCR_JOB` với trạng thái `pending`.
  3. Backend FastAPI tiến hành tiền xử lý ảnh (OpenCV) và trích xuất text (Tesseract OCR).
  4. Backend thực hiện Fuzzy Match (pg_trgm) đối chiếu các tên thuốc trích xuất được với `DRUG` Database quốc gia để sửa lỗi sai chính tả cơ bản.
  5. Backend trả về dữ liệu cấu trúc (Tên bác sĩ, Chẩn đoán, Danh sách thuốc: tên, hàm lượng, số lượng, hướng dẫn).
  6. Ứng dụng chuyển sang màn hình **Verification Screen**, điền toàn bộ dữ liệu trả về vào các trường có thể sửa đổi và hiển thị cảnh báo kiểm duyệt (tuân thủ `BR-RX-001`).
  7. Người dùng rà soát thực tế, sửa lại các trường bị nhận diện sai (nếu có).
  8. Người dùng nhấn "Lưu đơn thuốc".
* **Luồng thay thế (Alternative Flow)**: Người dùng quét ảnh cũ có sẵn trong thư viện điện thoại (thay vì chụp camera trực tiếp) -> Luồng tiếp tục ở bước 2.
* **Luồng ngoại lệ (Exception Flow)**:
  - *Ảnh quá mờ*: OCR Engine không nhận diện được chữ -> Trả về thông báo *"Không thể nhận diện tài liệu. Vui lòng chụp lại ảnh rõ nét hơn hoặc nhập thủ công."* -> Cho phép chụp lại hoặc chuyển sang nhập tay.
* **Hậu điều kiện (Postconditions)**: Đơn thuốc mới được lưu thành công vào SQLite cục bộ và một bản ghi đồng bộ được đẩy vào SyncQueue.

---

### BF-002: Quy trình Bác sĩ gửi Lời mời tư vấn (Doctor Direct Request Flow)
* **Kích hoạt (Trigger)**: Bác sĩ muốn chủ động liên hệ bệnh nhân để tư vấn từ danh bạ/tìm kiếm.
* **Tiền điều kiện (Preconditions)**: Bác sĩ đã được xác thực (`DOCTOR_VERIFICATION.Status = 'verified'`).
* **Luồng chính (Main Flow)**:
  1. Bác sĩ truy cập tab Chat, chọn "Tạo hội thoại mới".
  2. Bác sĩ nhập số điện thoại hoặc tên bệnh nhân vào ô tìm kiếm.
  3. Ứng dụng gọi `/api/chat/patients/search` và hiển thị kết quả (chỉ hiển thị Tên và Avatar theo nguyên tắc bảo mật thông tin y tế).
  4. Bác sĩ chọn bệnh nhân, viết tin nhắn đầu tiên (tin nhắn chào) và nhấn gửi.
  5. Hệ thống tạo bản ghi `CONSULTATION_CONVERSATION` với trạng thái `Status = 'pending'` và `SourceType = 'direct_request'`.
  6. Bệnh nhân nhận được tin nhắn dưới dạng "Yêu cầu tin nhắn" (Message Request) trong tab Chat.
  7. Bệnh nhân bấm chọn cuộc trò chuyện, nhấn "Chấp nhận" (Accept).
  8. Trạng thái cuộc trò chuyện chuyển sang `active`. Hai bên có thể chat duplex thời gian thực.
* **Luồng thay thế (Bệnh nhân từ chối)**: Bệnh nhân nhấn "Từ chối" (Reject) ở bước 7 -> Trạng thái chuyển sang `rejected`. Cuộc trò chuyện bị ẩn khỏi hộp thư bệnh nhân, bác sĩ bị chặn gửi thêm tin.
* **Luồng ngoại lệ (Exception Flow)**: Bác sĩ chưa được duyệt chuyên môn cố tình gọi API tìm kiếm bệnh nhân -> Hệ thống chặn ngay tại API Gateway và báo lỗi HTTP 403.
* **Hậu điều kiện (Postconditions)**: Cuộc trò chuyện được kích hoạt hoạt động hoặc bị chặn vĩnh viễn.

