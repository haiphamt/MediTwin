# ĐẶC TẢ USE CASE HỆ THỐNG (USE CASE SPECIFICATIONS - MEDITWIN)

Tài liệu này đặc tả chi tiết toàn bộ các trường hợp sử dụng (Use Cases) của hệ sinh thái **MediTwin - Nền tảng Quản lý Thuốc và Chăm sóc Sức khỏe Thông minh**, phục vụ phát triển phần mềm và nghiệm thu chức năng.

---

## BẢNG MỤC LỤC DANH MỤC USE CASE (UC01 - UC23)

* **Phân hệ 1: Quản lý Thuốc và Tủ thuốc**
  - `UC01`: Quản lý Tủ thuốc cá nhân và gia đình
  - `UC02`: Thêm thuốc mới vào tủ thuốc
  - `UC03`: Cập nhật thông tin và số lượng tồn kho thuốc
  - `UC04`: Xóa thuốc khỏi tủ thuốc
* **Phân hệ 2: Quản lý Đơn thuốc và Số hóa OCR**
  - `UC05`: Quản lý danh sách Đơn thuốc
  - `UC06`: Số hóa Đơn thuốc bằng quét ảnh OCR
  - `UC07`: Tạo Đơn thuốc thủ công
  - `UC08`: Chỉnh sửa và Lưu trữ Đơn thuốc
* **Phân hệ 3: Lịch trình và Thông báo Nhắc nhở Uống thuốc**
  - `UC09`: Quản lý danh sách Lịch trình dùng thuốc
  - `UC10`: Thiết lập Lịch trình uống thuốc mới
  - `UC11`: Điều chỉnh hoặc tạm ngưng Lịch trình uống thuốc
  - `UC12`: Tiếp nhận Thông báo nhắc nhở uống thuốc
* **Phân hệ 4: Nhật ký Xác nhận Uống thuốc và Tuân thủ Điều trị**
  - `UC13`: Xác nhận Uống thuốc
  - `UC14`: Điều chỉnh tồn kho thủ công khi quên bấm xác nhận cữ
  - `UC15`: Xem Thống kê Tuân thủ điều trị và Chuỗi ngày Adherence Streak
* **Phân hệ 5: Quản lý Gia đình và Chăm sóc Người phụ thuộc**
  - `UC16`: Khởi tạo Nhóm Gia đình và Mời thành viên
  - `UC17`: Kết nối Chăm sóc và Quản lý Lịch thuốc Người phụ thuộc
  - `UC18`: Tiếp nhận Cảnh báo khẩn cấp khi người thân quên thuốc
* **Phân hệ 6: Trợ lý Sức khỏe AI và Tư vấn Bác sĩ**
  - `UC19`: Tra cứu Hướng dẫn sử dụng thuốc với Trợ lý AI
  - `UC20`: Tư vấn 1-1 với Bác sĩ và Chia sẻ Thẻ Đơn thuốc
  - `UC21`: Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ xác thực
* **Phân hệ 7: Quản trị Hệ thống (Admin Web)**
  - `UC22`: Xét duyệt Chứng chỉ Hành nghề Bác sĩ
  - `UC23`: Khóa và Mở khóa Tài khoản Người dùng

---

## 3.1. PHÂN HỆ QUẢN LÝ THUỐC VÀ TỦ THUỐC

### 3.1.1. Quản lý Tủ thuốc
**Bảng 3.1: Đặc tả Use - case Quản lý Tủ thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC01 |
| **Tên Use - case** | Quản lý Tủ thuốc |
| **Tác nhân** | Bệnh nhân, Thành viên gia đình, Quản lý gia đình, Người chăm sóc |
| **Mô tả** | Cho phép người dùng theo dõi toàn diện danh mục thuốc, số lượng tồn kho hiện có, lọc theo hạn sử dụng và điều hướng các thao tác trên tủ thuốc cá nhân hoặc gia đình. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập thành công vào ứng dụng.<br>- Người dùng đang ở màn hình Tủ thuốc. |
| **Hậu điều kiện** | - Danh sách thuốc được hiển thị đầy đủ, chính xác kèm các nhãn cảnh báo hết thuốc hoặc gần hết hạn. |
| **Luồng sự kiện chính** | 1. Người dùng chọn mục "Tủ thuốc" trên thanh điều hướng chính.<br>2. Hệ thống hiển thị danh sách các thẻ thuốc kèm lựa chọn phạm vi "Tủ thuốc cá nhân" hoặc "Tủ thuốc gia đình".<br>3. Người dùng chọn phạm vi tủ thuốc cần theo dõi.<br>4. Hệ thống tải và hiển thị danh mục thuốc tương ứng kèm số lượng tồn kho, đơn vị tính và hạn sử dụng.<br>5. Người dùng xác định hành động muốn thực hiện:<br>- Nếu chọn "Thêm thuốc", hệ thống thực hiện UC02: Thêm thuốc mới vào tủ thuốc.<br>- Nếu chọn điều chỉnh số lượng tồn kho, hệ thống thực hiện UC03: Cập nhật thông tin và số lượng tồn kho thuốc.<br>- Nếu chọn "Xóa thuốc", hệ thống thực hiện UC04: Xóa thuốc khỏi tủ thuốc.<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 3a. Người dùng nhập từ khóa tìm kiếm hoặc lọc theo trạng thái (Còn thuốc, Hết thuốc, Sắp hết hạn), hệ thống lọc và hiển thị danh sách phù hợp. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình tủ thuốc. Use Case dừng lại. |

---

### 3.1.2. Thêm thuốc mới vào tủ thuốc
**Bảng 3.2: Đặc tả Use - case Thêm thuốc mới vào tủ thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC02 |
| **Tên Use - case** | Thêm thuốc mới vào tủ thuốc |
| **Tác nhân** | Bệnh nhân, Thành viên gia đình, Quản lý gia đình, Người chăm sóc |
| **Mô tả** | Cho phép người dùng bổ sung một loại thuốc mới vào tủ thuốc cá nhân hoặc gia đình thông qua tìm kiếm từ danh mục thuốc chuẩn hoặc tự nhập ngoài danh mục. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống và đang ở giao diện Tủ thuốc. |
| **Hậu điều kiện** | - Bản ghi thuốc mới được lưu thành công vào cơ sở dữ liệu và hiển thị ngay trên danh sách tủ thuốc. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút "+ Thêm thuốc" tại màn hình Tủ thuốc.<br>2. Hệ thống hiển thị biểu mẫu thêm thuốc kèm ô tìm kiếm tên thuốc.<br>3. Người dùng nhập tên thuốc cần tìm kiếm.<br>4. Hệ thống gợi ý danh sách các thuốc tương ứng từ cơ sở dữ liệu danh mục thuốc chuẩn.<br>5. Người dùng chọn loại thuốc phù hợp từ danh sách gợi ý.<br>6. Hệ thống tự động điền các thông tin chuẩn: Tên thuốc, Hoạt chất, Hàm lượng, Đơn vị tính.<br>7. Người dùng nhập số lượng tồn kho ban đầu, hạn sử dụng, hướng dẫn sử dụng và vị trí lưu trữ trong nhà.<br>8. Người dùng nhấn nút "Lưu thuốc".<br>9. Hệ thống kiểm tra tính hợp lệ của dữ liệu, kiểm tra trùng lặp và lưu bản ghi vào cơ sở dữ liệu.<br>10. Hệ thống hiển thị thông báo "Thêm thuốc vào tủ thành công" và quay lại danh sách Tủ thuốc.<br>11. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 4a. Nếu không tìm thấy thuốc trong danh mục chuẩn, người dùng chọn "Thêm thuốc ngoài danh mục", hệ thống mở form cho phép người dùng tự điền đầy đủ tên thuốc, hoạt chất và đánh dấu thuốc tự nhập. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 9a. Nếu thông tin bắt buộc bị bỏ trống hoặc số lượng nhỏ hơn 0, hệ thống báo lỗi và yêu cầu người dùng sửa lại tại bước 7.<br>- Người dùng nhấn nút "Hủy", hệ thống đóng biểu mẫu và dừng Use Case. |

---

### 3.1.3. Cập nhật thông tin và số lượng tồn kho thuốc
**Bảng 3.3: Đặc tả Use - case Cập nhật thông tin và số lượng tồn kho thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC03 |
| **Tên Use - case** | Cập nhật thông tin và số lượng tồn kho thuốc |
| **Tác nhân** | Bệnh nhân, Thành viên gia đình, Người chăm sóc |
| **Mô tả** | Cho phép người dùng điều chỉnh nhanh số lượng viên thuốc hiện có bằng bộ tăng giảm hoặc sửa chi tiết thông tin thuốc trong tủ. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống và đang ở giao diện Tủ thuốc. |
| **Hậu điều kiện** | - Số lượng tồn kho và thông tin thuốc được cập nhật chính xác trong cơ sở dữ liệu. |
| **Luồng sự kiện chính** | 1. Người dùng tìm thẻ thuốc cần điều chỉnh trên danh sách Tủ thuốc.<br>2. Người dùng nhấn trực tiếp vào nút tăng `[+]` hoặc giảm `[-]` số lượng trên thẻ thuốc, hoặc mở màn hình Chi tiết thuốc để chỉnh sửa.<br>3. Hệ thống cập nhật số lượng tồn kho mới ngay lập tức vào cơ sở dữ liệu.<br>4. Hệ thống cập nhật hiển thị thẻ thuốc tương ứng.<br>5. Nếu số lượng tồn kho giảm về 0, hệ thống kích hoạt hiển thị nhãn cảnh báo "Hết thuốc".<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 2a. Người dùng mở hộp thoại "Nhập thêm thuốc nhanh" (Add Stock Bottom Sheet) và chọn các nút gợi ý (+5, +10, +20 viên), hệ thống tự động cộng dồn vào số lượng hiện tại. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 2b. Nếu người dùng bấm giảm khi số lượng đang bằng 0, hệ thống giữ nguyên mức 0 và hiển thị thông báo nhắc nhở.<br>- Người dùng thoát khỏi màn hình, Use Case dừng lại. |

---

### 3.1.4. Xóa thuốc khỏi tủ thuốc
**Bảng 3.4: Đặc tả Use - case Xóa thuốc khỏi tủ thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC04 |
| **Tên Use - case** | Xóa thuốc khỏi tủ thuốc |
| **Tác nhân** | Bệnh nhân, Quản lý gia đình |
| **Mô tả** | Cho phép người dùng loại bỏ một loại thuốc không còn sử dụng ra khỏi tủ thuốc cá nhân hoặc gia đình. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập và đang ở màn hình Chi tiết thuốc. |
| **Hậu điều kiện** | - Thuốc bị xóa khỏi tủ thuốc và các lịch uống liên quan được xử lý phù hợp. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút "Xóa thuốc" tại màn hình chi tiết thuốc.<br>2. Hệ thống kiểm tra xem thuốc này có đang gắn với bất kỳ lịch uống thuốc nào đang kích hoạt hay không.<br>3. Nếu có lịch uống liên quan, hệ thống hiển thị hộp thoại cảnh báo: "Thuốc này đang có lịch nhắc uống. Xóa thuốc sẽ hủy các lịch nhắc liên quan. Bạn có chắc chắn muốn xóa?".<br>4. Người dùng nhấn nút "Xác nhận xóa".<br>5. Hệ thống thực hiện xóa bản ghi thuốc và cập nhật trạng thái các lịch uống liên quan.<br>6. Hệ thống hiển thị thông báo "Xóa thuốc thành công" và quay lại danh sách Tủ thuốc.<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 4a. Người dùng nhấn nút "Hủy", hệ thống hủy thao tác xóa và đóng hộp thoại cảnh báo. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình, Use Case dừng lại. |

---

## 3.2. PHÂN HỆ QUẢN LÝ ĐƠN THUỐC VÀ SỐ HÓA OCR

### 3.2.1. Quản lý danh sách Đơn thuốc
**Bảng 3.5: Đặc tả Use - case Quản lý danh sách Đơn thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC05 |
| **Tên Use - case** | Quản lý danh sách Đơn thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng theo dõi danh sách các đơn thuốc khám bệnh đã lưu, phân loại theo đợt điều trị (đang dùng, đã hoàn thành, lưu trữ). |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống. |
| **Hậu điều kiện** | - Hiển thị danh sách các đơn thuốc kèm thông tin chẩn đoán, bác sĩ và ngày khám. |
| **Luồng sự kiện chính** | 1. Người dùng truy cập mục "Đơn thuốc" trong phân hệ Sức khỏe.<br>2. Hệ thống hiển thị danh sách các đơn thuốc đã lưu theo thứ tự ngày khám mới nhất.<br>3. Người dùng chọn xem một đơn thuốc cụ thể.<br>4. Hệ thống hiển thị chi tiết: Cơ sở khám bệnh, Bác sĩ kê đơn, Ngày khám, Chẩn đoán và danh sách các loại thuốc kèm liều lượng.<br>5. Người dùng xác định hành động:<br>- Nếu chọn quét đơn thuốc mới, hệ thống thực hiện UC06.<br>- Nếu chọn nhập đơn thuốc thủ công, hệ thống thực hiện UC07.<br>- Nếu chọn chỉnh sửa/lưu trữ đơn, hệ thống thực hiện UC08.<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 2a. Người dùng lọc danh sách đơn thuốc theo trạng thái hoặc tìm kiếm theo tên bác sĩ / cơ sở y tế. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình đơn thuốc, Use Case dừng lại. |

---

### 3.2.2. Số hóa Đơn thuốc bằng quét ảnh OCR
**Bảng 3.6: Đặc tả Use - case Số hóa Đơn thuốc bằng quét ảnh OCR**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC06 |
| **Tên Use - case** | Số hóa Đơn thuốc bằng quét ảnh OCR |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng chụp ảnh hoặc tải ảnh đơn thuốc giấy lên, hệ thống tự động nhận dạng bóc tách thông tin và hiển thị biểu mẫu để người dùng đối chiếu, chỉnh sửa trước khi lưu chính thức. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập và đang ở màn hình Đơn thuốc.<br>- Thiết bị có camera hoặc có quyền truy cập thư viện ảnh. |
| **Hậu điều kiện** | - Một đơn thuốc mới được tạo và lưu trữ đầy đủ trong cơ sở dữ liệu sau khi người dùng xác nhận. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút "Quét đơn thuốc bằng Camera" hoặc "Chọn ảnh từ thư viện".<br>2. Người dùng chụp ảnh đơn thuốc rõ nét và xác nhận gửi ảnh.<br>3. Hệ thống gửi ảnh lên dịch vụ AI OCR để nhận dạng và bóc tách cấu trúc: Tên cơ sở y tế, Bác sĩ, Chẩn đoán, Danh sách thuốc và liều dùng.<br>4. Hệ thống chuyển sang màn hình "Xác minh kết quả OCR" và điền sẵn các thông tin đã bóc tách vào biểu mẫu.<br>5. Người dùng đối chiếu thông tin với ảnh gốc, chỉnh sửa lại các trường thông tin nếu nhận dạng chưa chuẩn xác.<br>6. Người dùng nhấn nút "Xác nhận & Lưu đơn thuốc".<br>7. Hệ thống kiểm tra dữ liệu và lưu đơn thuốc vào cơ sở dữ liệu.<br>8. Hệ thống hiển thị thông báo thành công và gợi ý: "Bạn có muốn tạo lịch nhắc uống thuốc cho đơn này ngay không?".<br>9. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 8a. Nếu người dùng chọn "Tạo lịch nhắc ngay", hệ thống chuyển sang UC10 (Thiết lập lịch trình uống thuốc mới) với dữ liệu thuốc đã được điền sẵn. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 3a. Nếu ảnh quá mờ hoặc không nhận dạng được chữ, hệ thống hiển thị thông báo "Không nhận dạng được nội dung đơn thuốc" và hướng dẫn người dùng chụp lại hoặc chuyển sang nhập thủ công (UC07).<br>- Người dùng hủy quét ảnh, Use Case dừng lại. |

---

### 3.2.3. Tạo Đơn thuốc thủ công
**Bảng 3.7: Đặc tả Use - case Tạo Đơn thuốc thủ công**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC07 |
| **Tên Use - case** | Tạo Đơn thuốc thủ công |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng tự nhập tay toàn bộ thông tin đơn thuốc khi không có ảnh chụp hoặc chữ viết tay trên đơn quá mờ. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập và đang ở giao diện Đơn thuốc. |
| **Hậu điều kiện** | - Đơn thuốc mới được lưu chính xác vào cơ sở dữ liệu. |
| **Luồng sự kiện chính** | 1. Người dùng chọn "+ Nhập đơn thuốc thủ công".<br>2. Hệ thống hiển thị biểu mẫu nhập thông tin đơn thuốc.<br>3. Người dùng nhập thông tin chung: Cơ sở khám bệnh, Bác sĩ điều trị, Ngày khám, Chẩn đoán.<br>4. Người dùng bấm "+ Thêm thuốc vào đơn", chọn thuốc từ danh mục hoặc nhập tên thuốc, số lượng, liều dùng mỗi lần và cách dùng.<br>5. Người dùng rà soát lại toàn bộ danh sách thuốc trong đơn và nhấn nút "Lưu đơn thuốc".<br>6. Hệ thống kiểm tra tính hợp lệ của dữ liệu (phải có ít nhất 1 loại thuốc).<br>7. Hệ thống lưu bản ghi đơn thuốc vào cơ sở dữ liệu và hiển thị thông báo thành công.<br>8. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | Không có. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 6a. Nếu chưa có loại thuốc nào trong đơn hoặc thiếu ngày khám, hệ thống báo lỗi yêu cầu hoàn thiện biểu mẫu.<br>- Người dùng nhấn "Hủy", Use Case dừng lại. |

---

### 3.2.4. Chỉnh sửa và Lưu trữ Đơn thuốc
**Bảng 3.8: Đặc tả Use - case Chỉnh sửa và Lưu trữ Đơn thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC08 |
| **Tên Use - case** | Chỉnh sửa và Lưu trữ Đơn thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng cập nhật thông tin đơn thuốc cũ hoặc chuyển trạng thái đơn sang lưu trữ khi đã kết thúc đợt điều trị. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập và đang xem chi tiết một đơn thuốc. |
| **Hậu điều kiện** | - Các thay đổi được cập nhật vào cơ sở dữ liệu. |
| **Luồng sự kiện chính** | 1. Người dùng mở chi tiết đơn thuốc và nhấn nút "Chỉnh sửa".<br>2. Hệ thống hiển thị biểu mẫu với toàn bộ thông tin hiện tại của đơn thuốc.<br>3. Người dùng thực hiện điều chỉnh thông tin cần thiết.<br>4. Người dùng nhấn nút "Lưu thay đổi".<br>5. Hệ thống kiểm tra tính hợp lệ và ghi nhận cập nhật vào cơ sở dữ liệu.<br>6. Hệ thống hiển thị thông báo "Cập nhật đơn thuốc thành công".<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 1a. Người dùng chọn "Lưu trữ đơn thuốc", hệ thống chuyển trạng thái đơn sang `archived` và ẩn khỏi danh sách điều trị hiện tại. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình chỉnh sửa, Use Case dừng lại. |

---

## 3.3. PHÂN HỆ LỊCH TRÌNH VÀ THÔNG BÁO NHẮC NHỞ UỐNG THUỐC

### 3.3.1. Quản lý danh sách Lịch trình dùng thuốc
**Bảng 3.9: Đặc tả Use - case Quản lý danh sách Lịch trình dùng thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC09 |
| **Tên Use - case** | Quản lý danh sách Lịch trình dùng thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng theo dõi toàn bộ các phác đồ và kế hoạch uống thuốc đang kích hoạt, tạm ngưng hoặc đã kết thúc. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống. |
| **Hậu điều kiện** | - Hiển thị danh sách lịch trình uống thuốc theo từng loại thuốc và khung giờ. |
| **Luồng sự kiện chính** | 1. Người dùng chọn mục "Lịch uống" trên ứng dụng.<br>2. Hệ thống hiển thị danh sách các lịch trình đang kích hoạt kèm thông tin: Tên thuốc, Liều lượng mỗi lần, Khung giờ uống trong ngày, Tần suất và Thời hạn kết thúc.<br>3. Người dùng xác định hành động:<br>- Nếu chọn tạo lịch mới, hệ thống thực hiện UC10.<br>- Nếu chọn sửa hoặc tạm ngưng lịch, hệ thống thực hiện UC11.<br>4. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | Không có. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình, Use Case dừng lại. |

---

### 3.3.2. Thiết lập Lịch trình uống thuốc mới
**Bảng 3.10: Đặc tả Use - case Thiết lập Lịch trình uống thuốc mới**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC10 |
| **Tên Use - case** | Thiết lập Lịch trình uống thuốc mới |
| **Tác nhân** | Bệnh nhân, Người chăm sóc (thiết lập cho Người phụ thuộc) |
| **Mô tả** | Cho phép người dùng tạo kế hoạch uống thuốc định kỳ cho bản thân hoặc cho người phụ thuộc, cấu hình tần suất và các khung giờ nhắc nhở. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống.<br>- Đã có thuốc trong Tủ thuốc hoặc trong Đơn thuốc. |
| **Hậu điều kiện** | - Lịch trình mới được lưu vào cơ sở dữ liệu và tự động đăng ký báo thức cục bộ trên thiết bị. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút "+ Tạo lịch uống thuốc".<br>2. Hệ thống hiển thị biểu mẫu thiết lập lịch trình.<br>3. Người dùng chọn đối tượng áp dụng (Bản thân hoặc Người phụ thuộc trong gia đình).<br>4. Người dùng chọn loại thuốc từ Tủ thuốc hoặc Đơn thuốc.<br>5. Người dùng chọn tần suất uống (Hàng ngày, Cách ngày, Các ngày cụ thể trong tuần).<br>6. Người dùng chọn số cữ uống trong ngày và cấu hình giờ cụ thể cho từng cữ (Sáng, Trưa, Chiều, Tối).<br>7. Người dùng chọn thời điểm uống gắn với bữa ăn (Trước ăn, Sau ăn, Trong khi ăn).<br>8. Người dùng nhấn nút "Hoàn tất & Kích hoạt".<br>9. Hệ thống kiểm tra khoảng cách an toàn giữa các cữ uống (tối thiểu 4 giờ).<br>10. Hệ thống lưu lịch trình vào cơ sở dữ liệu và tự động đăng ký lịch báo thức chuẩn xác trên thiết bị cho 7 ngày tiếp theo.<br>11. Hệ thống hiển thị thông báo "Tạo lịch uống thuốc thành công".<br>12. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 9a. Nếu khoảng cách giữa 2 cữ uống nhỏ hơn 4 giờ, hệ thống hiển thị hộp thoại cảnh báo: "Khoảng cách giữa hai cữ uống đang dưới 4 giờ. Bạn có chắc chắn muốn giữ cấu hình này không?". Người dùng bấm xác nhận để tiếp tục. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 8a. Nếu chưa chọn thuốc hoặc chưa chọn giờ uống, hệ thống báo lỗi yêu cầu điền đủ thông tin.<br>- Người dùng nhấn "Hủy", Use Case dừng lại. |

---

### 3.3.3. Điều chỉnh hoặc tạm ngưng Lịch trình uống thuốc
**Bảng 3.11: Đặc tả Use - case Điều chỉnh hoặc tạm ngưng Lịch trình uống thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC11 |
| **Tên Use - case** | Điều chỉnh hoặc tạm ngưng Lịch trình uống thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng thay đổi giờ uống, liều lượng hoặc tạm dừng lịch nhắc nhở khi có chỉ định tạm ngưng từ bác sĩ. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập và đang xem chi tiết một lịch trình. |
| **Hậu điều kiện** | - Thông tin lịch trình được cập nhật và hệ thống tái thiết lập lịch báo thức tương ứng trên thiết bị. |
| **Luồng sự kiện chính** | 1. Người dùng chọn một lịch trình đang chạy và nhấn "Chỉnh sửa" hoặc "Tạm ngưng".<br>2. Nếu chọn chỉnh sửa: Người dùng thay đổi giờ uống, liều lượng hoặc ngày kết thúc và nhấn "Lưu thay đổi".<br>3. Hệ thống cập nhật cơ sở dữ liệu và hủy báo thức cũ, đăng ký lại báo thức mới trên máy.<br>4. Nếu chọn tạm ngưng: Hệ thống chuyển trạng thái lịch sang `paused` và hủy toàn bộ báo thức cục bộ đã lên lịch.<br>5. Hệ thống hiển thị thông báo thành công.<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 4a. Người dùng nhấn "Tiếp tục lịch uống" trên lịch đang tạm ngưng, hệ thống kích hoạt lại trạng thái `active` và tự động đăng ký lại báo thức trên thiết bị. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình, Use Case dừng lại. |

---

### 3.3.4. Tiếp nhận Thông báo nhắc nhở uống thuốc
**Bảng 3.12: Đặc tả Use - case Tiếp nhận Thông báo nhắc nhở uống thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC12 |
| **Tên Use - case** | Tiếp nhận Thông báo nhắc nhở uống thuốc |
| **Tác nhân** | Dịch vụ Thông báo thiết bị, Bệnh nhân, Người chăm sóc |
| **Mô tả** | Hệ thống tự động phát chuông và hiển thị thông báo nhắc nhở đúng giờ trên màn hình điện thoại ngay cả khi thiết bị đang ngoại tuyến (không có mạng). |
| **Tiền điều kiện** | - Đã có lịch trình uống thuốc được kích hoạt trên thiết bị. |
| **Hậu điều kiện** | - Phản hồi của người dùng được ghi nhận vào nhật ký uống thuốc. |
| **Luồng sự kiện chính** | 1. Đến đúng thời gian cữ thuốc đã định, thiết bị phát chuông báo và hiển thị thông báo toàn màn hình kèm tên thuốc, hình ảnh (nếu có), liều lượng và ghi chú trước/sau ăn.<br>2. Người dùng nhấn nút "Đã uống": Hệ thống thực hiện UC13 (Xác nhận uống thuốc), ghi nhận trạng thái `Taken` và tự động trừ tồn kho trong tủ.<br>3. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 2a. Nếu người dùng chưa bấm xác nhận trong vòng 20 phút kể từ giờ hẹn, hệ thống tự động phát lại chuông/thông báo nhắc nhở (tối đa không quá 3 lần).<br>2b. Sau 23:59 cùng ngày mà cữ thuốc vẫn chưa được bấm uống, hệ thống tự động chuyển trạng thái cữ sang "Bỏ lỡ" (Missed).<br>2c. Nếu người bệnh bỏ lỡ 2 cữ liên tiếp, hệ thống kích hoạt kiểm tra điều kiện phát cảnh báo khẩn cấp đến Người chăm sóc (UC18). |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Thiết bị tắt nguồn hoặc hết pin, thông báo sẽ hiển thị ngay khi thiết bị khởi động lại. |

---

## 3.4. PHÂN HỆ NHẬT KÝ XÁC NHẬN UỐNG THUỐC VÀ TUÂN THỦ ĐIỀU TRỊ

### 3.4.1. Xác nhận Uống thuốc
**Bảng 3.13: Đặc tả Use - case Xác nhận Uống thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC13 |
| **Tên Use - case** | Xác nhận Uống thuốc |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng bấm xác nhận đã uống cữ thuốc trực tiếp trên màn hình Trang chủ Today View hoặc từ thông báo nhắc nhở. |
| **Tiền điều kiện** | - Người dùng đang ở màn hình Trang chủ hoặc đang mở thông báo cữ thuốc. |
| **Hậu điều kiện** | - Nhật ký uống thuốc được ghi nhận, số lượng thuốc trong tủ được trừ tự động và chuỗi tuân thủ (Streak) được cập nhật. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút "Đã uống" trên thẻ cữ thuốc tương ứng.<br>2. Hệ thống ghi nhận trạng thái cữ thuốc là "Đã uống" (`Taken`).<br>3. Hệ thống tự động trừ số lượng thuốc tương ứng trong tủ thuốc.<br>4. Hệ thống lưu bản ghi nhật ký uống thuốc vào cơ sở dữ liệu cục bộ và đẩy vào hàng đợi đồng bộ.<br>5. Hệ thống tính toán và cập nhật Chuỗi ngày tuân thủ (Streak) của người dùng.<br>6. Thẻ cữ thuốc chuyển sang trạng thái đã hoàn thành (màu xanh lá).<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | Không có. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 3a. Nếu số lượng thuốc trong tủ còn 0, hệ thống vẫn ghi nhận cữ uống thành công và hiển thị cảnh báo hết thuốc để nhắc người dùng mua bổ sung. |

---

### 3.4.2. Điều chỉnh tồn kho thủ công khi quên bấm xác nhận cữ
**Bảng 3.14: Đặc tả Use - case Điều chỉnh tồn kho thủ công khi quên bấm xác nhận cữ**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC14 |
| **Tên Use - case** | Điều chỉnh tồn kho thủ công khi quên bấm xác nhận cữ |
| **Tác nhân** | Bệnh nhân, Người chăm sóc |
| **Mô tả** | Cho phép người dùng chủ động điều chỉnh giảm số lượng thuốc trong tủ bằng bộ đếm tồn kho nhanh trên thẻ thuốc khi đã uống thuốc thực tế nhưng quên bấm xác nhận trên ứng dụng trước khi cữ thuốc bị chuyển sang Bỏ lỡ (Missed). Hệ thống không hỗ trợ tính năng uống bù để đảm bảo tính khách quan của dữ liệu tuân thủ. |
| **Tiền điều kiện** | - Có cữ thuốc đã bị đánh dấu Bỏ lỡ (Missed) do quá thời hạn xác nhận 120 phút. |
| **Hậu điều kiện** | - Số lượng tồn kho thuốc trong tủ được trừ giảm khớp với số liều thực tế đã uống mà không làm sai lệch trạng thái lịch sử cữ Missed. |
| **Luồng sự kiện chính** | 1. Người dùng mở danh mục Tủ thuốc.<br>2. Người dùng tìm đến thẻ thuốc tương ứng với cữ thuốc đã uống trong thực tế.<br>3. Người dùng nhấn nút giảm `[-]` trên bộ đếm nhanh (Stock Stepper) trực tiếp trên thẻ thuốc tương ứng với số lượng liều đã uống.<br>4. Hệ thống cập nhật giảm số lượng tồn kho tức thì trong SQLite cục bộ.<br>5. Thẻ thuốc cập nhật số lượng mới ngay lập tức.<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | Không có. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 3a. Nếu số lượng tồn kho giảm xuống dưới ngưỡng cảnh báo (dưới 2 ngày uống hoặc dưới 3 đơn vị liều), hệ thống hiển thị biểu tượng cảnh báo tồn kho thấp. |

---

### 3.4.3. Xem Thống kê Tuân thủ điều trị và Chuỗi ngày Streak
**Bảng 3.15: Đặc tả Use - case Xem Thống kê Tuân thủ điều trị và Chuỗi ngày Streak**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC15 |
| **Tên Use - case** | Xem Thống kê Tuân thủ điều trị và Chuỗi ngày Streak |
| **Tác nhân** | Bệnh nhân, Quản lý gia đình, Người chăm sóc |
| **Mô tả** | Cho phép người dùng xem báo cáo tỷ lệ tuân thủ điều trị theo tuần, tháng và theo dõi chuỗi ngày liên tục uống thuốc đúng giờ. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống. |
| **Hậu điều kiện** | - Hiển thị báo cáo biểu đồ trực quan về tỷ lệ tuân thủ và phân bổ trạng thái các cữ thuốc. |
| **Luồng sự kiện chính** | 1. Người dùng chọn mục "Báo cáo" hoặc xem thẻ tóm tắt trên Trang chủ.<br>2. Hệ thống tổng hợp dữ liệu nhật ký uống thuốc trong kỳ và tính toán:<br>- Tỷ lệ tuân thủ điều trị: `Số cữ Đã uống / Tổng số cữ lên lịch * 100%`.<br>- Chuỗi ngày uống đúng giờ hiện tại (Current Streak) và Kỷ lục chuỗi dài nhất (Longest Streak).<br>- Biểu đồ phân bổ tỷ lệ: Đã uống (Taken) và Bỏ lỡ (Missed).<br>3. Hệ thống hiển thị biểu đồ và các chỉ số thống kê trực quan cho người dùng.<br>4. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 2a. Người dùng có thể chuyển đổi mốc thời gian xem báo cáo: 7 ngày qua, 30 ngày qua hoặc theo từng tháng. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người dùng thoát khỏi màn hình báo cáo, Use Case dừng lại. |

---

## 3.5. PHÂN HỆ QUẢN LÝ GIA ĐÌNH VÀ CHĂM SÓC NGƯỜI PHỤ THUỘC

### 3.5.1. Khởi tạo Nhóm Gia đình và Mời thành viên
**Bảng 3.16: Đặc tả Use - case Khởi tạo Nhóm Gia đình và Mời thành viên**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC16 |
| **Tên Use - case** | Khởi tạo Nhóm Gia đình và Mời thành viên |
| **Tác nhân** | Người dùng, Quản lý gia đình, Người được mời |
| **Mô tả** | Cho phép người dùng tạo nhóm gia đình mới, tạo tủ thuốc dùng chung và gửi mã mời thành viên tham gia nhóm. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống. |
| **Hậu điều kiện** | - Nhóm gia đình và tủ thuốc chung được khởi tạo thành công; thành viên được thêm vào nhóm khi chấp nhận lời mời. |
| **Luồng sự kiện chính** | 1. Người dùng chọn "Tạo nhóm Gia đình mới" tại phân hệ Gia đình.<br>2. Hệ thống hiển thị biểu mẫu nhập tên nhóm gia đình.<br>3. Người dùng nhập tên nhóm và bấm "Tạo nhóm".<br>4. Hệ thống khởi tạo nhóm, gán người dùng quyền "Quản lý gia đình" (Family Manager) và tự động tạo Tủ thuốc gia đình liên kết.<br>5. Quản lý gia đình nhấn nút "+ Mời thành viên", nhập số điện thoại/email hoặc sinh mã mời 6 ký tự.<br>6. Hệ thống tạo lời mời có thời hạn hiệu lực 7 ngày.<br>7. Người được mời nhận mã, nhập mã xác nhận tham gia nhóm trên ứng dụng của họ.<br>8. Hệ thống cập nhật người được mời thành "Thành viên gia đình" (Family Member) và mở quyền truy cập tủ thuốc chung.<br>9. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 5a. Quản lý gia đình có thể chia sẻ đường link mời trực tiếp qua Zalo, tin nhắn hoặc ứng dụng liên lạc. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 7a. Nếu mã mời đã quá 7 ngày hoặc bị nhập sai, hệ thống báo lỗi "Mã mời không hợp lệ hoặc đã hết hạn". |

---

### 3.5.2. Kết nối Chăm sóc và Quản lý Lịch thuốc Người phụ thuộc
**Bảng 3.17: Đặc tả Use - case Kết nối Chăm sóc và Quản lý Lịch thuốc Người phụ thuộc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC17 |
| **Tên Use - case** | Kết nối Chăm sóc và Quản lý Lịch thuốc Người phụ thuộc |
| **Tác nhân** | Người chăm sóc, Bệnh nhân / Người dùng (hoặc Người đại diện) |
| **Mô tả** | Cho phép người dùng gửi yêu cầu kết nối chăm sóc tới một cá nhân hoặc người phụ thuộc. Khi được người nhận (hoặc người đại diện) chấp thuận, Người chăm sóc được cấp các quyền tương ứng để theo dõi lịch uống thuốc, cấu hình bật/tắt nhận thông báo lịch nhắc riêng cho từng người phụ thuộc, nhận cảnh báo và xác nhận uống thuốc thay. Quản lý gia đình không có quyền tự ý chỉ định liên kết này. |
| **Tiền điều kiện** | - Người chăm sóc và người cần chăm sóc đều có tài khoản hoặc hồ sơ liên kết trong hệ sinh thái. |
| **Hậu điều kiện** | - Mối quan hệ chăm sóc được kích hoạt hợp lệ (`can_manage = true`) sau khi có sự đồng thuận từ phía người nhận. |
| **Luồng sự kiện chính** | 1. Người chăm sóc mở chức năng "Kết nối Chăm sóc" và gửi lời mời/yêu cầu đến tài khoản người dùng hoặc người phụ thuộc cần chăm sóc.<br>2. Hệ thống tạo bản ghi yêu cầu ở trạng thái `pending` và gửi thông báo yêu cầu đến tài khoản người nhận.<br>3. Người dùng (hoặc người đại diện người phụ thuộc) mở thông báo và nhấn "Chấp nhận" (Accept).<br>4. Hệ thống kích hoạt trạng thái liên kết chăm sóc thành công.<br>5. Người chăm sóc có thể chuyển đổi ngữ cảnh tài khoản sang người được chăm sóc để: theo dõi phác đồ điều trị, quét đơn thuốc, tạo lịch nhắc, cấu hình bật/tắt nhận thông báo lịch nhắc cữ thuốc của riêng người phụ thuộc này và bấm xác nhận uống thuốc thay.<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 3a. Nếu người nhận nhấn "Từ chối" (Decline), yêu cầu bị hủy bỏ và Người chăm sóc không có quyền truy cập dữ liệu hay thao tác thay. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 1a. Nếu nhập sai thông tin người nhận hoặc đã có yêu cầu đang chờ duyệt, hệ thống thông báo trạng thái tương ứng. |

---

### 3.5.3. Tiếp nhận Cảnh báo khẩn cấp & Nhắc lịch người phụ thuộc
**Bảng 3.18: Đặc tả Use - case Tiếp nhận Cảnh báo khẩn cấp & Nhắc lịch người phụ thuộc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC18 |
| **Tên Use - case** | Tiếp nhận Cảnh báo khẩn cấp & Nhắc lịch người phụ thuộc |
| **Tác nhân** | Dịch vụ Cảnh báo hệ thống, Dịch vụ Thông báo thiết bị, Người chăm sóc |
| **Mô tả** | Gửi thông báo nhắc cữ thuốc định kỳ của Người phụ thuộc đến điện thoại Người chăm sóc khi được bật cấu hình riêng; đồng thời tự động phát hiện và gửi thông báo đẩy khẩn cấp khi người phụ thuộc bỏ lỡ 2 cữ thuốc liên tiếp. |
| **Tiền điều kiện** | - Người chăm sóc đã kết nối hợp lệ với Người phụ thuộc (`can_manage = true`).<br>- Đối với thông báo nhắc lịch định kỳ: Người chăm sóc đã BẬT tùy chọn nhận lịch nhắc riêng cho Người phụ thuộc này.<br>- Đối với cảnh báo khẩn cấp: Đã xảy ra tình trạng bỏ lỡ 2 cữ thuốc liên tiếp. |
| **Hậu điều kiện** | - Người chăm sóc nhận được thông báo nhắc cữ thuốc hoặc cảnh báo khẩn cấp kèm nút tương tác trực tiếp. |
| **Luồng sự kiện chính** | **A. Tiếp nhận Thông báo nhắc lịch cữ thuốc của Người phụ thuộc**:<br>1. Đến đúng giờ hẹn cữ thuốc của Người phụ thuộc, hệ thống kiểm tra thấy Người chăm sóc đang BẬT nhận thông báo cho người phụ thuộc này.<br>2. Hệ thống gửi thông báo đẩy nhắc nhở đến thiết bị Người chăm sóc: *"Đến cữ uống thuốc của [Tên người phụ thuộc]: [Tên thuốc], [Liều lượng]"*.<br>3. Người chăm sóc nhấn vào thông báo để xem chi tiết hoặc bấm xác nhận uống thuốc thay.<br><br>**B. Tiếp nhận Cảnh báo khẩn cấp khi bỏ lỡ 2 cữ liên tiếp**:<br>1. Hệ thống Backend phát hiện người bệnh có 2 cữ thuốc liên tiếp bị rơi vào trạng thái `Missed`.<br>2. Hệ thống kiểm tra thời gian chờ chống spam (Cooldown 4 giờ).<br>3. Hệ thống gửi thông báo đẩy khẩn cấp (Push Notification) đến điện thoại của Người chăm sóc: *"CẢNH BÁO: [Tên người thân] đã bỏ lỡ 2 cữ thuốc liên tiếp. Vui lòng liên hệ kiểm tra"*.<br>4. Người chăm sóc nhấn vào thông báo.<br>5. Ứng dụng mở trực tiếp màn hình Giám sát sức khỏe gia đình, hiển thị chi tiết 2 cữ thuốc bị bỏ lỡ kèm nút "Gọi điện ngay cho người thân".<br>6. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 1a (Nhánh A). Nếu Người chăm sóc TẮT tùy chọn nhận lịch nhắc của người phụ thuộc này, hệ thống bỏ qua không gửi thông báo cữ định kỳ nhưng cơ chế cảnh báo khẩn cấp 2 cữ liên tiếp vẫn hoạt động.<br>2a (Nhánh B). Nếu cảnh báo tương tự đã được gửi trong vòng 4 giờ trước đó, hệ thống tạm hoãn phát cảnh báo mới để tránh làm phiền người chăm sóc. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Người chăm sóc không có kết nối mạng, thông báo sẽ hiển thị ngay khi thiết bị kết nối lại Internet. |

---

## 3.6. PHÂN HỆ TRỢ LÝ SỨC KHỎE AI VÀ TƯ VẤN BÁC SĨ

### 3.6.1. Tra cứu Hướng dẫn sử dụng thuốc với Trợ lý AI
**Bảng 3.19: Đặc tả Use - case Tra cứu Hướng dẫn sử dụng thuốc với Trợ lý AI**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC19 |
| **Tên Use - case** | Tra cứu Hướng dẫn sử dụng thuốc với Trợ lý AI |
| **Tác nhân** | Bệnh nhân |
| **Mô tả** | Cho phép người dùng hỏi đáp về cách dùng thuốc, tương tác thuốc và giải thích thuật ngữ y khoa với Trợ lý AI, đảm bảo quyền riêng tư thông qua cơ chế cấp quyền theo phiên làm việc 24 giờ. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào hệ thống. |
| **Hậu điều kiện** | - Trợ lý AI phản hồi câu hỏi dựa trên nguồn dữ liệu Dược chính thống và phạm vi dữ liệu người dùng cho phép. |
| **Luồng sự kiện chính** | 1. Người dùng chọn mục "Trợ lý AI" trên ứng dụng.<br>2. Hệ thống hiển thị hộp thoại cấp quyền riêng tư: Tích chọn cho phép AI đọc `[ ] Tủ thuốc cá nhân`, `[ ] Đơn thuốc gần nhất` (mặc định toàn bộ ở trạng thái TẮT).<br>3. Người dùng chọn phạm vi dữ liệu muốn chia sẻ và nhấn "Bắt đầu phiên hỏi đáp (24h)".<br>4. Người dùng nhập câu hỏi (ví dụ: "Thuốc này uống trước hay sau ăn?").<br>5. Trợ lý AI truy xuất thông tin từ tài liệu Dược chính thức và dữ liệu được cấp quyền để tạo câu trả lời dễ hiểu.<br>6. Câu trả lời được hiển thị kèm tuyên bố miễn trừ trách nhiệm y tế (luôn khuyến nghị tham vấn bác sĩ khi có dấu hiệu bất thường).<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 5a. Nếu người dùng hỏi câu hỏi yêu cầu chẩn đoán bệnh hoặc kê đơn thuốc, Trợ lý AI từ chối trả lời chẩn đoán và hướng dẫn người dùng liên hệ bác sĩ chuyên khoa. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 3a. Sau 24 giờ kể từ khi cấp quyền, phiên làm việc tự động hết hạn, hệ thống yêu cầu cấp quyền lại trước khi bắt đầu phiên mới. |

---

### 3.6.2. Tư vấn 1-1 với Bác sĩ và Chia sẻ Thẻ Đơn thuốc
**Bảng 3.20: Đặc tả Use - case Tư vấn 1-1 với Bác sĩ và Chia sẻ Thẻ Đơn thuốc**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC20 |
| **Tên Use - case** | Tư vấn 1-1 với Bác sĩ và Chia sẻ Thẻ Đơn thuốc |
| **Tác nhân** | Bệnh nhân, Bác sĩ đã xác thực |
| **Mô tả** | Cho phép bệnh nhân tìm kiếm bác sĩ chuyên khoa, gửi yêu cầu tư vấn và trao đổi tin nhắn trực tiếp kèm đính kèm thẻ đơn thuốc hoặc kết quả xét nghiệm vào phòng chat. |
| **Tiền điều kiện** | - Bệnh nhân và Bác sĩ đều đã đăng nhập vào hệ thống.<br>- Bác sĩ đã được Quản trị viên phê duyệt xác thực. |
| **Hậu điều kiện** | - Tin nhắn và thẻ hồ sơ y tế được gửi an toàn giữa hai bên trong phòng chat. |
| **Luồng sự kiện chính** | 1. Bệnh nhân tìm kiếm bác sĩ theo chuyên khoa và nhấn nút "Gửi yêu cầu tư vấn".<br>2. Bác sĩ nhận thông báo và nhấn "Chấp nhận yêu cầu".<br>3. Phòng chat 1-1 được kích hoạt giữa hai bên.<br>4. Bệnh nhân soạn tin nhắn và nhấn biểu tượng "[+] Đính kèm thẻ y tế", chọn Đơn thuốc hoặc Kết quả xét nghiệm cần tư vấn.<br>5. Hệ thống đóng gói thành thẻ Widget trực quan hiển thị ngay trong khung chat.<br>6. Bác sĩ xem nội dung tin nhắn, đọc thẻ y tế đính kèm và phản hồi hướng dẫn cho bệnh nhân.<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 2a. Nếu bác sĩ nhấn "Từ chối", hệ thống thông báo cho bệnh nhân và không mở phòng chat. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | - Một trong hai bên ngắt kết nối mạng, tin nhắn sẽ được tự động gửi lại khi có mạng trở lại. |

---

### 3.6.3. Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ xác thực
**Bảng 3.21: Đặc tả Use - case Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ xác thực**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC21 |
| **Tên Use - case** | Tham gia Diễn đàn Hỏi đáp Y tế có Bác sĩ xác thực |
| **Tác nhân** | Bệnh nhân, Bác sĩ đã xác thực |
| **Mô tả** | Cho phép người dùng đăng bài hỏi đáp sức khỏe theo chủ đề cộng đồng; các câu trả lời từ bác sĩ đã xác thực sẽ được gắn huy hiệu chuyên môn để người đọc dễ phân biệt. |
| **Tiền điều kiện** | - Người dùng đã đăng nhập vào ứng dụng. |
| **Hậu điều kiện** | - Bài viết hoặc bình luận được đăng tải công khai trên diễn đàn cộng đồng. |
| **Luồng sự kiện chính** | 1. Người dùng truy cập mục "Cộng đồng" trên ứng dụng.<br>2. Người dùng chọn chủ đề sức khỏe phù hợp và nhấn "+ Đăng câu hỏi".<br>3. Người dùng nhập tiêu đề, nội dung câu hỏi và nhấn "Đăng bài".<br>4. Bài viết hiển thị trên bảng tin cộng đồng.<br>5. Bác sĩ chuyên khoa xem bài viết và gửi câu trả lời tư vấn.<br>6. Hệ thống tự động gắn Huy hiệu Tích xanh "Bác sĩ Chuyên khoa" bên cạnh câu trả lời của bác sĩ để đảm bảo độ tin cậy.<br>7. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 3a. Người dùng có thể nhấn "Thích" hoặc bình luận trao đổi thêm dưới các bài viết. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 3b. Nếu nội dung vi phạm tiêu chuẩn cộng đồng hoặc chứa từ ngữ cấm, hệ thống chặn đăng và thông báo lỗi. |

---

## 3.7. PHÂN HỆ QUẢN TRỊ HỆ THỐNG (ADMIN WEB)

### 3.7.1. Xét duyệt Chứng chỉ Hành nghề Bác sĩ
**Bảng 3.22: Đặc tả Use - case Xét duyệt Chứng chỉ Hành nghề Bác sĩ**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC22 |
| **Tên Use - case** | Xét duyệt Chứng chỉ Hành nghề Bác sĩ |
| **Tác nhân** | Quản trị viên hệ thống, Bác sĩ nộp hồ sơ |
| **Mô tả** | Cho phép Quản trị viên xem xét, đối soát hình ảnh chứng chỉ hành nghề và bằng cấp chuyên môn của bác sĩ để quyết định phê duyệt cấp tích xanh hoặc từ chối hồ sơ kèm lý do. |
| **Tiền điều kiện** | - Quản trị viên đã đăng nhập vào Trang Quản trị Web (Admin Web Portal).<br>- Có hồ sơ bác sĩ đang ở trạng thái Chờ duyệt (`pending`). |
| **Hậu điều kiện** | - Trạng thái hồ sơ bác sĩ được cập nhật sang `verified` (đã duyệt) hoặc `rejected` (bị từ chối). |
| **Luồng sự kiện chính** | 1. Quản trị viên truy cập mục "Xét duyệt Bác sĩ" trên trang quản trị.<br>2. Hệ thống hiển thị danh sách các hồ sơ bác sĩ đang chờ phê duyệt.<br>3. Quản trị viên nhấn vào một hồ sơ để xem chi tiết: Họ tên, Số CCHN, Bệnh viện công tác, Chuyên khoa và hình ảnh chụp chứng chỉ gốc.<br>4. Quản trị viên thực hiện đối soát tính hợp lệ của hồ sơ.<br>5. Nếu hồ sơ hợp lệ: Quản trị viên nhấn nút "Phê duyệt". Hệ thống cập nhật trạng thái bác sĩ sang `verified` và tự động gắn Huy hiệu Bác sĩ Xác thực.<br>6. Nếu hồ sơ không hợp lệ: Quản trị viên nhấn nút "Từ chối", hệ thống hiển thị hộp thoại bắt buộc nhập lý do từ chối.<br>7. Quản trị viên nhập lý do từ chối và nhấn "Xác nhận từ chối".<br>8. Hệ thống cập nhật trạng thái `rejected`, lưu lý do và gửi thông báo phản hồi về tài khoản của bác sĩ.<br>9. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | Không có. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 7a. Nếu Quản trị viên nhấn Từ chối nhưng để trống lý do, hệ thống chặn hành động và yêu cầu phải nhập lý do cụ thể. |

---

### 3.7.2. Khóa và Mở khóa Tài khoản Người dùng
**Bảng 3.23: Đặc tả Use - case Khóa và Mở khóa Tài khoản Người dùng**

| Mục | Nội dung |
| :--- | :--- |
| **Mã Use - case** | UC23 |
| **Tên Use - case** | Khóa và Mở khóa Tài khoản Người dùng |
| **Tác nhân** | Quản trị viên hệ thống |
| **Mô tả** | Cho phép Quản trị viên tạm khóa tài khoản người dùng vi phạm quy chuẩn cộng đồng hoặc mở khóa lại tài khoản sau khi đã xử lý khiếu nại. |
| **Tiền điều kiện** | - Quản trị viên đã đăng nhập vào Trang Quản trị Web. |
| **Hậu điều kiện** | - Trạng thái tài khoản người dùng được cập nhật và hiệu lực đăng nhập được xử lý ngay lập tức. |
| **Luồng sự kiện chính** | 1. Quản trị viên truy cập mục "Quản lý Người dùng" trên trang quản trị.<br>2. Hệ thống hiển thị danh sách người dùng kèm bộ lọc vai trò và trạng thái.<br>3. Quản trị viên tìm kiếm tài khoản cần xử lý và nhấn nút "Khóa tài khoản".<br>4. Hệ thống hiển thị hộp thoại xác nhận yêu cầu xác nhận thao tác khóa.<br>5. Quản trị viên nhấn "Xác nhận khóa".<br>6. Hệ thống cập nhật trạng thái tài khoản sang `disabled` và lập tức thu hồi toàn bộ các phiên làm việc của tài khoản đó.<br>7. Hệ thống hiển thị thông báo "Đã khóa tài khoản thành công".<br>8. Kết thúc Use Case. |
| **Luồng sự kiện phụ** | 3a. Nếu tài khoản đang bị khóa, Quản trị viên nhấn "Mở khóa tài khoản", hệ thống chuyển trạng thái sang `active` và cho phép người dùng đăng nhập lại bình thường. |
| **Luồng sự kiện lỗi hoặc ngoại lệ** | 5a. Quản trị viên nhấn "Hủy", hệ thống đóng hộp thoại và giữ nguyên trạng thái tài khoản. |
