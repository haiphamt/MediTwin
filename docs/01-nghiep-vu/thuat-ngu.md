# Thuật Ngữ Nghiệp Vụ (Business Glossary)

> [!NOTE]
> Tài liệu này định nghĩa chuẩn mực tất cả các thuật ngữ nghiệp vụ được sử dụng thống nhất trong toàn bộ hệ sinh thái **MediTwin - Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình**.

---

## 1. Phân hệ Thuốc & Tủ thuốc (Medication & Inventory)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Thuốc** | Medication / Medicine | Chế phẩm dược học được người dùng lưu trữ trong tủ thuốc cá nhân/gia đình hoặc xuất hiện trong đơn thuốc, bao gồm thông tin: tên thuốc, hoạt chất, hàm lượng, dạng bào chế, đơn vị tính và hướng dẫn sử dụng. |
| **Danh mục Dược tham chiếu** | Reference Drug Catalog | Cơ sở dữ liệu thuốc chính thức được chuẩn hóa từ nguồn cơ quan quản lý (Cục Quản lý Dược, WHO ATC), dùng để đối soát, gợi ý tự động và chuẩn hóa tên thuốc. |
| **Thuốc tự nhập** | Custom Drug | Loại thuốc do người dùng tự khai báo thủ công khi quét OCR hoặc tìm kiếm không khớp với Danh mục Dược tham chiếu. |
| **Tủ thuốc Cá nhân** | Personal Medicine Cabinet | Không gian lưu trữ danh mục thuốc, hướng dẫn sử dụng và số lượng tồn kho riêng tư của một người dùng cụ thể. |
| **Tủ thuốc Gia đình** | Family Medicine Cabinet | Không gian lưu trữ thuốc dùng chung cho tất cả các thành viên trong nhóm gia đình; mọi thành viên trong nhóm đều có quyền bình đẳng trong việc thêm, sửa, cập nhật tồn kho và sử dụng. |
| **Tồn kho thuốc** | Stock Quantity | Số lượng đơn vị thuốc (viên, gói, chai, vỉ) thực tế hiện có trong tủ thuốc; được tự động trừ lùi khi người dùng xác nhận đã uống thuốc. |
| **Ngưỡng cảnh báo tồn kho** | Low Stock Threshold | Định mức số lượng tồn kho tối thiểu (mặc định còn dưới 3 ngày uống hoặc dưới 5 đơn vị liều), khi đạt mức này hệ thống sẽ phát cảnh báo nhắc người dùng mua bổ sung. |
| **Hạn sử dụng thuốc** | Expiry Date | Ngày hết hạn của thuốc được ghi trên bao bì; hệ thống phân loại cảnh báo: *Còn hạn*, *Sắp hết hạn* (trong vòng 30 ngày) và *Đã quá hạn* (nghiêm cấm sử dụng). |

---

## 2. Phân hệ Đơn thuốc & Số hóa (Prescription & Digitization)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Đơn thuốc** | Prescription | Tập hợp các chỉ định dùng thuốc của bác sĩ cấp cho bệnh nhân sau lần khám bệnh, bao gồm: tên cơ sở y tế, bác sĩ kê đơn, chẩn đoán, ngày kê đơn và danh sách các thuốc (tên, hàm lượng, số lượng, liều dùng, số ngày điều trị). |
| **Số hóa đơn thuốc (OCR)** | Prescription OCR | Tính năng nhận diện ký tự quang học từ ảnh chụp đơn thuốc giấy để tự động bóc tách thành các trường dữ liệu có cấu trúc. |
| **Kiểm duyệt xác minh** | Human-in-the-loop Review | Quy trình bắt buộc hiển thị toàn bộ kết quả bóc tách OCR trên màn hình để người dùng rà soát thực tế và chỉnh sửa trước khi lưu chính thức vào cơ sở dữ liệu. |
| **Khớp mờ tên thuốc** | Fuzzy Drug Match | Cơ chế so khớp chuỗi ký tự gần đúng để tự động ánh xạ tên thuốc quét được từ ảnh (có thể bị mờ, thiếu dấu hoặc sai chính tả) về tên thuốc chuẩn trong Danh mục Dược tham chiếu. |

---

## 3. Phân hệ Lịch trình, Nhắc nhở & Tuân thủ (Schedule, Intake & Adherence)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Lịch trình dùng thuốc** | Medication Schedule | Cấu hình kế hoạch uống thuốc định kỳ của một người dùng, quy định: thuốc cần uống, liều lượng mỗi lần, tần suất (hàng ngày, cách ngày, các ngày cố định trong tuần), ngày bắt đầu và ngày kết thúc đợt uống. |
| **Thời điểm dùng thuốc** | Schedule Time Slot | Khung giờ cụ thể trong ngày gắn với một cữ uống thuốc (ví dụ: Sáng 07:00, Trưa 12:00, Chiều 18:00, Tối 21:00) hoặc gắn với bữa ăn (Trước ăn, Sau ăn, Trong khi ăn). |
| **Thông báo nhắc uống thuốc** | Medication Reminder | Thông báo đẩy (Push Notification / Báo thức cục bộ) được hệ thống kích hoạt chuẩn xác tại thời điểm uống thuốc đã cài đặt. |
| **Nhật ký uống thuốc** | Intake Log | Bản ghi lịch sử ghi nhận chi tiết trạng thái thực tế của từng cữ uống thuốc trong quá khứ kèm dấu thời gian (*Timestamp*) và vị trí thực hiện. |
| **Cửa sổ xác nhận** | Confirmation Window | Khoảng thời gian cho phép người dùng bấm xác nhận đã uống thuốc xung quanh giờ nhắc nhở (mặc định từ trước giờ hẹn 30 phút đến sau giờ hẹn 120 phút). |
| **Trạng thái uống thuốc** | Intake Status | Phân loại trạng thái của một cữ thuốc: <br>• `Scheduled` (Chờ uống): Chưa đến giờ hẹn.<br>• `Taken` (Đã uống đúng giờ): Xác nhận trong vòng 30 phút kể từ giờ nhắc.<br>• `Taken Late` (Đã uống trễ): Xác nhận sau 30–120 phút kể từ giờ nhắc.<br>• `Missed` (Bỏ lỡ): Quá 120 phút không có thao tác xác nhận.<br>• `Skipped` (Bỏ qua/Tạm hoãn): Người dùng chủ động chọn bỏ qua cữ thuốc kèm lý do (ví dụ: bị nôn, có chỉ định tạm ngưng). |
| **Tỷ lệ tuân thủ điều trị** | Adherence Rate | Tỷ lệ phần trăm số cữ thuốc đã uống thành công (`Taken` + `Taken Late`) trên tổng số cữ thuốc được lên lịch trong một chu kỳ (Tuần/Tháng). Công thức: $\text{Adherence Rate} = \frac{\text{Tổng liều đã uống}}{\text{Tổng liều lên lịch}} \times 100\%$. |
| **Chuỗi ngày tuân thủ liên tục** | Adherence Streak | Số ngày liên tiếp người dùng hoàn thành uống thuốc đạt $100\%$ các cữ thuốc trong ngày mà không bỏ lỡ cữ nào, đóng vai trò tạo động lực tâm lý tích cực. |

---

## 4. Phân hệ Gia đình & Chăm sóc từ xa (Family & Caregiver)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Nhóm Gia đình** | Family Group | Không gian liên kết giữa các thành viên có quan hệ gia đình nhằm chia sẻ tủ thuốc chung và phối hợp giám sát việc dùng thuốc. |
| **Người quản lý gia đình** | Family Manager | Người dùng tạo lập nhóm gia đình hoặc được ủy quyền làm chủ nhóm, có quyền mời/xóa thành viên, phân quyền và quản lý tủ thuốc chung. |
| **Người phụ thuộc** | Dependent | Thành viên gia đình (trẻ nhỏ, người già suy giảm trí nhớ) không sử dụng điện thoại thông minh; hồ sơ sức khỏe và lịch uống thuốc được Người chăm sóc đại diện tạo lập và xác nhận hộ. |
| **Quyền quản lý đại diện** | CanManage Permission | Quyền hạn đặc biệt cho phép Người chăm sóc tạo lịch trình, nhận thông báo nhắc nhở và bấm xác nhận uống thuốc thay cho Người phụ thuộc. |
| **Cảnh báo người thân** | Caregiver Alert | Cơ chế khẩn cấp tự động gửi thông báo đẩy đến tài khoản người chăm sóc khi người bệnh phụ thuộc ghi nhận **bỏ lỡ 2 cữ uống thuốc liên tiếp**. |

---

## 5. Phân hệ Trợ lý AI & Hỗ trợ Chuyên môn (AI Assistant & Doctor)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Trợ lý AI Thông tin Thuốc** | Medication AI Assistant | Trợ lý ảo sử dụng công nghệ truy xuất thông tin có kiểm soát (Controlled RAG) để giải thích hướng dẫn sử dụng, liều dùng tham khảo và lưu ý bảo quản từ tài liệu Dược chính thống. |
| **Phiên cấp quyền tạm thời** | Temporary Session Consent | Cơ chế bảo mật dữ liệu riêng tư (Privacy by Default): Người dùng chủ động cấp quyền tạm thời cho phép Trợ lý AI đọc dữ liệu tủ thuốc/đơn thuốc trong phạm vi một phiên chat kéo dài tối đa 24 giờ. |
| **Huy hiệu Bác sĩ Chuyên môn** | Verified Doctor Badge | Dấu tích xanh kiểm chứng hiển thị bên cạnh tên Bác sĩ trên Diễn đàn hỏi đáp, khẳng định tài khoản đã được Quản trị viên đối soát chứng chỉ hành nghề hợp lệ. |
| **Thẻ dữ liệu chia sẻ** | Shared Medical Card | Khung dữ liệu thu gọn của một Đơn thuốc hoặc Lịch dùng thuốc được người dùng chủ động đính kèm vào cuộc trò chuyện riêng tư với Bác sĩ tư vấn. |

---

## 6. Nguyên tắc Vận hành & Dữ liệu (Operation & Data Principles)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ |
| :--- | :--- | :--- |
| **Ngoại tuyến ưu tiên** | Offline-First Operation | Nguyên tắc đảm bảo mọi tính năng cốt lõi (nhắc giờ uống thuốc, xem tủ thuốc, bấm xác nhận uống) hoạt động bình thường $100\%$ khi thiết bị mất kết nối mạng. Dữ liệu được ghi nhận cục bộ và tự động đồng bộ 2 chiều khi có mạng trở lại. |
| **Bảo toàn lịch sử dược phẩm** | SCD Type 2 Versioning | Nguyên tắc không bao giờ ghi đè dữ liệu thuốc tham chiếu khi có thay đổi từ cơ quan quản lý, mà tạo phiên bản mới kèm mốc thời gian hiệu lực để đảm bảo khả năng truy vết lịch sử điều trị trong quá khứ. |
