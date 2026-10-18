# ĐẶC TẢ USER STORIES & TIÊU CHÍ NGHIỆM THU (USER STORIES & ACCEPTANCE CRITERIA)

> [!NOTE]
> Tài liệu này chuẩn hóa toàn bộ các **Câu chuyện người dùng (User Stories)** theo chuẩn Agile quốc tế, đi kèm **Tiêu chí nghiệm thu (Acceptance Criteria - AC)** dạng checklist rõ ràng. 
> Mỗi User Story liên kết trực tiếp với Use Case ([dac-ta-use-case.md](file:///d:/AISC26/docs/02-nghiep-vu/dac-ta-use-case.md)) và Quy tắc Nghiệp vụ ([quy-tac-nghiep-vu.md](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md)).

---

## BẢNG TỔNG HỢP MA TRẬN USER STORIES (EXECUTIVE SUMMARY)

| Mã Story | Tên Câu Chuyện Người Dùng | Vai Trò (Actor) | Use Case Liên Kết | Quy Tắc Liên Quan |
| :--- | :--- | :--- | :---: | :--- |
| **US-AUTH-001** | Nộp Hồ sơ Xác thực Bác sĩ | Bác sĩ mới | `UC22` | `BR-DOC-002`, `BR-ADM-001` |
| **US-MED-001** | Điều chỉnh Tồn kho Nhanh trên Thẻ Thuốc | Người quản lý tủ thuốc | `UC03` | `BR-MED-002` |
| **US-MED-002** | Thêm Thuốc Ngoài Danh mục Chuẩn | Bệnh nhân | `UC02` | `BR-MED-001` |
| **US-RX-001** | Quét Đơn thuốc bằng Camera & Kiểm duyệt | Bệnh nhân / Người chăm sóc | `UC06` | `BR-RX-001`, `BR-RX-002` |
| **US-SCH-001** | Thiết lập Lịch uống thuốc Chuẩn y khoa | Bệnh nhân mạn tính | `UC10` | `BR-SCH-001`, `BR-SCH-002` |
| **US-REM-001** | Nhận Thông báo Nhắc nhở khi Ngoại tuyến | Người cao tuổi / Bệnh nhân | `UC12` | `BR-REM-001`, `BR-REM-002` |
| **US-INT-001** | Xác nhận Đã uống Thuốc & Trừ Tồn kho | Bệnh nhân | `UC13` | `BR-INT-001`, `BR-MED-002` |
| **US-INT-002** | Điều chỉnh Tồn kho khi Quên Bấm Cữ | Bệnh nhân | `UC14` | `BR-INT-002`, `BR-MED-002` |
| **US-ADH-001** | Theo dõi Chuỗi ngày Tuân thủ Điều trị | Bệnh nhân mạn tính | `UC15` | `BR-ADH-001`, `BR-ADH-002` |
| **US-FAM-001** | Quản lý Lịch thuốc cho Người phụ thuộc | Người chăm sóc (Caregiver) | `UC17` | `BR-FAM-003` |
| **US-FAM-002** | Tham gia Nhiều Nhóm Gia đình & Tủ thuốc chung | Toàn bộ người dùng | `UC16` | `BR-FAM-001`, `BR-FAM-005` |
| **US-ALT-001** | Nhận Cảnh báo khi Người thân Quên 2 Cữ | Người chăm sóc (Caregiver) | `UC18` | `BR-ALT-001`, `BR-ALT-002` |
| **US-AI-001** | Cấp quyền Dữ liệu theo Phiên 24h cho AI | Bệnh nhân | `UC19` | `BR-AI-001`, `BR-AI-002` |
| **US-MSG-001** | Chia sẻ Thẻ Đơn thuốc trong Chat Bác sĩ | Bệnh nhân | `UC20` | `BR-DOC-001` |
| **US-ADM-001** | Xét duyệt Chứng chỉ Hành nghề Bác sĩ | Quản trị viên (Admin) | `UC22` | `BR-ADM-001` |
| **US-ADM-002** | Khóa Tài khoản Vi phạm & Thu hồi Phiên | Quản trị viên (Admin) | `UC23` | `BR-ADM-002` |

---

## CHI TIẾT CÁC CÂU CHUYỆN NGƯỜI DÙNG (STORY CARDS)

### 1. Phân hệ Xác thực & Quản trị Vai trò

#### US-AUTH-001: Nộp Hồ sơ Xác thực Bác sĩ
* **User Story**: 
  > **Là một** Bác sĩ mới đăng ký tài khoản,  
  > **Tôi muốn** tải lên ảnh chứng chỉ hành nghề, số chứng chỉ và thông tin bệnh viện công tác,  
  > **Để** Quản trị viên đối soát, phê duyệt chuyên môn và cấp quyền tư vấn trực tiếp cho bệnh nhân.
* **Ánh xạ**: `UC22` | `BR-DOC-002`, `BR-ADM-001`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Khóa quyền tạm thời)**: Khi đăng nhập ở trạng thái `pending`, hệ thống tự động chuyển hướng về màn hình nộp hồ sơ và vô hiệu hóa các tab nghiệp vụ khác.
  - [ ] **AC2 (Lưu hồ sơ thành công)**: Khi tải ảnh chứng chỉ rõ nét và nhập đầy đủ số CCHN, chuyên khoa, nơi công tác $\rightarrow$ hệ thống lưu bản ghi ở trạng thái `pending` và hiển thị thông báo đã gửi hồ sơ thành công.

---

### 2. Phân hệ Quản lý Thuốc & Tủ thuốc

#### US-MED-001: Điều chỉnh Tồn kho Nhanh trên Thẻ Thuốc
* **User Story**:
  > **Là một** Người quản lý tủ thuốc gia đình,  
  > **Tôi muốn** bấm nút tăng giảm `[-] / [+]` trực tiếp trên từng thẻ thuốc,  
  > **Để** điều chỉnh số lượng viên thuốc hiện có trong tủ tức thì mà không cần mở biểu mẫu chi tiết.
* **Ánh xạ**: `UC03` | `BR-MED-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Phản hồi tức thì)**: Khi bấm `+` hoặc `-`, số lượng tồn kho cập nhật ngay vào SQLite cục bộ dưới 100ms.
  - [ ] **AC2 (Cảnh báo hết thuốc)**: Khi số lượng giảm về 0, thẻ thuốc chuyển sang nhãn cảnh báo màu đỏ *"Hết thuốc"*.
  - [ ] **AC3 (Giới hạn chặn dưới)**: Hệ thống chặn không cho phép giảm số lượng dưới mức 0.

#### US-MED-002: Thêm Thuốc Ngoài Danh mục Chuẩn
* **User Story**:
  > **Là một** Bệnh nhân,  
  > **Tôi muốn** tự nhập tên thuốc và thông tin khi tìm kiếm không thấy trong danh mục chuẩn,  
  > **Để** quản lý được các loại thuốc đông y, thực phẩm chức năng hoặc thuốc đặc thù của mình.
* **Ánh xạ**: `UC02` | `BR-MED-001`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Gợi ý tự nhập)**: Khi ô tìm kiếm trả về 0 kết quả từ danh mục chuẩn, hệ thống hiển thị nút *"Thêm thuốc ngoài danh mục"*.
  - [ ] **AC2 (Ghi nhận Custom Drug)**: Cho phép nhập tên thuốc, liều lượng, công dụng; lưu với cờ `IsCustomDrug = TRUE` và `DrugID = NULL`.

---

### 3. Phân hệ Đơn thuốc & Số hóa OCR

#### US-RX-001: Quét Đơn thuốc bằng Camera & Kiểm duyệt Thực tế
* **User Story**:
  > **Là một** Bệnh nhân hoặc Người chăm sóc,  
  > **Tôi muốn** chụp ảnh đơn thuốc bệnh viện để AI tự động trích xuất thông tin thuốc và lịch uống,  
  > **Để** tiết kiệm thời gian nhập tay và giảm thiểu sai sót gõ nhầm tên thuốc phức tạp.
* **Ánh xạ**: `UC06` | `BR-RX-001`, `BR-RX-002`, `BR-RX-004`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Màn hình kiểm duyệt bắt buộc)**: Kết quả OCR bóc tách hiển thị trên màn hình kiểm duyệt (Verification Screen); tuyệt đối không tự ý ghi đè vào CSDL trước khi người dùng xác nhận.
  - [ ] **AC2 (Cho phép hiệu chỉnh)**: Toàn bộ các trường tên thuốc, số lượng, liều dùng đều có thể chỉnh sửa thủ công.
  - [ ] **AC3 (Xử lý không khớp)**: Tên thuốc viết tay không đối soát được với Drug DB sẽ được chuyển thành thuốc tự nhập kèm nhãn cảnh báo.

---

### 4. Phân hệ Lịch trình & Nhắc nhở Ngoại tuyến

#### US-SCH-001: Thiết lập Lịch uống thuốc Chuẩn y khoa
* **User Story**:
  > **Là một** Bệnh nhân điều trị mạn tính,  
  > **Tôi muốn** thiết lập kế hoạch uống thuốc định kỳ hàng ngày gắn liền với các mốc bữa ăn,  
  > **Để** duy trì phác đồ điều trị đều đặn và không bị quên liều.
* **Ánh xạ**: `UC10` | `BR-SCH-001`, `BR-SCH-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Lập lịch tự động)**: Khi chọn tần suất và các cữ (Sáng, Trưa, Tối) kèm mốc ăn, hệ thống tự động tạo các cữ uống và đăng ký báo thức cục bộ trên máy cho 7 ngày tới.
  - [ ] **AC2 (Cảnh báo khoảng cách liều)**: Khi cấu hình 2 cữ của cùng 1 loại thuốc cách nhau dưới 4 giờ, hệ thống hiển thị cảnh báo liều quá gần để người dùng xác nhận lại.

#### US-REM-001: Nhận Thông báo Nhắc nhở khi Ngoại tuyến
* **User Story**:
  > **Là một** Người cao tuổi,  
  > **Tôi muốn** điện thoại vẫn đổ chuông báo thức nhắc uống thuốc đúng giờ ngay cả khi không có mạng Wi-Fi/4G,  
  > **Để** tôi luôn uống thuốc đúng giờ trong mọi hoàn cảnh dù ở nhà hay ra ngoài.
* **Ánh xạ**: `UC12` | `BR-REM-001`, `BR-REM-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Báo thức Offline-First)**: Đúng giờ cữ thuốc, thông báo toàn màn hình phát chuông báo kèm tên thuốc, liều lượng và nút "Đã uống" mà không cần mạng.
  - [ ] **AC2 (Chu kỳ nhắc lại)**: Nếu chưa bấm "Đã uống", hệ thống tự động phát chuông nhắc lại sau mỗi 20 phút (tối đa 3 lần).

---

### 5. Phân hệ Nhật ký Uống thuốc & Tuân thủ Điều trị

#### US-INT-001: Xác nhận Đã uống Thuốc & Trừ Tồn kho Tự động
* **User Story**:
  > **Là một** Bệnh nhân,  
  > **Tôi muốn** bấm xác nhận đã uống cữ thuốc trực tiếp trên ứng dụng,  
  > **Để** hệ thống tự động trừ số lượng thuốc trong tủ và ghi nhận lịch sử điều trị cho tôi.
* **Ánh xạ**: `UC13` | `BR-INT-001`, `BR-MED-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Chuyển trạng thái & trừ kho)**: Khi bấm "Đã uống", trạng thái cữ chuyển sang `Taken` và tồn kho trong tủ tự động giảm đúng 1 liều.
  - [ ] **AC2 (Tự động ghi nhận Missed)**: Sau 23:59 mỗi ngày, cữ thuốc chưa bấm xác nhận tự động chuyển sang trạng thái `Missed`.

#### US-INT-002: Điều chỉnh Tồn kho khi Quên Bấm Cữ thuốc
* **User Story**:
  > **Là một** Bệnh nhân,  
  > **Tôi muốn** dùng bộ đếm tồn kho nhanh trên thẻ thuốc để trừ bớt số lượng nếu tôi quên bấm xác nhận cữ trên ứng dụng,  
  > **Để** số lượng thuốc thực tế trong tủ luôn khớp với ứng dụng mà vẫn giữ nguyên tính khách quan của dữ liệu tuân thủ.
* **Ánh xạ**: `UC14` | `BR-INT-002`, `BR-MED-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Bảo toàn tính trung thực)**: Cữ thuốc đã quá giờ chuyển sang `Missed` không cho phép đổi ngược thành `Taken` để tránh làm sai lệch báo cáo y tế.
  - [ ] **AC2 (Trừ kho bù thủ công)**: Người dùng có thể bấm nút giảm `[-]` trên thẻ thuốc để đồng bộ số lượng thực tế trong hộp.

#### US-ADH-001: Theo dõi Chuỗi ngày Tuân thủ Điều trị (Adherence Streak)
* **User Story**:
  > **Là một** Bệnh nhân mạn tính,  
  > **Tôi muốn** theo dõi tỷ lệ tuân thủ (%) và chuỗi ngày uống thuốc đúng giờ liên tục,  
  > **Để** có thêm động lực duy trì việc uống thuốc đều đặn mỗi ngày.
* **Ánh xạ**: `UC15` | `BR-ADH-001`, `BR-ADH-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Tăng Streak)**: Uống đủ 100% cữ thuốc trong ngày $\rightarrow$ Chuỗi ngày Adherence Streak tăng thêm 1 ngày.
  - [ ] **AC2 (Reset Streak)**: Bỏ lỡ bất kỳ cữ thuốc nào trong ngày $\rightarrow$ Chuỗi ngày Streak tự động về 0 vào 00:00 ngày hôm sau.

---

### 6. Phân hệ Chăm sóc Gia đình & Cảnh báo Khẩn cấp

#### US-FAM-001: Quản lý Lịch thuốc cho Người phụ thuộc
* **User Story**:
  > **Là một** Người chăm sóc trong gia đình (Caregiver),  
  > **Tôi muốn** kết nối và quản lý hồ sơ, đơn thuốc, lịch nhắc uống thuốc thay cho cha mẹ già hoặc con nhỏ,  
  > **Để** người thân không dùng điện thoại thông minh vẫn được theo dõi và chăm sóc y tế chu đáo.
* **Ánh xạ**: `UC17` | `BR-FAM-003`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Xác nhận quyền đại diện)**: Quyền chăm sóc đại diện (`can_manage`) chỉ kích hoạt khi được người dùng hoặc người đại diện bấm chấp thuận.
  - [ ] **AC2 (Minh bạch nhật ký)**: Người chăm sóc có thể tạo lịch và bấm uống thay; tên người thực hiện được ghi chú rõ ràng trong nhật ký dùng thuốc.

#### US-FAM-002: Tham gia Nhiều Nhóm Gia đình & Quản lý Tủ thuốc chung
* **User Story**:
  > **Là một** Người dùng có nhiều mối quan hệ gia đình (Gia đình nhỏ, Gia đình nội/ngoại),  
  > **Tôi muốn** tham gia vào nhiều nhóm gia đình tại tab Gia đình (`Family`) và truy cập Tủ thuốc chung của từng nhóm,  
  > **Để** cùng các thành viên theo dõi, bổ sung và chia sẻ nguồn thuốc dùng chung của cả nhà một cách thuận tiện.
* **Ánh xạ**: `UC16` | `BR-FAM-001`, `BR-FAM-005`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Chuyển đổi linh hoạt)**: Màn hình danh sách gia đình hiển thị tất cả các nhóm người dùng đã tham gia; bấm vào nhóm nào sẽ mở không gian và Tủ thuốc chung (`Shared Medicine Cabinet`) của riêng nhóm đó.
  - [ ] **AC2 (Quyền bình đẳng)**: Mọi thành viên trong nhóm gia đình đều có thể xem, thêm thuốc mới, điều chỉnh bộ đếm tồn kho `[-] / [+]` trên thẻ thuốc dùng chung.
  - [ ] **AC3 (Độc lập tủ thuốc cá nhân)**: Tủ thuốc chung gia đình hoàn toàn độc lập với Tủ thuốc cá nhân (ở tab Sức khỏe), không bị hòa lẫn dữ liệu.

#### US-ALT-001: Nhận Cảnh báo khi Người thân Quên 2 Cữ Liên tiếp
* **User Story**:
  > **Là một** Người chăm sóc (Caregiver),  
  > **Tôi muốn** nhận thông báo đẩy khẩn cấp ngay khi người thân bỏ lỡ 2 cữ thuốc liên tiếp,  
  > **Để** tôi kịp thời gọi điện kiểm tra tình trạng sức khỏe và nhắc nhở người thân uống thuốc.
* **Ánh xạ**: `UC18` | `BR-ALT-001`, `BR-ALT-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Kích hoạt FCM Push)**: Khi người thân ghi nhận 2 cữ thuốc chuyển sang `Missed` liên tiếp, hệ thống gửi thông báo đẩy khẩn cấp đến máy Người chăm sóc.
  - [ ] **AC2 (Chống spam Cooldown)**: Áp dụng khoảng cách chờ tối thiểu 4 giờ giữa các lần phát cảnh báo tự động.
  - [ ] **AC3 (Phím gọi nhanh)**: Chạm vào thông báo mở màn hình giám sát kèm nút gọi điện thoại trực tiếp cho người thân.

---

### 7. Phân hệ Trợ lý Sức khỏe AI & An toàn Dữ liệu

#### US-AI-001: Cấp quyền Dữ liệu theo Phiên 24 Giờ cho AI
* **User Story**:
  > **Là một** Bệnh nhân quan tâm đến bảo mật quyền riêng tư,  
  > **Tôi muốn** chủ động chọn dữ liệu nào Trợ lý AI được phép đọc trong phiên làm việc 24 giờ,  
  > **Để** dữ liệu y tế cá nhân của tôi được bảo vệ tối đa và không bị khai thác ngoài ý muốn.
* **Ánh xạ**: `UC19` | `BR-AI-001`, `BR-AI-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Mặc định tắt)**: Màn hình cấp quyền mở ra với các lựa chọn phạm vi dữ liệu mặc định ở trạng thái TẮT (Privacy by Default).
  - [ ] **AC2 (Hết hạn 24h)**: Quyền đọc dữ liệu tự động hết hạn sau đúng 24 giờ (`ExpiresAt`), phiên sau bắt buộc hỏi lại.
  - [ ] **AC3 (Khuyến nghị y khoa)**: 100% câu trả lời của AI đều kèm thông điệp khuyến nghị tham khảo ý kiến bác sĩ chuyên môn.

---

### 8. Phân hệ Tư vấn Bác sĩ & Diễn đàn Y tế

#### US-MSG-001: Chia sẻ Thẻ Đơn thuốc trong Chat với Bác sĩ
* **User Story**:
  > **Là một** Bệnh nhân,  
  > **Tôi muốn** đính kèm thẻ đơn thuốc thu gọn vào cuộc trò chuyện riêng với Bác sĩ,  
  > **Để** Bác sĩ nắm rõ loại thuốc tôi đang dùng và tư vấn chính xác mà không xem được các bệnh án riêng tư khác.
* **Ánh xạ**: `UC20` | `BR-DOC-001`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Thẻ đơn trực quan)**: Khi người dùng chọn đính kèm, thẻ đơn thuốc hiển thị trực quan ngay trong bong bóng chat.
  - [ ] **AC2 (Khoanh vùng dữ liệu)**: Bác sĩ chỉ có quyền đọc nội dung của đơn thuốc được đính kèm đó, không xem được hồ sơ bệnh án tổng thể.

---

### 9. Phân hệ Quản trị Hệ thống (Admin Web)

#### US-ADM-001: Xét duyệt Chứng chỉ Hành nghề Bác sĩ
* **User Story**:
  > **Là một** Quản trị viên hệ thống (Admin),  
  > **Tôi muốn** xem ảnh chứng chỉ gốc và phê duyệt hoặc từ chối hồ sơ kèm lý do cụ thể,  
  > **Để** bảo đảm 100% bác sĩ tư vấn trên nền tảng đều có chứng chỉ hành nghề hợp pháp.
* **Ánh xạ**: `UC22` | `BR-ADM-001`, `BR-DOC-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Phê duyệt)**: Bấm phê duyệt hồ sơ hợp lệ $\rightarrow$ tài khoản bác sĩ chuyển sang `verified` và xuất hiện Huy hiệu Bác sĩ Chuyên khoa.
  - [ ] **AC2 (Bắt buộc lý do từ chối)**: Bấm từ chối mà để trống lý do $\rightarrow$ hệ thống chặn thao tác và yêu cầu nhập lý do chi tiết gửi cho bác sĩ.

#### US-ADM-002: Khóa Tài khoản Vi phạm & Thu hồi Phiên Tức thì
* **User Story**:
  > **Là một** Quản trị viên hệ thống (Admin),  
  > **Tôi muốn** khóa tài khoản người dùng vi phạm quy chuẩn cộng đồng,  
  > **Để** ngăn chặn ngay lập tức hành vi phát tán thông tin sai lệch trên nền tảng.
* **Ánh xạ**: `UC23` | `BR-ADM-002`
* **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - [ ] **AC1 (Thu hồi phiên ngay lập tức)**: Khi khóa tài khoản, toàn bộ JWT Token đưa vào blacklist; phiên đăng nhập trên thiết bị lập tức bị đóng và tự động đăng xuất.
  - [ ] **AC2 (Thông báo rõ ràng)**: Ứng dụng điều hướng về màn hình đăng nhập kèm thông báo tài khoản đã bị khóa bởi quản trị viên.
