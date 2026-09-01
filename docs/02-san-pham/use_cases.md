# Đặc Tả Use Case Hệ Thống (Use Case Specifications - MediTwin)

> [!NOTE]
> Tài liệu này đặc tả chi tiết toàn bộ các trường hợp sử dụng (Use Cases) của nền tảng **MediTwin - Nền tảng Quản lý Thuốc Thông minh cho Cá nhân và Gia đình**, tuân thủ cấu trúc phân tích hệ thống chuẩn và định hướng dữ liệu (*Data-Driven Health*).

---

# MỤC LỤC DANH MỤC USE CASE (UC01 - UC23)

* **Phân hệ 1: Quản lý Thuốc và Tủ thuốc**
  - `UC01`: Quản lý Tủ thuốc cá nhân và gia đình
  - `UC02`: Thêm thuốc mới vào tủ thuốc (Từ Danh mục Dược hoặc Tự nhập)
  - `UC03`: Cập nhật thông tin & Số lượng tồn kho thuốc (Nút bấm nhanh)
  - `UC04`: Xóa thuốc khỏi tủ thuốc
* **Phân hệ 2: Quản lý Đơn thuốc & Số hóa OCR**
  - `UC05`: Quản lý danh sách Đơn thuốc
  - `UC06`: Số hóa Đơn thuốc bằng Quét ảnh OCR (Human-in-the-loop)
  - `UC07`: Tạo Đơn thuốc thủ công
  - `UC08`: Chỉnh sửa và Lưu trữ Đơn thuốc
* **Phân hệ 3: Lịch trình & Thông báo Nhắc nhở Uống thuốc**
  - `UC09`: Quản lý danh sách Lịch trình dùng thuốc
  - `UC10`: Thiết lập Lịch trình uống thuốc mới
  - `UC11`: Điều chỉnh / Tạm ngưng Lịch trình uống thuốc
  - `UC12`: Tiếp nhận Thông báo Nhắc nhở uống thuốc (Offline Alarm & Snooze)
* **Phân hệ 4: Nhật ký Xác nhận Uống thuốc & Tuân thủ Điều trị**
  - `UC13`: Xác nhận Uống thuốc (Đã uống / Uống trễ / Bỏ qua)
  - `UC14`: Xác nhận Uống bù cữ thuốc bị bỏ lỡ
  - `UC15`: Xem Thống kê Tuân thủ điều trị & Chuỗi ngày Adherence Streak
* **Phân hệ 5: Quản lý Gia đình & Chăm sóc Người phụ thuộc**
  - `UC16`: Khởi tạo Nhóm Gia đình và Mời thành viên
  - `UC17`: Quản lý Hồ sơ & Lịch uống thuốc Người phụ thuộc (Dependent)
  - `UC18`: Tiếp nhận Cảnh báo Khẩn cấp Caregiver Alert (Bỏ lỡ 2 liều)
* **Phân hệ 6: Trợ lý AI & Tư vấn Chuyên môn**
  - `UC19`: Tra cứu Hướng dẫn Thuốc với Trợ lý AI (Cấp quyền phiên 24h)
  - `UC20`: Tư vấn 1-1 với Bác sĩ & Chia sẻ Thẻ Đơn thuốc
  - `UC21`: Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ Xác thực
* **Phân hệ 7: Quản trị Hệ thống (Admin Web)**
  - `UC22`: Xét duyệt Chứng chỉ Bác sĩ
  - `UC23`: Khóa / Mở khóa Tài khoản Người dùng

---

## PHÂN HỆ 1: QUẢN LÝ THUỐC VÀ TỦ THUỐC

### 3.1.1. Quản lý Tủ thuốc (UC01)
* **Tác nhân**: User (Patient), Family Member, Family Manager, Caregiver.
* **Mô tả**: Xem danh mục thuốc, số lượng tồn kho, lọc theo hạn sử dụng và điều hướng các thao tác tủ thuốc cá nhân hoặc gia đình.
* **Tiền điều kiện**: Đã đăng nhập vào ứng dụng `MediTwinUI`.
* **Luồng sự kiện chính**:
  1. Người dùng chọn tab "Tủ thuốc" trên màn hình chính.
  2. Chọn phạm vi: "Tủ thuốc cá nhân" hoặc "Tủ thuốc gia đình".
  3. Hệ thống hiển thị danh sách thẻ thuốc kèm: Tên thuốc, Hàm lượng, Tồn kho, Hạn dùng, Nhãn cảnh báo.
  4. Người dùng có thể chọn Thêm mới (`UC02`), Sửa tồn kho (`UC03`), Xóa thuốc (`UC04`) hoặc lọc danh sách.
* **Quy tắc liên quan**: `BR-MED-003`, `BR-FAM-001`.

---

### 3.1.2. Thêm thuốc mới vào tủ thuốc (UC02)
* **Tác nhân**: User, Family Member, Family Manager, Caregiver.
* **Mô tả**: Thêm thuốc vào tủ thông qua tìm kiếm mờ Trigram trên Drug Database hoặc tự nhập ngoài danh mục.
* **Luồng sự kiện chính**:
  1. Người dùng nhấn nút "+ Thêm thuốc" tại màn hình Tủ thuốc.
  2. Gõ tên thuốc tìm kiếm $\rightarrow$ Hệ thống gợi ý danh sách từ Drug DB.
  3. Chọn thuốc $\rightarrow$ Điền sẵn Tên chuẩn, Hoạt chất, Hàm lượng, Đơn vị tính, `DrugID`.
  4. Nhập Tồn kho ban đầu (`Quantity`), Hạn dùng (`ExpiryDate`) và bấm "Lưu".
  5. Hệ thống kiểm tra trùng lặp (`BR-MED-004`), lưu bản ghi vào SQLite và đẩy vào `CHANGE_LOG`.
* **Luồng phụ (Thuốc tự nhập)**: Không tìm thấy thuốc $\rightarrow$ Bấm "Thêm thuốc ngoài danh mục" $\rightarrow$ Gán `IsCustomDrug = TRUE`.
* **Quy tắc liên quan**: `BR-MED-001`, `BR-MED-004`.

---

### 3.1.3. Cập nhật thông tin & Số lượng tồn kho thuốc (UC03)
* **Tác nhân**: User, Family Member, Caregiver.
* **Mô tả**: Điều chỉnh nhanh số lượng tồn kho bằng nút stepper `[-] / [+]` hoặc sửa chi tiết vị trí để, hạn dùng.
* **Luồng sự kiện chính**:
  1. Người dùng bấm trực tiếp nút `[-]` hoặc `[+]` trên thẻ thuốc hoặc mở màn hình Chi tiết thuốc.
  2. Số lượng tồn kho cập nhật tức thì trong CSDL cục bộ dưới 100ms.
  3. Khi về 0 hiển thị cảnh báo hết thuốc theo `BR-MED-002`.
* **Quy tắc liên quan**: `BR-MED-002`, `BR-MED-003`.

---

### 3.1.4. Xóa thuốc khỏi tủ thuốc (UC04)
* **Tác nhân**: User, Family Member, Family Manager.
* **Mô tả**: Loại bỏ thuốc không còn sử dụng và cảnh báo nếu có lịch uống đang chạy.
* **Luồng sự kiện chính**:
  1. Người dùng nhấn nút "Xóa thuốc".
  2. Hệ thống kiểm tra lịch trình: Nếu đang có lịch uống liên kết $\rightarrow$ Hiển thị hộp thoại cảnh báo hủy lịch.
  3. Người dùng xác nhận $\rightarrow$ Xóa bản ghi thuốc và cập nhật lịch trình sang `cancelled`.
* **Quy tắc liên quan**: `BR-FAM-001`, `BR-SCH-001`.

---

## PHÂN HỆ 2: QUẢN LÝ ĐƠN THUỐC & SỐ HÓA OCR

### 3.2.1. Quản lý danh sách Đơn thuốc (UC05)
* **Tác nhân**: User (Patient), Caregiver.
* **Mô tả**: Xem danh sách các đợt khám bệnh và đơn thuốc đã lưu (phân loại: đang điều trị `active`, đã hoàn thành `completed`, lưu trữ `archived`).
* **Luồng sự kiện chính**:
  1. Người dùng mở tab "Sức khỏe" $\rightarrow$ "Đơn thuốc".
  2. Hệ thống hiển thị danh sách đơn thuốc theo ngày khám, cơ sở y tế và bác sĩ kê đơn.
  3. Người dùng bấm vào một đơn thuốc để xem chi tiết danh sách thuốc và liều dùng.
* **Quy tắc liên quan**: `BR-RX-003`.

---

### 3.2.2. Số hóa Đơn thuốc bằng Quét ảnh OCR (UC06)
* **Tác nhân**: User (Patient), Caregiver.
* **Mô tả**: Chụp ảnh đơn thuốc giấy, bóc tách cấu trúc và bắt buộc người dùng rà soát thực tế trên màn hình Verification Screen trước khi lưu.
* **Luồng sự kiện chính**:
  1. Người dùng chọn "+ Quét đơn thuốc bằng Camera".
  2. Chụp ảnh rõ nét $\rightarrow$ Tải lên `/api/ocr/upload`.
  3. Backend OCR bóc tách: Bác sĩ, Cơ sở khám, Chẩn đoán, Danh sách thuốc.
  4. Hệ thống chuyển sang màn hình **"Xác minh Kết quả OCR" (Verification Screen)** ở dạng biểu mẫu chỉnh sửa được.
  5. Người dùng đối chiếu, chỉnh sửa và nhấn "Xác nhận & Lưu đơn thuốc".
  6. Hệ thống lưu đơn thuốc và hỏi: *"Bạn có muốn tạo lịch nhắc uống thuốc ngay không?"*.
* **Quy tắc liên quan**: `BR-RX-001`, `BR-RX-002`.

---

### 3.2.3. Tạo Đơn thuốc thủ công (UC07)
* **Tác nhân**: User, Caregiver.
* **Mô tả**: Tự gõ thông tin đơn thuốc khám bệnh khi không có ảnh chụp hoặc chữ viết tay quá mờ.
* **Luồng sự kiện chính**:
  1. Người dùng bấm "+ Nhập đơn thuốc thủ công".
  2. Nhập thông tin chung (Cơ sở khám, Bác sĩ, Ngày khám).
  3. Bấm "+ Thêm thuốc vào đơn", chọn thuốc từ Drug DB hoặc tự gõ tên thuốc và liều dùng.
  4. Bấm "Lưu đơn thuốc" $\rightarrow$ Ghi nhận vào CSDL.
* **Quy tắc liên quan**: `BR-RX-003`.

---

### 3.2.4. Chỉnh sửa và Lưu trữ Đơn thuốc (UC08)
* **Tác nhân**: User, Caregiver.
* **Mô tả**: Cập nhật lại thông tin đơn thuốc cũ hoặc chuyển trạng thái sang `archived` khi kết thúc đợt điều trị.
* **Luồng sự kiện chính**:
  1. Người dùng mở chi tiết đơn thuốc và chọn "Chỉnh sửa" hoặc "Lưu trữ".
  2. Nếu chỉnh sửa danh sách thuốc: Hệ thống nhắc người dùng cập nhật lại Lịch trình liên kết.
  3. Bấm "Lưu thay đổi" $\rightarrow$ Cập nhật CSDL.
* **Quy tắc liên quan**: `BR-RX-003`.

---

## PHÂN HỆ 3: LỊCH TRÌNH & THÔNG BÁO NHẮC NHỞ UỐNG THUỐC

### 3.3.1. Quản lý Lịch trình dùng thuốc (UC09)
* **Tác nhân**: User (Patient), Caregiver.
* **Mô tả**: Xem danh sách toàn bộ các phác đồ uống thuốc đang kích hoạt, tạm ngưng hoặc đã kết thúc.
* **Luồng sự kiện chính**:
  1. Người dùng mở tab "Lịch uống" $\rightarrow$ Xem danh sách lịch trình theo thuốc.
  2. Hiển thị giờ uống, liều lượng mỗi lần, tần suất và ngày kết thúc.
* **Quy tắc liên quan**: `BR-SCH-001`.

---

### 3.3.2. Thiết lập Lịch trình uống thuốc mới (UC10)
* **Tác nhân**: User (Patient), Caregiver (cho Dependent).
* **Mô tả**: Cấu hình kế hoạch uống thuốc định kỳ cho bản thân hoặc người phụ thuộc.
* **Luồng sự kiện chính**:
  1. Người dùng chọn "+ Tạo lịch uống thuốc".
  2. Chọn đối tượng (Bản thân / Người phụ thuộc).
  3. Chọn thuốc từ Tủ thuốc hoặc từ Đơn thuốc.
  4. Chọn tần suất (Hàng ngày, Cách ngày, Ngày trong tuần), số cữ trong ngày và khung giờ cụ thể.
  5. Chọn thời điểm gắn với bữa ăn (Trước/Sau/Trong ăn).
  6. Hệ thống kiểm tra xung đột khoảng cách cữ $<4$ giờ theo `BR-SCH-002` (hiển thị cảnh báo nếu vi phạm).
  7. Bấm "Hoàn tất & Kích hoạt" $\rightarrow$ Tự động đăng ký báo thức cục bộ Exact Alarm cho 7 ngày tiếp theo.
* **Quy tắc liên quan**: `BR-SCH-001`, `BR-SCH-002`, `BR-REM-001`.

---

### 3.3.3. Điều chỉnh / Tạm ngưng Lịch trình (UC11)
* **Tác nhân**: User, Caregiver.
* **Mô tả**: Thay đổi giờ uống hoặc tạm dừng lịch nhắc nhở khi có chỉ định tạm ngưng từ bác sĩ.
* **Luồng sự kiện chính**:
  1. Người dùng chọn một lịch trình đang chạy $\rightarrow$ Bấm "Điều chỉnh giờ" hoặc "Tạm ngưng".
  2. Nếu tạm ngưng $\rightarrow$ Huỷ các Exact Alarm đã đăng ký trên thiết bị.
* **Quy tắc liên quan**: `BR-SCH-001`.

---

### 3.3.4. Tiếp nhận Thông báo Nhắc nhở uống thuốc (UC12)
* **Tác nhân**: Notification Engine, User, Caregiver.
* **Mô tả**: Phát thông báo nhắc nhở toàn màn hình / Head-up kèm chuông đúng giờ ngay cả khi ngoại tuyến.
* **Luồng sự kiện chính**:
  1. Đúng thời điểm `ScheduleTime`, chuông báo phát lên kèm thông tin thuốc và liều lượng.
  2. Người dùng tương tác:
     - Bấm **[ĐÃ UỐNG]** $\rightarrow$ Thực thi `UC13`, ghi nhận `Taken` và trừ tồn kho.
     - Bấm **[NHẮC LẠI SAU 10 PHÚT]** (Snooze) $\rightarrow$ Tạm ẩn và báo lại sau 10 phút (tối đa 3 lần theo `BR-REM-002`).
     - Bấm **[BỎ QUA]** $\rightarrow$ Chọn lý do và ghi nhận `Skipped`.
  3. Nếu quá 120 phút không tương tác $\rightarrow$ Chuyển `Missed` và kiểm tra điều kiện Caregiver Alert (`UC18`).
* **Quy tắc liên quan**: `BR-REM-001`, `BR-REM-002`, `BR-INT-001`, `BR-ALT-001`.

---

## PHÂN HỆ 4: NHẬT KÝ XÁC NHẬN UỐNG THUỐC & TUÂN THỦ ĐIỀU TRỊ

### 3.4.1. Xác nhận Uống thuốc (UC13)
* **Tác nhân**: User, Caregiver.
* **Mô tả**: Xác nhận cữ thuốc trên Today View hoặc trên thông báo nhắc nhở.
* **Luồng sự kiện chính**:
  1. Người dùng nhấn nút "Đã uống" trên thẻ cữ thuốc.
  2. Hệ thống phân loại thời gian: $[-30\text{m}, +30\text{m}] \rightarrow \text{Taken}$; $(+30\text{m}, +120\text{m}] \rightarrow \text{Taken Late}$.
  3. Trừ lùi số lượng tồn kho thuốc: $\text{Quantity} = \text{Quantity} - \text{Liều}$.
  4. Ghi nhận `INTAKE_LOG` và đẩy vào hàng đợi `SyncQueue`.
  5. Cập nhật lại Chuỗi ngày tuân thủ (Streak).
* **Quy tắc liên quan**: `BR-MED-002`, `BR-INT-001`, `BR-ADH-002`.

---

### 3.4.2. Xác nhận Uống bù cữ thuốc bị bỏ lỡ (UC14)
* **Tác nhân**: User, Caregiver.
* **Mô tả**: Cho phép người dùng bấm xác nhận bù cho một cữ thuốc bị đánh dấu `Missed` trong vòng 48 giờ.
* **Luồng sự kiện chính**:
  1. Người dùng bấm vào cữ thuốc màu đỏ (`Missed`) trong ngày $\rightarrow$ Chọn "Xác nhận uống bù".
  2. Nhập giờ uống thực tế $\rightarrow$ Hệ thống chuyển trạng thái sang `Taken Late`.
  3. Tự động trừ số lượng tồn kho thuốc tương ứng.
* **Quy tắc liên quan**: `BR-INT-002`, `BR-MED-002`.

---

### 3.4.3. Xem Thống kê Tuân thủ & Chuỗi ngày Streak (UC15)
* **Tác nhân**: User, Family Manager, Caregiver.
* **Mô tả**: Xem báo cáo tỷ lệ tuân thủ điều trị theo tuần/tháng và theo dõi chuỗi ngày liên tục (*Adherence Streak*).
* **Luồng sự kiện chính**:
  1. Người dùng mở tab "Báo cáo".
  2. Hệ thống tổng hợp: Tỷ lệ tuân thủ $\text{Adherence Rate (\%)}$, Chuỗi ngày hiện tại `Current Streak`, Kỷ lục `Longest Streak` và Biểu đồ phân bố (Đúng giờ, Trễ, Bỏ lỡ, Bỏ qua).
* **Quy tắc liên quan**: `BR-ADH-001`, `BR-ADH-002`.

---

## PHÂN HỆ 5: QUẢN LÝ GIA ĐÌNH & CHĂM SÓC NGƯỜI PHỤ THUỘC

### 3.5.1. Khởi tạo Nhóm Gia đình & Mời thành viên (UC16)
* **Tác nhân**: Family Manager, Invitee.
* **Mô tả**: Tạo không gian gia đình, tạo tủ thuốc chung và gửi mã mời (hết hạn 7 ngày theo `BR-FAM-002`).
* **Luồng sự kiện chính**:
  1. Người dùng chọn "Tạo nhóm Gia đình mới" $\rightarrow$ Nhập tên nhóm.
  2. Hệ thống gán người tạo làm `Family Manager` và khởi tạo Tủ thuốc gia đình liên kết.
  3. Manager bấm "+ Mời thành viên" (qua email hoặc mã 6 ký tự).
  4. Người được mời chấp nhận $\rightarrow$ Trở thành `Family Member` có toàn quyền ghi vào tủ thuốc chung.
* **Quy tắc liên quan**: `BR-FAM-001`, `BR-FAM-002`.

---

### 3.5.2. Quản lý Hồ sơ & Lịch thuốc Người phụ thuộc (UC17)
* **Tác nhân**: Family Manager, Caregiver.
* **Mô tả**: Tạo hồ sơ cho trẻ em, người già và phân quyền `CanManage` cho Người chăm sóc quản lý hộ toàn bộ lịch thuốc.
* **Luồng sự kiện chính**:
  1. Manager chọn "+ Thêm người phụ thuộc", nhập họ tên, ngày sinh, mối quan hệ và chỉ định `Caregiver`.
  2. Caregiver chuyển đổi ngữ cảnh hồ sơ sang Dependent $\rightarrow$ Quét đơn thuốc hộ, tạo lịch nhắc hộ và xác nhận uống hộ.
* **Quy tắc liên quan**: `BR-FAM-003`.

---

### 3.5.3. Tiếp nhận Cảnh báo Khẩn cấp Caregiver Alert (UC18)
* **Tác nhân**: Notification Service, Caregiver, Family Manager.
* **Mô tả**: Phát cảnh báo khẩn cấp đến điện thoại người chăm sóc khi người bệnh bỏ lỡ 2 cữ thuốc liên tiếp.
* **Luồng sự kiện chính**:
  1. Cữ thuốc thứ hai của người bệnh rơi vào `Missed` $\rightarrow$ Thỏa mãn điều kiện `BR-ALT-001`.
  2. Kiểm tra Cooldown 4 giờ (`BR-ALT-002`) $\rightarrow$ Bắn thông báo đẩy FCM khẩn cấp tới Caregiver.
  3. Caregiver bấm thông báo $\rightarrow$ Mở màn hình Giám sát Gia đình kèm nút "Gọi điện nhanh".
* **Quy tắc liên quan**: `BR-ALT-001`, `BR-ALT-002`.

---

## PHÂN HỆ 6: TRỢ LÝ AI & TƯ VẤN CHUYÊN MÔN

### 3.6.1. Tra cứu Hướng dẫn Thuốc với Trợ lý AI (UC19)
* **Tác nhân**: User (Patient).
* **Mô tả**: Hỏi đáp hướng dẫn sử dụng thuốc với Trợ lý AI có cơ chế cấp quyền riêng tư theo phiên 24 giờ.
* **Luồng sự kiện chính**:
  1. Người dùng mở tab "Trợ lý AI".
  2. Hệ thống hiển thị Bottom Sheet cấp quyền: `[ ] Tủ thuốc`, `[ ] Đơn thuốc` (mặc định TẮT).
  3. Người dùng tích chọn và bấm "Bắt đầu phiên (24h)".
  4. Người dùng gửi câu hỏi $\rightarrow$ Backend AI truy xuất tài liệu Dược chính thống và context được cấp quyền để trả lời.
  5. Câu trả lời luôn kèm Tuyên bố miễn trừ y tế và từ chối mọi yêu cầu chẩn đoán bệnh theo `BR-AI-002`.
* **Quy tắc liên quan**: `BR-AI-001`, `BR-AI-002`.

---

### 3.6.2. Tư vấn 1-1 với Bác sĩ & Chia sẻ Thẻ Đơn thuốc (UC20)
* **Tác nhân**: User, Verified Doctor.
* **Mô tả**: Nhắn tin tư vấn trực tiếp với Bác sĩ và đính kèm Thẻ Đơn thuốc thu gọn vào phòng chat.
* **Luồng sự kiện chính**:
  1. Bệnh nhân mở phòng chat với Bác sĩ chuyên khoa.
  2. Soạn tin nhắn và bấm "[+] Đính kèm Thẻ y tế", chọn Đơn thuốc cần hỏi.
  3. Thẻ đơn thuốc hiển thị trong bong bóng chat để Bác sĩ xem và tư vấn chính xác.
* **Quy tắc liên quan**: `BR-DOC-001`, `BR-DOC-002`.

---

### 3.6.3. Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ Xác thực (UC21)
* **Tác nhân**: User, Verified Doctor.
* **Mô tả**: Người dùng đăng câu hỏi y tế theo chủ đề; Bác sĩ đã xác thực trả lời có gắn Huy hiệu Bác sĩ Chuyên khoa.
* **Luồng sự kiện chính**:
  1. Người dùng chọn Chủ đề y tế $\rightarrow$ Bấm "Đăng câu hỏi".
  2. Bác sĩ chuyên khoa xem bài viết và gửi câu trả lời.
  3. Câu trả lời của Bác sĩ được gắn Huy hiệu Tích xanh "Bác sĩ Chuyên khoa" theo `BR-DOC-002`.
* **Quy tắc liên quan**: `BR-DOC-002`.

---

## PHÂN HỆ 7: QUẢN TRỊ HỆ THỐNG (ADMIN WEB)

### 3.7.1. Xét duyệt Chứng chỉ Bác sĩ (UC22)
* **Tác nhân**: System Admin, Doctor.
* **Mô tả**: Quản trị viên đối soát ảnh chứng chỉ hành nghề và phê duyệt hoặc từ chối hồ sơ bác sĩ.
* **Luồng sự kiện chính**:
  1. Admin mở danh sách "Bác sĩ Chờ duyệt" trên Web Portal.
  2. Bấm xem chi tiết hồ sơ và ảnh chứng chỉ hành nghề.
  3. Nếu hợp lệ: Bấm "Phê duyệt" $\rightarrow$ Bác sĩ được cấp trạng thái `verified` và gắn Huy hiệu.
  4. Nếu không hợp lệ: Bấm "Từ chối" $\rightarrow$ Bắt buộc nhập lý do từ chối theo `FR-ADM-001`.
* **Quy tắc liên quan**: `BR-DOC-002`, `FR-ADM-001`.

---

### 3.7.2. Khóa / Mở khóa Tài khoản Người dùng (UC23)
* **Tác nhân**: System Admin.
* **Mô tả**: Khóa tài khoản người dùng vi phạm quy chuẩn cộng đồng hoặc mở khóa sau khi khiếu nại thành công.
* **Luồng sự kiện chính**:
  1. Admin tìm kiếm tài khoản người dùng vi phạm $\rightarrow$ Bấm "Khóa tài khoản".
  2. Hệ thống cập nhật `USER.Status = 'disabled'` và lập tức thu hồi toàn bộ token phiên đăng nhập.
* **Quy tắc liên quan**: `vai-tro-actor.md` (Mục 5.1).
