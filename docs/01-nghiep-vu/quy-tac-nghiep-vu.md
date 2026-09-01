# Bộ Quy Tắc Nghiệp Vụ Cốt Lõi (Business Rules Specification)

> [!IMPORTANT]
> Tài liệu này chuẩn hóa toàn bộ các Quy tắc Nghiệp vụ (**Business Rules - BR**) bắt buộc của nền tảng **MediTwin**. Đây là căn cứ tối cao duy nhất (Single Source of Truth) để các đội ngũ Phát triển Phần mềm, Thiết kế CSDL, Triển khai AI và Kiểm thử (QA/QC) đối soát tính đúng đắn.

---

## 1. Phân hệ Quản lý Thuốc & Tồn kho (Domain: Medication & Stock)

### BR-MED-001: Khởi tạo Thuốc từ Danh mục vs Thuốc Tự nhập (Drug Catalog vs Custom Drug)
* **Mục đích**: Chuẩn hóa tối đa dữ liệu dược phẩm đồng thời vẫn cho phép người dùng lưu trữ các loại thuốc đặc thù ngoài danh mục.
* **Actor áp dụng**: User (Patient), Family Member, Family Manager, Caregiver.
* **Điều kiện**: Người dùng thực hiện thêm mới thuốc vào Tủ thuốc cá nhân hoặc Tủ thuốc gia đình.
* **Quy tắc**:
  1. Khi người dùng nhập từ khóa tìm kiếm tên thuốc, hệ thống thực hiện tìm kiếm mờ (Fuzzy Search Trigram) trên Cơ sở dữ liệu Dược tham chiếu (`Drug Database`).
  2. Nếu tìm thấy thuốc trong danh mục: Hệ thống tự động điền sẵn các thông tin chuẩn hóa: Tên chuẩn, Hoạt chất, Hàm lượng, Dạng bào chế, Nhà sản xuất và gán `DrugID`.
  3. Nếu không tìm thấy hoặc người dùng chủ động chọn "Thêm thuốc tự nhập": Hệ thống cho phép người dùng tự nhập tên thuốc tùy ý, gán cờ `IsCustomDrug = TRUE` và `DrugID = NULL`.
* **Hành vi khi vi phạm**: Không cho phép lưu thuốc nếu để trống trường Tên thuốc hoặc Đơn vị tính.

---

### BR-MED-002: Quản lý Tồn kho & Tự động trừ lùi khi Uống thuốc (Stock Auto-Deduction)
* **Mục đích**: Tự động hóa việc theo dõi số lượng thuốc thực tế còn lại trong tủ, tránh tình trạng hết thuốc đột ngột.
* **Actor áp dụng**: System Backend, Local SQLite Engine, User.
* **Điều kiện**: Tủ thuốc có lưu trường số lượng tồn kho `Quantity > 0` và người dùng thực hiện xác nhận cữ thuốc (`Taken` hoặc `Taken Late`).
* **Quy tắc**:
  1. Khi người dùng xác nhận đã uống một cữ thuốc thuộc lịch trình: Hệ thống tự động trừ số lượng tồn kho của bản ghi thuốc tương ứng trong tủ: $\text{Quantity}_{\text{mới}} = \text{Quantity}_{\text{cũ}} - \text{Liều lượng cữ uống}$.
  2. Nếu $\text{Quantity}_{\text{cũ}} < \text{Liều lượng cữ uống}$: Hệ thống ghi nhận số lượng tồn kho về `0` và hiển thị cảnh báo: *"Tủ thuốc đã hết loại thuốc này, vui lòng bổ sung"*.
  3. Nếu người dùng hủy xác nhận uống thuốc (chuyển từ `Taken` về `Skipped` hoặc hủy thao tác nhầm): Hệ thống tự động cộng hoàn trả lại đúng số lượng liều đã trừ trước đó.
* **Ngoại lệ**: Nếu người dùng không cài đặt số lượng tồn kho (`Quantity = NULL` - chế độ không theo dõi tồn kho) thì bỏ qua bước trừ lùi.

---

### BR-MED-003: Cảnh báo Ngưỡng Tồn kho thấp & Thuốc Hết hạn (Stock & Expiry Alert)
* **Mục đích**: Ngăn ngừa rủi ro uống phải thuốc quá hạn hoặc gián đoạn phác đồ điều trị do hết thuốc.
* **Actor áp dụng**: Notification Engine, User, Caregiver.
* **Quy tắc**:
  1. **Cảnh báo tồn kho thấp**: Khi số lượng tồn kho $\text{Quantity} \le \text{Ngưỡng cảnh báo}$ (mặc định còn dưới 3 ngày uống theo lịch trình hoặc dưới 5 đơn vị liều): Hệ thống hiển thị biểu tượng cảnh báo màu vàng cam trên thẻ thuốc và đẩy thông báo nhắc người dùng mua bổ sung.
  2. **Cảnh báo hạn sử dụng**:
     - *Sắp hết hạn*: Còn dưới 30 ngày tính đến `ExpiryDate` $\rightarrow$ Hiển thị nhãn cảnh báo màu vàng: *"Hạn dùng còn [X] ngày"*.
     - *Đã quá hạn*: Ngày hiện tại $> \text{ExpiryDate}$ $\rightarrow$ Hiển thị nhãn cảnh báo màu đỏ đậm: *"ĐÃ HẾT HẠN - KHÔNG ĐƯỢC UỐNG"*, đồng thời hiển thị hộp thoại cảnh báo nguy hiểm khi người dùng mở lịch uống thuốc này.

---

### BR-MED-004: Xử lý Trùng lặp Thuốc trong cùng một Tủ (Duplicate Drug Handling)
* **Mục đích**: Tránh tạo nhiều bản ghi rác cho cùng một loại thuốc trong một tủ thuốc.
* **Actor áp dụng**: User, Family Member.
* **Quy tắc**:
  1. Khi thêm thuốc mới nếu trùng hoàn toàn `DrugID` (đối với thuốc danh mục) hoặc trùng Tên thuốc + Hàm lượng (đối với thuốc tự nhập) với bản ghi đã có trong cùng một tủ thuốc:
  2. Hệ thống hiển thị hộp thoại gợi ý: *"Thuốc này đã có trong tủ thuốc (Tồn kho hiện tại: [N]). Bạn có muốn cộng dồn số lượng tồn kho mới vào thuốc cũ không?"*.
  3. Nếu người dùng chọn "Cộng dồn": Hệ thống thực hiện $\text{Quantity}_{\text{mới}} = \text{Quantity}_{\text{cũ}} + \text{Quantity}_{\text{nhập thêm}}$ và cập nhật lại Hạn sử dụng (nếu hạn mới xa hơn).
  4. Nếu người dùng chọn "Tạo bản ghi mới": Hệ thống cho phép tạo bản ghi độc lập (phục vụ trường hợp khác số lô/hạn dùng).

---

## 2. Phân hệ Đơn thuốc & Số hóa OCR (Domain: Prescription & OCR)

### BR-RX-001: Kiểm duyệt Bắt buộc Kết quả Quét ảnh (Human-in-the-loop OCR Gate)
* **Mục đích**: Đảm bảo an toàn y khoa, không để sai sót nhận dạng AI ảnh hưởng trực tiếp đến dữ liệu điều trị.
* **Actor áp dụng**: User (Patient), Caregiver.
* **Điều kiện**: Người dùng thêm đơn thuốc bằng hình thức chụp ảnh / tải ảnh đơn thuốc.
* **Quy tắc**:
  1. Dữ liệu trích xuất từ OCR Engine (Tên bác sĩ, Chẩn đoán, Danh sách thuốc, Hàm lượng, Số lượng, Hướng dẫn uống) **TUYỆT ĐỐI KHÔNG ĐƯỢC LƯU TRỰC TIẾP** vào cơ sở dữ liệu.
  2. Hệ thống bắt buộc điều hướng người dùng sang màn hình **Xác minh Kết quả OCR (Verification Screen)**.
  3. Tất cả các trường thông tin đều ở trạng thái có thể chỉnh sửa (`Editable Form`).
  4. Hệ thống hiển thị cảnh báo: *"Vui lòng đối chiếu kỹ với đơn thuốc gốc trước khi lưu"*.
  5. Chỉ khi người dùng nhấn nút "Xác nhận & Lưu đơn thuốc", dữ liệu mới được ghi nhận chính thức vào SQLite/PostgreSQL.

---

### BR-RX-002: Xử lý Thuốc Quét OCR không khớp Danh mục (No-Match Fallback)
* **Mục đích**: Đảm bảo trải nghiệm liền mạch ngay cả khi đơn thuốc viết tay hoặc dùng biệt dược hiếm.
* **Actor áp dụng**: User, Backend OCR Service.
* **Quy tắc**:
  1. Khi OCR nhận diện một tên thuốc từ ảnh, hệ thống chạy Fuzzy Match với Drug DB.
  2. Nếu độ tương đồng $\text{Similarity} \ge 80\%$: Hệ thống tự động gợi ý tên chuẩn hóa kèm nhãn *"Đã khớp danh mục"*.
  3. Nếu độ tương đồng $< 80\%$ (Không tìm thấy thuốc khớp): Hệ thống giữ nguyên chuỗi văn bản nhận dạng được, gắn nhãn cảnh báo màu vàng *"Thuốc tự nhập (Chưa khớp danh mục)"* và cho phép người dùng gõ lại hoặc giữ nguyên dạng Custom Drug.

---

### BR-RX-003: Quản lý Vòng đời & Trạng thái Đơn thuốc (Prescription Lifecycle)
* **Mục đích**: Theo dõi tính hiệu lực của đợt điều trị.
* **Các trạng thái**:
  - `active` (Đang điều trị): Đơn thuốc có ít nhất một lịch uống thuốc đang chạy.
  - `completed` (Đã hoàn thành): Tất cả các lịch uống thuốc thuộc đơn đã kết thúc thời gian điều trị.
  - `archived` (Lưu trữ): Người dùng chủ động lưu trữ đơn thuốc cũ để tra cứu lịch sử khám bệnh.
* **Quy tắc**: Khi người dùng chỉnh sửa hoặc xóa một Đơn thuốc, hệ thống hiển thị thông báo hỏi người dùng có muốn đồng thời cập nhật/hủy các Lịch trình uống thuốc liên kết với đơn này hay không.

---

## 3. Phân hệ Lịch trình Uống thuốc (Domain: Medication Schedule)

### BR-SCH-001: Quy tắc Cấu hình Lịch trình Dùng thuốc (Schedule Configuration Rules)
* **Mục đích**: Định nghĩa đầy đủ các tham số cần thiết cho một kế hoạch uống thuốc chuẩn y khoa.
* **Actor áp dụng**: User, Caregiver (cho Dependent).
* **Quy tắc cấu hình bắt buộc**:
  1. **Thuốc chỉ định**: Phải chọn từ Tủ thuốc cá nhân/gia đình hoặc chọn từ Đơn thuốc.
  2. **Liều lượng mỗi lần**: Số lượng cụ thể (VD: 1 viên, 2 gói, 5 ml) và Đơn vị tính bắt buộc $> 0$.
  3. **Tần suất dùng thuốc (Frequency)**: Hỗ trợ 3 chế độ:
     - *Hàng ngày (Daily)*: Chọn các khung giờ uống cố định trong ngày (1 cữ, 2 cữ, 3 cữ, 4 cữ/ngày).
     - *Cách ngày (Interval)*: Uống cách nhau N ngày (VD: cách 1 ngày, cách 2 ngày).
     - *Ngày cố định trong tuần (Specific Weekdays)*: Chọn các thứ cụ thể (VD: Thứ 2, Thứ 4, Thứ 6).
  4. **Thời điểm liên quan đến bữa ăn**: Chọn 1 trong 4 giá trị: *Trước ăn (30 phút)*, *Sau ăn (30 phút)*, *Trong khi ăn*, *Không phụ thuộc bữa ăn*.
  5. **Thời gian điều trị**: Bắt buộc có Ngày bắt đầu (`StartDate`). Ngày kết thúc (`EndDate`) có thể xác định (theo đơn thuốc) hoặc không thời hạn (đối với bệnh mạn tính suốt đời).

---

### BR-SCH-002: Kiểm soát Xung đột Giờ uống & Khoảng cách Liều (Schedule Conflict Check)
* **Mục đích**: Hạn chế người dùng vô tình đặt lịch uống dồn dập trong khoảng thời gian quá ngắn.
* **Actor áp dụng**: System UI / Backend Validator.
* **Quy tắc**:
  1. Nếu người dùng cài đặt 2 cữ uống của **CÙNG MỘT LOẠI THUỐC** có khoảng cách thời gian $< 4\text{ giờ}$: Hệ thống hiển thị cảnh báo màu vàng: *"Khoảng cách giữa 2 cữ uống thuốc này dưới 4 giờ. Vui lòng kiểm tra lại hướng dẫn của bác sĩ"*.
  2. Cảnh báo mang tính khuyến cáo, hệ thống không chặn hoàn toàn nếu người dùng xác nhận đó là chỉ định đặc biệt từ bác sĩ.

---

## 4. Phân hệ Thông báo Nhắc nhở (Domain: Reminder Engine)

### BR-REM-001: Cơ chế Kích hoạt Thông báo & Ngoại tuyến (Offline-First Triggering)
* **Mục đích**: Đảm bảo $100\%$ chuông báo và thông báo đẩy được kích hoạt đúng giờ ngay cả khi thiết bị không có mạng Internet.
* **Actor áp dụng**: Local Notification Engine trên Mobile Client (SQLite + Local Alarm Manager).
* **Quy tắc**:
  1. Mỗi khi Lịch trình được tạo hoặc cập nhật, ứng dụng di động tự động đăng ký các mốc báo thức cục bộ (`Local Exact Alarms`) vào hệ điều hành (Android/iOS) cho 7 ngày tiếp theo.
  2. Tại đúng thời điểm `ScheduleTime`, ứng dụng phát thông báo toàn màn hình / thông báo đẩy kèm chuông báo và nút thao tác nhanh: **[ĐÃ UỐNG]** và **[NHẮC LẠI SAU 10 PHÚT]**.

---

### BR-REM-002: Cơ chế Nhắc lại & Leo thang Nhắc nhở (Snooze & Escalation)
* **Mục đích**: Hạn chế tối đa việc người dùng bỏ quên thuốc khi đang bận công việc.
* **Actor áp dụng**: Notification Engine.
* **Quy tắc**:
  1. Nếu người dùng nhấn **[NHẮC LẠI SAU 10 PHÚT]** (Snooze): Hệ thống tạm ẩn thông báo và kích hoạt lại đúng sau 10 phút. Một cữ thuốc cho phép Snooze tối đa 3 lần (tổng cộng 30 phút).
  2. Nếu sau 30 phút kể từ giờ hẹn mà người dùng không có bất kỳ tương tác nào: Hệ thống phát một thông báo nhắc nhở thứ hai với mức độ ưu tiên cao (*High Priority Notification*): *"Bạn có cữ thuốc lúc [HH:mm] chưa xác nhận uống"*.

---

## 5. Phân hệ Nhật ký Xác nhận Uống thuốc (Domain: Intake Logging)

### BR-INT-001: Định nghĩa Trạng thái & Cửa sổ Xác nhận (Confirmation Window)
* **Mục đích**: Phân loại chính xác hành vi tuân thủ điều trị thực tế của người dùng dựa trên trục thời gian.
* **Actor áp dụng**: User, Caregiver (cho Dependent).
* **Quy tắc phân loại trạng thái**:
  1. **Cửa sổ xác nhận cho phép**: Từ trước giờ hẹn 30 phút đến sau giờ hẹn 120 phút.
  2. **Trạng thái `Taken` (Đã uống đúng giờ)**: Người dùng bấm xác nhận trong khoảng thời gian từ $[-30\text{ phút}, +30\text{ phút}]$ so với giờ hẹn.
  3. **Trạng thái `Taken Late` (Đã uống trễ)**: Người dùng bấm xác nhận trong khoảng thời gian từ $(+30\text{ phút}, +120\text{ phút}]$ sau giờ hẹn.
  4. **Trạng thái `Missed` (Bỏ lỡ)**: Quá $+120\text{ phút}$ tính từ giờ hẹn mà không có bất kỳ thao tác xác nhận nào $\rightarrow$ Hệ thống tự động chuyển trạng thái cữ thuốc sang `Missed`.
  5. **Trạng thái `Skipped` (Chủ động bỏ qua)**: Người dùng bấm "Bỏ qua cữ này" trước hoặc trong cửa sổ xác nhận, bắt buộc chọn lý do: *Bị nôn ói / Quên mang thuốc / Bác sĩ chỉ định ngưng / Khác*. Cữ thuốc `Skipped` có lý do y khoa hợp lệ sẽ không bị tính là điểm trừ tiêu cực trong tỷ lệ tuân thủ.

---

### BR-INT-002: Quy tắc Xác nhận Bù & Chỉnh sửa Lịch sử (Late Intake Compensation)
* **Mục đích**: Cho phép người dùng cập nhật lại đúng thực tế nếu đã uống thuốc nhưng quên bấm app tại thời điểm uống.
* **Actor áp dụng**: User, Caregiver.
* **Quy tắc**:
  1. Người dùng được phép bấm vào một cữ thuốc đã bị đánh dấu `Missed` trong ngày hiện tại để chuyển thành `Taken Late` (Uống bù).
  2. Khi xác nhận bù, hệ thống yêu cầu người dùng chọn giờ uống thực tế và tự động kích hoạt trừ tồn kho thuốc tương ứng theo `BR-MED-002`.
  3. Người dùng không được phép tự ý sửa đổi lịch sử uống thuốc của các ngày trước đó quá 48 giờ để đảm bảo tính trung thực của dữ liệu điều trị.

---

## 6. Phân hệ Đo lường Tuân thủ Điều trị (Domain: Adherence & Streak)

### BR-ADH-001: Công thức Tính Tỷ lệ Tuân thủ (Adherence Rate Calculation)
* **Mục đích**: Định lượng mức độ tuân thủ phác đồ điều trị theo tuần, tháng để người dùng và bác sĩ đánh giá hiệu quả.
* **Actor áp dụng**: Analytics Engine, Dashboard.
* **Công thức chuẩn**:
  $$\text{Adherence Rate (\%)} = \frac{\text{Tổng số liều (Taken + Taken Late)}}{\text{Tổng số liều lên lịch (Scheduled) trong kỳ} - \text{Tổng số liều Skipped có lý do y tế}} \times 100\%$$
* **Phân loại mức độ tuân thủ**:
  - $\ge 90\%$: **Rất tốt** (Màu xanh lục - Đạt mục tiêu kiểm soát bệnh).
  - $75\% - 89\%$: **Trung bình** (Màu vàng - Cần cải thiện).
  - $< 75\%$: **Kém / Nguy cơ cao** (Màu đỏ - Cần sự can thiệp và nhắc nhở từ người thân/bác sĩ).

---

### BR-ADH-002: Thuật toán Chuỗi ngày Tuân thủ (Adherence Streak & Reset Rule)
* **Mục đích**: Tạo động lực tâm lý (Gamification lành mạnh) khuyến khích người bệnh duy trì thói quen uống thuốc đều đặn.
* **Actor áp dụng**: Analytics Engine.
* **Quy tắc tính toán**:
  1. Một ngày được tính là **Hoàn thành đạt chuẩn (Day Completed)** khi và chỉ khi: $100\%$ các cữ thuốc được lên lịch trong ngày đó ở trạng thái `Taken`, `Taken Late` hoặc `Skipped có lý do`.
  2. **Tăng Streak**: Nếu ngày hôm nay hoàn thành đạt chuẩn $\rightarrow \text{Streak} = \text{Streak} + 1\text{ ngày}$.
  3. **Quy tắc Reset Streak**: Nếu trong ngày có **bất kỳ 1 cữ thuốc nào bị rơi vào trạng thái `Missed`** mà không được xác nhận bù trước 23:59 cùng ngày $\rightarrow$ Chuỗi `Streak` bị reset về `0`.
  4. Hệ thống ghi nhận kỷ lục `Longest Streak` (Chuỗi ngày tuân thủ dài nhất) để người dùng theo dõi tiến bộ của bản thân.

---

## 7. Phân hệ Quản lý Gia đình & Tủ thuốc Chung (Domain: Family Care)

### BR-FAM-001: Quyền Bình đẳng trong Tủ thuốc Gia đình (Shared Cabinet Rights)
* **Mục đích**: Đảm bảo các thành viên cùng sinh sống trong gia đình đều có thể quán xuyến và cập nhật số lượng thuốc dùng chung.
* **Actor áp dụng**: Family Manager, Family Member.
* **Điều kiện**: Thành viên đã tham gia nhóm gia đình (`FAMILY_MEMBER.JoinedAt` hợp lệ).
* **Quy tắc**:
  1. Mọi thành viên trong nhóm gia đình đều có quyền ngang nhau: Xem, Thêm thuốc mới, Chỉnh sửa thông tin, Cập nhật số lượng tồn kho và Xóa thuốc trong **Tủ thuốc chung của gia đình**.
  2. Mọi thao tác thêm/sửa/xóa thuốc chung đều được ghi vết lịch sử (`Audit Log`): Ghi nhận rõ *Ai đã sửa, vào thời gian nào, số lượng thay đổi ra sao* để các thành viên khác cùng theo dõi.

---

### BR-FAM-002: Vòng đời Lời mời Gia đình (Family Invitation Expiry)
* **Mục đích**: Đảm bảo an toàn và bảo mật khi mời thành viên vào nhóm gia đình.
* **Actor áp dụng**: Family Manager, Invitee (Người được mời).
* **Quy tắc**:
  1. Lời mời tham gia gia đình được gửi qua Email hoặc Mã mời 6 ký tự (`Invitation Code`).
  2. **Thời hạn hiệu lực**: Lời mời có giá trị trong vòng **7 ngày** (`ExpiresAt = CreatedAt + 7 days`). Sau 7 ngày, trạng thái tự động chuyển sang `expired`.
  3. Khi người được mời bấm "Chấp nhận" (`Accept`): Bản ghi thành viên được tạo trong `FAMILY_MEMBER` và lời mời chuyển sang `accepted`.
  4. Nếu người được mời bấm "Từ chối" (`Reject`): Lời mời chuyển sang `rejected` và hủy liên kết.

---

### BR-FAM-003: Quản lý Người phụ thuộc & Quyền CanManage (Dependent Management)
* **Mục đích**: Hỗ trợ chăm sóc trẻ em và người già không có khả năng tự sử dụng ứng dụng.
* **Actor áp dụng**: Family Manager, Caregiver.
* **Quy tắc**:
  1. Chỉ có `Family Manager` mới có quyền tạo hồ sơ **Người phụ thuộc (Dependent)** trong nhóm gia đình.
  2. Khi tạo Dependent, Manager chỉ định ít nhất một `Caregiver` (Người chăm sóc) trong gia đình và cấp quyền `CanManage = TRUE`.
  3. Người có quyền `CanManage` được quyền: Quét đơn thuốc hộ, tạo lịch uống thuốc hộ, nhận thông báo nhắc nhở hộ và bấm xác nhận đã uống thuốc hộ cho Dependent.

---

### BR-FAM-004: Kiểm soát Chia sẻ Hồ sơ Riêng tư (Revocable Profile Sharing)
* **Mục đích**: Tôn trọng quyền riêng tư cá nhân của các thành viên độc lập trong gia đình.
* **Actor áp dụng**: Family Member, Family Manager.
* **Quy tắc**:
  1. Mặc định khi tham gia gia đình, hồ sơ đơn thuốc và lịch uống thuốc cá nhân của thành viên là **HOÀN TOÀN RIÊNG TƯ (Privacy by Default)**.
  2. Thành viên có thể chủ động chọn chia sẻ: Bật toggle *"Chia sẻ lịch uống thuốc cho gia đình theo dõi"*.
  3. Thành viên có quyền thu hồi quyền chia sẻ bất kỳ lúc nào (`Revoke Sharing`), khi đó các thành viên khác lập tức không còn thấy dữ liệu cá nhân của người này.

---

## 8. Phân hệ Cảnh báo Khẩn cấp Người thân (Domain: Caregiver Alert)

### BR-ALT-001: Điều kiện Kích hoạt Cảnh báo 2 Liều Liên tiếp (Consecutive Missed Dose Alert)
* **Mục đích**: Phát hiện kịp thời nguy cơ bỏ điều trị ở người già hoặc bệnh nhân mạn tính để người thân can thiệp hỗ trợ.
* **Actor áp dụng**: Notification Service, Caregiver, Family Manager.
* **Quy tắc đếm 2 liều liên tiếp**:
  1. Hệ thống giám sát lịch sử `INTAKE_LOG` của người bệnh.
  2. Sự kiện **Caregiver Alert** được kích hoạt khi xảy ra 1 trong 2 trường hợp:
     - **Trường hợp A (Theo thuốc)**: Người bệnh bỏ lỡ (`Missed`) **2 cữ uống liên tiếp của CÙNG MỘT LOẠI THUỐC** (ví dụ: Thuốc huyết áp cữ Sáng ngày 1 và cữ Sáng ngày 2 đều bị Missed).
     - **Trường hợp B (Theo ngày)**: Người bệnh bỏ lỡ **2 khung giờ uống thuốc liên tiếp bất kỳ trong cùng một ngày** (ví dụ: Cữ Trưa và cữ Chiều cùng ngày đều bị Missed).
  3. Khi điều kiện thỏa mãn: Hệ thống lập tức gửi thông báo đẩy khẩn cấp (*Urgent Push Notification*) đến toàn bộ các tài khoản Người chăm sóc (`Caregiver`) và `Family Manager` có liên kết.
  4. Nội dung thông báo: *"CẢNH BÁO: [Tên người thân] đã bỏ lỡ 2 cữ thuốc liên tiếp ([Tên thuốc/Khung giờ]). Vui lòng liên hệ kiểm tra"*.

---

### BR-ALT-002: Cơ chế Chống Spam & Giới hạn Tần suất Cảnh báo (Alert Rate Limiting)
* **Mục đích**: Tránh gây hoang mang và phiền hà cho người thân khi hệ thống gửi thông báo lặp đi lặp lại.
* **Actor áp dụng**: Notification Service.
* **Quy tắc**:
  1. Sau khi đã gửi một thông báo Caregiver Alert cho một trường hợp cụ thể, hệ thống rơi vào trạng thái "Chờ xử lý (Cooldown)" trong vòng **4 giờ**.
  2. Trong 4 giờ này, nếu người bệnh tiếp tục bỏ lỡ liều khác, hệ thống chỉ cập nhật nhật ký mà không gửi thêm thông báo đẩy mới, trừ khi có người chăm sóc bấm mở ứng dụng để xem chi tiết.

---

## 9. Phân hệ Trợ lý AI Hướng dẫn Thuốc (Domain: AI Assistant)

### BR-AI-001: Cấp quyền Tạm thời theo Phiên 24 Giờ (AI Session Consent Gate)
* **Mục đích**: Bảo vệ bí mật thông tin y tế cá nhân, ngăn chặn AI truy cập dữ liệu khi chưa được phép.
* **Actor áp dụng**: User (Patient).
* **Quy tắc**:
  1. Khi người dùng bắt đầu một phiên hỏi đáp mới với Trợ lý AI yêu cầu tra cứu dựa trên tủ thuốc/đơn thuốc của bản thân:
  2. Hệ thống hiển thị Bottom Sheet yêu cầu người dùng xác nhận các danh mục dữ liệu cho phép AI đọc: `[ ] Danh mục Tủ thuốc`, `[ ] Danh sách Đơn thuốc hiện tại`. Mặc định các checkbox là **TẮT** (Privacy by Default).
  3. Quyền truy cập chỉ có giá trị hiệu lực tối đa trong vòng **24 giờ** (`ExpiresAt = CreatedAt + 24h`).
  4. Khi hết 24 giờ, ngữ cảnh dữ liệu bị xóa khỏi phiên chat AI và hệ thống yêu cầu cấp quyền lại nếu muốn tiếp tục phân tích.

---

### BR-AI-002: Rào chắn An toàn Y tế & Tuyên bố Miễn trừ (AI Medical Safety Guardrails)
* **Mục đích**: Ngăn ngừa rủi ro người dùng hiểu nhầm AI là bác sĩ điều trị và tự ý thay đổi liều lượng thuốc.
* **Actor áp dụng**: AI Response Generator, Backend Service.
* **Quy tắc an toàn bắt buộc**:
  1. **Tuyên bố miễn trừ trách nhiệm (Mandatory Disclaimer)**: Mọi câu trả lời của Trợ lý AI đều bắt buộc kèm dòng lưu ý chân trang: *"Thông tin do AI cung cấp chỉ mang tính chất tham khảo từ tài liệu Dược chính thống, không thay thế chỉ định và chẩn đoán của Bác sĩ chuyên khoa"*.
  2. **Cấm chẩn đoán & Kê đơn**: Nếu người dùng hỏi các câu hỏi yêu cầu chẩn đoán bệnh lý (VD: *"Tôi bị đau ngực khó thở là bệnh gì, nên uống thuốc gì?"*), AI bắt buộc phải từ chối đưa ra kết luận bệnh và hướng dẫn người dùng: *"Triệu chứng của bạn cần được thăm khám trực tiếp tại cơ sở y tế. Vui lòng đến bệnh viện hoặc liên hệ bác sĩ chuyên khoa ngay"*.
  3. **Không khuyến cáo đổi liều**: AI không được phép hướng dẫn người dùng tăng hoặc giảm liều thuốc đã được bác sĩ kê trong đơn.

---

## 10. Phân hệ Bác sĩ & Tư vấn Chuyên môn (Domain: Doctor Consultation)

### BR-DOC-001: Kênh Bắt đầu Trò chuyện & Chia sẻ Thẻ Đơn thuốc (Consultation Channel)
* **Mục đích**: Bảo vệ bác sĩ khỏi bị quấy rối và bảo vệ bệnh nhân khỏi bị lộ dữ liệu nhạy cảm.
* **Actor áp dụng**: User, Verified Doctor.
* **Quy tắc**:
  1. **Khởi tạo từ Bệnh nhân**: Bệnh nhân nhấn "Nhắn tin tư vấn" từ câu trả lời của Bác sĩ trên Diễn đàn $\rightarrow$ Cuộc hội thoại được tạo ở trạng thái `active`.
  2. **Khởi tạo từ Bác sĩ**: Bác sĩ tìm kiếm bệnh nhân và gửi tin nhắn đầu tiên $\rightarrow$ Cuộc trò chuyện ở trạng thái `pending` (Yêu cầu tin nhắn). Bác sĩ chỉ được nhắn tiếp khi Bệnh nhân bấm "Chấp nhận".
  3. **Chia sẻ dữ liệu qua Thẻ**: Bác sĩ **KHÔNG THỂ** tự động xem hồ sơ của bệnh nhân. Bệnh nhân chỉ chia sẻ thông tin bằng cách bấm nút đính kèm **Thẻ Đơn thuốc (Medical Card)** cụ thể vào khung chat. Bác sĩ chỉ có quyền xem nội dung hiển thị trên thẻ đó trong phạm vi phòng chat.

---

### BR-DOC-002: Kiểm soát Huy hiệu Bác sĩ Chuyên khoa (Doctor Verification Badge)
* **Mục đích**: Đảm bảo chỉ những chuyên gia y tế có chứng chỉ hợp lệ mới được cấp quyền phát ngôn chuyên môn.
* **Actor áp dụng**: System Admin, Doctor.
* **Quy tắc**:
  1. **Huy hiệu Bác sĩ Chuyên khoa (Tích xanh)** chỉ xuất hiện bên cạnh tên tác giả khi tài khoản Bác sĩ có `DOCTOR_VERIFICATION.Status = 'verified'`.
  2. Nếu tài khoản Bác sĩ bị chuyển sang `suspended` hoặc `rejected`: Hệ thống lập tức gỡ bỏ toàn bộ Huy hiệu trên các bài viết cũ và khóa quyền đăng bài/bình luận mới trên Diễn đàn.
