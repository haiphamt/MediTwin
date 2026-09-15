# BẢNG THUẬT NGỮ HỆ THỐNG (SYSTEM GLOSSARY - MEDITWIN)

> [!NOTE]
> Tài liệu này định nghĩa chuẩn mực và giải thích tất cả các thuật ngữ chuyên môn Y tế, Dược học, Nghiệp vụ và Kỹ thuật được sử dụng thống nhất trong toàn bộ hệ sinh thái **MediTwin - Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình**. Đây là nguồn tham chiếu chuẩn duy nhất (SSOT) về mặt thuật ngữ.

---

## 1. Phân hệ Thuốc & Tủ thuốc (Medication & Inventory)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Thuốc** | Medication / Medicine | Chế phẩm dược học được người dùng lưu trữ trong tủ thuốc cá nhân/gia đình hoặc xuất hiện trong đơn thuốc, bao gồm thông tin: tên thuốc, hoạt chất, hàm lượng, dạng bào chế, đơn vị tính và hướng dẫn sử dụng. |
| **Danh mục Dược tham chiếu** | Reference Drug Catalog | Cơ sở dữ liệu thuốc chính thức được chuẩn hóa từ nguồn cơ quan quản lý (Cục Quản lý Dược - Bộ Y Tế, WHO ATC), dùng để đối soát, gợi ý tự động và chuẩn hóa tên thuốc (`Drug Database`). |
| **Thuốc tự nhập** | Custom Drug | Thuốc hoặc thực phẩm chức năng do người dùng tự khai báo thủ công khi quét OCR hoặc tìm kiếm không khớp với Danh mục Dược tham chiếu (`IsCustomDrug = true`, `DrugID = NULL`). |
| **Tủ thuốc Cá nhân** | Personal Medicine Cabinet | Không gian lưu trữ danh mục thuốc, hướng dẫn sử dụng và số lượng tồn kho riêng tư của một tài khoản người dùng cụ thể. |
| **Tủ thuốc Gia đình** | Family Medicine Cabinet / Shared Cabinet | Không gian lưu trữ thuốc dùng chung cho tất cả các thành viên trong nhóm gia đình; mọi thành viên trong nhóm đều có quyền bình đẳng xem, thêm, sửa, cập nhật tồn kho và xóa thuốc. |
| **Tồn kho thuốc** | Stock Quantity | Số lượng đơn vị thuốc (viên, gói, chai, vỉ) thực tế hiện có trong tủ thuốc; được tự động trừ lùi khi người dùng xác nhận đã uống thuốc. |
| **Bộ đếm tồn kho nhanh** | Stock Stepper | Nút bấm tăng giảm nhanh `[-] Số lượng [+]` trực tiếp trên thẻ thuốc giúp cập nhật tức thì tồn kho mà không cần mở form chi tiết. |
| **Ngưỡng cảnh báo tồn kho** | Low Stock Threshold | Định mức số lượng tồn kho tối thiểu (mặc định còn dưới 2 ngày uống theo lịch hoặc dưới 3 đơn vị liều), khi đạt mức này hệ thống sẽ phát cảnh báo nhắc người dùng mua bổ sung. |
| **Hạn sử dụng thuốc** | Expiry Date | Trường thông tin không bắt buộc, được lưu theo từng hộp/lô thuốc trong tủ thuốc (do cùng một loại thuốc có thể có nhiều hạn sử dụng khác nhau). Nếu người dùng nhập thì hệ thống tự động kiểm tra và phát cảnh báo *Sắp hết hạn* (trong vòng 30 ngày) hoặc *Đã quá hạn* (nghiêm cấm sử dụng); nếu không nhập thì vẫn lưu bình thường nhưng không có cảnh báo. Đối với siro hoặc thuốc đã mở nắp, cho phép bổ sung thêm ngày mở nắp và hạn dùng sau khi mở nắp riêng biệt. |

---

## 2. Phân hệ Đơn thuốc & Số hóa OCR (Prescription & Digitization)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Đơn thuốc** | Prescription | Bản ghi chỉ định điều trị của bác sĩ sau lần khám bệnh, bao gồm: tên cơ sở y tế, bác sĩ kê đơn, chẩn đoán, ngày kê đơn và danh sách các thuốc (tên, hàm lượng, số lượng, liều dùng, số ngày điều trị). |
| **Số hóa đơn thuốc (OCR)** | Prescription OCR | Tính năng nhận diện ký tự quang học từ ảnh chụp đơn thuốc giấy để tự động bóc tách thành các trường dữ liệu có cấu trúc điền sẵn vào biểu mẫu. |
| **Kiểm duyệt xác minh (Human-in-the-loop)** | Human-in-the-loop Review Gate | Quy trình bắt buộc hiển thị toàn bộ kết quả bóc tách OCR trên màn hình để người dùng rà soát, đối chiếu thực tế với đơn thuốc gốc và chỉnh sửa trước khi lưu chính thức vào cơ sở dữ liệu. |
| **Khớp mờ tên thuốc** | Fuzzy Drug Match | Cơ chế so khớp chuỗi ký tự gần đúng (Trigram + GIN Index) để tự động ánh xạ tên thuốc quét được từ ảnh (có thể mờ, thiếu dấu hoặc sai chính tả) về tên thuốc chuẩn trong Danh mục Dược tham chiếu. |

---

## 3. Phân hệ Lịch trình, Nhắc nhở & Tuân thủ (Schedule, Intake & Adherence)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Lịch trình dùng thuốc** | Medication Schedule | Cấu hình kế hoạch uống thuốc định kỳ của một người dùng, quy định: thuốc cần uống, liều lượng mỗi lần, tần suất (hàng ngày, cách ngày, các ngày cố định trong tuần), ngày bắt đầu và kết thúc đợt uống. |
| **Cữ thuốc / Thời điểm dùng thuốc** | Dose / Schedule Time Slot | Khung giờ cụ thể trong ngày gắn với một lần uống thuốc (ví dụ: Sáng 08:00, Trưa 12:00, Tối 20:00) hoặc gắn với bữa ăn (Trước ăn, Sau ăn, Trong khi ăn). |
| **Báo thức chính xác ngoại tuyến** | Exact Alarm / Offline Alarm | Cơ chế đặt lịch báo thức chính xác đến từng phút của hệ điều hành di động kết hợp cơ sở dữ liệu SQLite cục bộ, đảm bảo phát chuông nhắc nhở đúng giờ ngay cả khi mất mạng hoàn toàn. |
| **Nhắc lại cữ thuốc** | Alarm Reminder / Snooze | Cơ chế tự động gửi lại thông báo nhắc cữ thuốc sau mỗi 20 phút nếu người dùng chưa bấm "Đã uống" (tối đa không quá 3 lần). |
| **Nhật ký uống thuốc** | Intake Log | Bản ghi lịch sử ghi nhận chi tiết trạng thái thực tế của từng cữ thuốc kèm dấu thời gian (*Timestamp*). |
| **Đã uống thuốc** | Taken | Cữ thuốc được người dùng bấm xác nhận "Đã uống" trên ứng dụng. |
| **Bỏ lỡ cữ thuốc / Uống thiếu** | Missed Dose | Cữ thuốc chưa được bấm "Đã uống" sau khi kết thúc ngày hôm đó (sau 23:59). |
| **Tỷ lệ tuân thủ điều trị** | Adherence Rate (%) | Tỷ lệ phần trăm số cữ thuốc đã uống thành công (`Taken`) trên tổng số cữ thuốc lên lịch (`Scheduled`) trong chu kỳ: $\text{Adherence Rate} = \frac{\text{Tổng cữ đã uống (Taken)}}{\text{Tổng cữ lên lịch (Scheduled)}} \times 100\%$. |
| **Chuỗi ngày tuân thủ liên tục** | Adherence Streak | Số ngày liên tiếp người dùng hoàn thành $100\%$ các cữ thuốc trong ngày (`Taken`), đóng vai trò tạo động lực tâm lý duy trì phác đồ điều trị. |

---

## 4. Phân hệ Gia đình & Chăm sóc từ xa (Family & Caregiver)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Nhóm Gia đình** | Family Group | Không gian liên kết giữa các thành viên có quan hệ gia đình nhằm chia sẻ tủ thuốc chung và phối hợp giám sát việc dùng thuốc. |
| **Người quản lý gia đình** | Family Manager | Người dùng tạo lập nhóm gia đình hoặc được chuyển giao quyền làm chủ nhóm, có quyền đổi tên nhóm, tạo/gửi lời mời, xóa thành viên khỏi nhóm và quản lý tủ thuốc dùng chung của gia đình. Vai trò này không bao gồm quyền khởi tạo hồ sơ Người phụ thuộc hay phân công Người chăm sóc. |
| **Thành viên gia đình** | Family Member | Người dùng chấp nhận lời mời tham gia nhóm gia đình, có quyền bình đẳng xem, thêm, sửa tồn kho và xóa thuốc trong tủ thuốc dùng chung của gia đình. |
| **Người phụ thuộc** | Dependent | Cá nhân cần được hỗ trợ quản lý phác đồ điều trị (như trẻ em, người già); hồ sơ và lịch uống thuốc được Người chăm sóc đồng hành quản lý khi có yêu cầu kết nối chăm sóc và được người dùng (hoặc người đại diện) chấp thuận. |
| **Người chăm sóc** | Caregiver | Người dùng gửi yêu cầu kết nối chăm sóc tới một người dùng hoặc người phụ thuộc và được người đó (hoặc người đại diện) chấp thuận; khi đó Người chăm sóc được cấp các quyền tương ứng để theo dõi lịch uống, nhận cảnh báo khẩn cấp khi người thân quên thuốc, hỗ trợ tạo lịch và xác nhận uống thuốc thay. |
| **Cảnh báo khẩn cấp cho người thân** | Caregiver Alert | Cơ chế tự động gửi thông báo đẩy khẩn cấp đến điện thoại Người chăm sóc khi phát hiện người bệnh phụ thuộc **bỏ lỡ 2 cữ thuốc liên tiếp**. |
| **Thời gian chờ chống spam** | Alert Cooldown | Khoảng thời gian 4 giờ bắt buộc giữa các lần gửi cảnh báo khẩn cấp nhằm tránh gửi thông báo dồn dập làm phiền người chăm sóc. |

---

## 5. Phân hệ Trợ lý AI & Tư vấn Chuyên môn (AI Assistant & Doctor)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Trợ lý AI Thông tin Thuốc** | Medication AI Assistant | Trợ lý ảo sử dụng công nghệ truy xuất thông tin có kiểm soát (Controlled RAG) để giải thích hướng dẫn sử dụng, liều dùng tham khảo và lưu ý bảo quản từ tài liệu Dược chính thống. |
| **Phiên cấp quyền tạm thời 24h** | 24-hour AI Session Consent Gate | Cơ chế bảo mật dữ liệu riêng tư (Privacy by Default): Người dùng chủ động cấp quyền tạm thời cho phép Trợ lý AI đọc dữ liệu tủ thuốc/đơn thuốc, quyền này có hiệu lực chính xác trong 24 giờ và tự động hết hạn (`ExpiresAt = GrantedAt + 24h`). |
| **Huy hiệu Bác sĩ Chuyên môn** | Verified Doctor Badge | Biểu tượng Tích xanh kiểm chứng hiển thị bên cạnh tên Bác sĩ trên Diễn đàn hỏi đáp y tế, khẳng định tài khoản đã được Quản trị viên đối soát chứng chỉ hành nghề hợp lệ. |
| **Thẻ dữ liệu chia sẻ** | Shared Medical Card | Khung dữ liệu thu gọn của một Đơn thuốc hoặc Lịch dùng thuốc được người dùng chủ động đính kèm vào cuộc trò chuyện riêng tư với Bác sĩ tư vấn. |

---

## 6. Thuật ngữ Kỹ thuật, Bảo mật & Vận hành Dữ liệu (Technical, Security & Data Principles)

| Thuật ngữ | Tên tiếng Anh | Định nghĩa nghiệp vụ & Giải thích |
| :--- | :--- | :--- |
| **Ngoại tuyến trước** | Offline-First | Kiến trúc ưu tiên lưu trữ và xử lý dữ liệu trực tiếp trên thiết bị (SQLite), cho phép xem tủ thuốc, xem lịch và xác nhận uống thuốc đầy đủ khi không có kết nối Internet. |
| **Đồng bộ hai chiều** | Two-way Sync | Tiến trình tự động đẩy các thay đổi từ SQLite cục bộ lên máy chủ PostgreSQL và kéo dữ liệu mới từ máy chủ về thiết bị khi có kết nối Internet. |
| **Bảng nhật ký thay đổi** | Sync Change Log (`sync_change_log`) | Bảng lưu vết cục bộ mọi hành động thêm, sửa, xóa phát sinh trong lúc thiết bị mất kết nối mạng kèm UUID và Timestamp. |
| **Phân tách CSDL vật lý** | Physical Database Decoupling | Mô hình tách biệt hoàn toàn giữa CSDL Hệ thống (`system-db.sql`) và CSDL Dược (`drug-db.sql`), liên kết qua trường tham chiếu logic `drug_id` thay vì khóa ngoại cứng. |
| **Quản lý phiên bản dược SCD Type 2** | Slowly Changing Dimension Type 2 | Cơ chế lưu vết lịch sử thông tin thuốc tham chiếu theo mốc thời gian hiệu lực (`valid_from`, `valid_to`, `is_current`), phục vụ truy vết lịch sử điều trị trong quá khứ mà không ghi đè dữ liệu cũ. |
| **Mã hóa lưu trữ an toàn** | Encrypted Local Storage (SQLCipher) | Mã hóa toàn bộ cơ sở dữ liệu SQLite trên thiết bị bằng thuật toán AES-256-CBC, khóa giải mã lưu trong Keychain / KeyStore (`flutter_secure_storage`). |
