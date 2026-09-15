# TỔNG QUAN DỰ ÁN MEDITWIN

> [!IMPORTANT]
> **Định vị cốt lõi của Dự án**: MediTwin là **Nền tảng Quản lý và Nhắc nhở sử dụng thuốc thông minh cho Cá nhân và Gia đình** (*Smart Medication Management Platform for Individuals and Families*), vận hành theo mô hình dữ liệu định hướng (*Data-Driven Health*). Trọng tâm nghiệp vụ của hệ thống là **Quản lý thuốc, Tự động hóa lịch nhắc, Theo dõi tuân thủ điều trị (Adherence Tracking) và Phối hợp chăm sóc gia đình**.
> Mọi tài liệu thiết kế, yêu cầu nghiệp vụ, kiến trúc dữ liệu và phát triển ứng dụng cần phải tuân thủ và đối soát theo tài liệu nguồn [00-tai-lieu-chuan-du-an.md](file:///d:/AISC26/docs/00-tai-lieu-chuan-du-an.md).

---

## 1. Bối cảnh & Bài toán Thực tế (Background & Problem Statement)

### 1.1. Bối cảnh thị trường & Xu hướng già hóa
* **Già hóa dân số tại Việt Nam**: Theo Tổng cục Thống kê (2024), Việt Nam hiện có khoảng **14,2 triệu người từ 60 tuổi trở lên** và dự báo sẽ đạt gần **18 triệu người vào năm 2030**. Nhóm người cao tuổi và bệnh nhân mắc bệnh không lây nhiễm (NCDs - tăng huyết áp, đái tháo đường, tim mạch) thường phải điều trị dài hạn và sử dụng đồng thời từ 3–6 loại thuốc mỗi ngày.
* **Gia tăng bệnh lý lối sống ở người trẻ**: Áp lực công việc và lối sống hiện đại khiến tỷ lệ người trong độ tuổi lao động mắc các bệnh mạn tính sớm ngày càng tăng, dẫn đến nhu cầu cao về các công cụ ghi nhớ lịch uống thuốc tự động và tra cứu hướng dẫn sử dụng thuốc tin cậy.
* **Quy mô Chăm sóc Sức khỏe số**: Thị trường Telehealth và Quản lý sức khỏe số Đông Nam Á đạt **8,07 tỷ USD vào năm 2024** và dự kiến tăng trưởng kép **18,1% (CAGR 2025–2030)**, trong đó mảng số hóa quản lý dược phẩm và hỗ trợ tuân thủ điều trị tại nhà đóng vai trò then chốt.

### 1.2. Nhu cầu xã hội cấp thiết
1. **Nhu cầu quản lý thuốc tập trung & chống quên/nhầm liều**: Người bệnh và người thân cần một công cụ số hóa giúp lưu trữ danh mục thuốc đang uống, hạn sử dụng, hướng dẫn sử dụng và tự động tạo lịch nhắc nhở chính xác theo từng bữa ăn/khung giờ.
2. **Nhu cầu phối hợp chăm sóc trong gia đình (Caregiver Collaboration)**: Con cái đi làm xa cần theo dõi được việc uống thuốc hàng ngày của cha mẹ già hoặc trẻ nhỏ ở nhà; cần nhận được cảnh báo tức thời khi người thân bỏ lỡ cữ thuốc quan trọng.
3. **Nhu cầu giảm tải nhập liệu thủ công**: Người cao tuổi và người bận rộn gặp khó khăn khi phải gõ từng tên thuốc phức tạp; họ cần công nghệ OCR thông minh quét nhanh đơn thuốc từ bệnh viện/phòng khám.
4. **Nhu cầu tiếp cận tri thức dược chuẩn xác**: Cần nguồn giải thích công dụng, cách bảo quản và hướng dẫn sử dụng thuốc chính thống, loại bỏ thông tin sai lệch trên mạng xã hội.

### 1.3. Thực trạng & Bài toán cần giải quyết
* **Thực trạng**: Thông tin thuốc hiện nay vẫn tồn tại phân tán dưới dạng đơn thuốc giấy, vỏ hộp thuốc hoặc ghi nhớ cảm tính. Việc quên uống thuốc, uống sai liều, tự ý ngưng thuốc hoặc uống thuốc quá hạn vẫn diễn ra phổ biến (tỷ lệ không tuân thủ điều trị mạn tính tại nhà ước tính lên tới 50%).
* **Bài toán cần giải quyết**: Xây dựng một nền tảng quản lý dữ liệu thuốc có khả năng **chuẩn hóa từ ảnh chụp đơn thuốc**, **thiết lập lịch trình thông minh hoạt động Offline-First**, **đo lường định lượng chuỗi ngày tuân thủ (Adherence Streak)** và **kết nối giám sát gia đình theo thời gian thực**.

---

## 2. Mục tiêu Nghiệp vụ (Business Goals)

* **G-01: Số hóa & Chuẩn hóa dữ liệu thuốc đầu vào**: Cho phép quét đơn thuốc bằng OCR và đối soát với Cơ sở dữ liệu Dược phẩm chuẩn hóa (Cục Quản lý Dược, WHO ATC) với độ chính xác trích xuất $P \ge 98\%$ và khả năng truy vết nguồn gốc đạt $100\%$.
* **G-02: Tự động hóa Lịch nhắc & Hoạt động Offline-First**: Đảm bảo $100\%$ các thông báo nhắc thuốc được kích hoạt đúng giờ ngay cả khi thiết bị di động không có kết nối Internet (thông qua SQLite cục bộ).
* **G-03: Nâng cao tỷ lệ Tuân thủ điều trị (Adherence)**: Trực quan hóa nhật ký uống thuốc (Đã uống, Bỏ lỡ) và tạo động lực duy trì điều trị thông qua Chỉ số tuân thủ (%) và Chuỗi ngày tuân thủ liên tục (*Adherence Streak*).
* **G-04: Giám sát Gia đình & Cảnh báo an toàn (Caregiver Alert)**: Tự động phát thông báo khẩn cấp đến người chăm sóc khi người bệnh phụ thuộc bỏ lỡ 2 liều thuốc liên tiếp.
* **G-05: Hỗ trợ thông tin thuốc an toàn bằng Trợ lý AI**: Cung cấp giải thích công dụng, cách dùng và bảo quản thuốc từ dữ liệu chuẩn hóa, áp dụng cơ chế cấp quyền theo phiên chat (Privacy by Default) và luôn tuân thủ nguyên tắc không tự chẩn đoán y khoa.

---

## 3. Các bên liên quan (Stakeholders)

| Phân nhóm | Thực thể / Vai trò | Trách nhiệm & Mối quan tâm chính |
| :--- | :--- | :--- |
| **Đội ngũ Phát triển** | **Nhóm MediXinh** (AISC'26 - UIT) | Trưởng nhóm: Lê Thị Thanh Tiền (24521769). Thành viên: Phạm Tuấn Hải, Nguyễn Trần Thủy Tiên, Đoàn Thị Thùy Trang, Nguyễn Tuấn Vũ. Chịu trách nhiệm thiết kế, lập trình và vận hành hệ thống. |
| **Đơn vị Tổ chức** | **Ban tổ chức AISC'26** (Khoa HTTT - UIT) | Đánh giá tính khả thi, giá trị ứng dụng thực tiễn và mô hình dữ liệu Data-Driven Business của đề tài. |
| **Người dùng Cuối** | **Bệnh nhân & Hộ gia đình** | Sử dụng ứng dụng di động để quản lý tủ thuốc, nhận nhắc nhở uống thuốc và theo dõi sức khỏe người thân. |
| **Chuyên gia Y tế** | **Bác sĩ & Dược sĩ đã xác thực** | Tham gia kiểm duyệt thông tin y khoa cộng đồng, giải đáp thắc mắc về thuốc và tư vấn 1-1 khi được yêu cầu. |
| **Cơ quan Quản lý** | **Cục Quản lý Dược - Bộ Y Tế** | Cung cấp nguồn dữ liệu chuẩn về danh mục thuốc lưu hành, số đăng ký và hoạt chất làm căn cứ đối soát Drug Database. |
| **Quản trị Hệ thống** | **System Administrator (Admin)** | Phê duyệt chứng chỉ hành nghề của bác sĩ, quản trị danh mục thuốc hệ thống và kiểm duyệt nội dung cộng đồng. |

---

## 4. Đối tượng Sử dụng & Chân dung Người dùng (Target Users & Personas)

### 4.1. Nhóm đối tượng chính
1. **Người dùng cá nhân / Bệnh nhân (Patient)**: Bệnh nhân mạn tính, người đang trong đợt điều trị cấp tính cần nhắc giờ uống thuốc chính xác và tự quản lý tủ thuốc cá nhân trên ứng dụng `MediTwinUI`.
2. **Người quản lý gia đình / Người chăm sóc (Family Manager / Caregiver)**: Thành viên quán xuyến tủ thuốc chung, thiết lập lịch uống thuốc hộ cho người thân và nhận cảnh báo khi có người quên thuốc trên ứng dụng `MediTwinUI`.
3. **Người phụ thuộc (Dependent)**: Trẻ em, người cao tuổi không dùng smartphone hoặc suy giảm trí nhớ; được Người chăm sóc quản lý hộ toàn bộ lịch trình.
4. **Bác sĩ Chuyên môn (Verified Doctor)**: Chuyên gia y tế có chứng chỉ hành nghề, tư vấn trực tiếp 1-1 với bệnh nhân và trả lời bài viết diễn đàn y tế trên ứng dụng `AdminDoctorUI` (Mobile).
5. **Quản trị viên Hệ thống (System Admin)**: Nhân sự vận hành xét duyệt chứng chỉ bác sĩ, quản lý tài khoản và giám sát hệ thống trên trang Quản trị Web `AdminDoctorUI/admin_web`.

### 4.2. Chân dung người dùng điển hình (Personas)
1. **Chị Mai (34 tuổi) - Người Quản lý Gia đình (Family Manager)**:
   - *Nhu cầu*: Quản lý lịch uống thuốc cho mẹ già 65 tuổi (bị tăng huyết áp) và con nhỏ 4 tuổi.
   - *Điểm đau (Pain points)*: Thường xuyên quên số lượng thuốc còn lại trong nhà; khó kiểm tra xem mẹ ở quê đã uống thuốc đúng giờ hay chưa.
2. **Bác Hùng (65 tuổi) - Thành viên Phụ thuộc (Dependent)**:
   - *Nhu cầu*: Nhận chuông báo nhắc giờ uống thuốc to, rõ ràng; giao diện trực quan, cỡ chữ lớn; hỗ trợ hỏi nhanh công dụng thuốc bằng giọng nói/trợ lý ảo.
   - *Điểm đau (Pain points)*: Mắt kém khó đọc chữ nhỏ trên vỏ hộp thuốc; hay quên cữ thuốc; gặp khó khăn khi gõ chữ phức tạp trên điện thoại.
3. **Bác sĩ Trí (40 tuổi) - Bác sĩ Chuyên môn (Verified Doctor)**:
   - *Nhu cầu*: Giải đáp thắc mắc cộng đồng để xây dựng uy tín chuyên môn; tư vấn riêng 1-1 an toàn khi bệnh nhân chia sẻ thông tin đơn thuốc.
   - *Điểm đau (Pain points)*: Lo ngại rủi ro pháp lý nếu tư vấn khi không thấy thông tin đơn thuốc; quá tải trước các yêu cầu chat tự do thiếu bảo mật.

---

## 5. Phạm vi Nghiệp vụ (Business Scope)

Hệ thống phân định rõ **3 Phân vùng Dữ liệu & Nghiệp vụ**:

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│                            HỆ SINH THÁI MEDITWIN                            │
├───────────────────────────────┬─────────────────────────────┬───────────────┤
│ 1. PHÂN VÙNG CÁ NHÂN          │ 2. PHÂN VÙNG GIA ĐÌNH       │ 3. CHUYÊN GIA │
│    (Private Data Zone)        │    (Shared Family Zone)     │    & CỘNG ĐỒNG│
├───────────────────────────────┼─────────────────────────────┼───────────────┤
│ • Tủ thuốc cá nhân            │ • Tủ thuốc chung gia đình   │ • Trợ lý AI   │
│ • Quét OCR & Lưu đơn thuốc    │ • Phân quyền quản lý        │   (RAG 24h)   │
│ • Lịch trình & Giờ uống thuốc │ • Lịch thuốc người phụ thuộc│ • Diễn đàn    │
│ • Nhật ký Intake Log          │ • Cảnh báo Caregiver Alert  │   hỏi đáp     │
│ • Thống kê Adherence Streak   │ • Giám sát tuân thủ từ xa   │ • Chat Bác sĩ │
└───────────────────────────────┴─────────────────────────────┴───────────────┘
```

### 5.1. Thuộc phạm vi hệ thống (In-Scope)
1. **Phân hệ Quản lý Thuốc & Tủ thuốc**: Danh mục thuốc chuẩn, thuốc tự nhập (`IsCustomDrug`), bộ đếm tồn kho nhanh, tự động trừ lùi khi xác nhận uống thuốc, cảnh báo hết hạn và hết thuốc.
2. **Phân hệ Quản lý Đơn thuốc & OCR**: Lưu đơn thuốc khám bệnh, quét ảnh đơn thuốc tự động điền form, quy trình kiểm duyệt bắt buộc (Human-in-the-loop) trước khi lưu.
3. **Phân hệ Lịch trình & Báo thức Ngoại tuyến**: Cấu hình giờ uống theo bữa ăn, báo thức chính xác (Exact Alarm) ngoại tuyến trên máy, nhắc lại (Snooze tối đa 3 lần).
4. **Phân hệ Nhật ký & Tuân thủ**: Ghi nhận trạng thái uống thuốc (*Taken, Taken Late, Missed, Skipped*), đo lường tỷ lệ tuân thủ điều trị, tính chuỗi ngày liên tục (*Adherence Streak*).
5. **Phân hệ Nhóm Gia đình & Cảnh báo Khẩn cấp**: Tủ thuốc chung gia đình, quản lý người phụ thuộc, cảnh báo khẩn cấp đến người chăm sóc khi người thân bỏ lỡ 2 cữ liên tiếp.
6. **Phân hệ Trợ lý Sức khỏe AI & Tư vấn Bác sĩ**: Hỏi đáp hướng dẫn thuốc với AI (cấp quyền phiên 24h), phòng chat tư vấn 1-1 với bác sĩ kèm chia sẻ Thẻ Đơn thuốc.
7. **Phân hệ Quản trị Web**: Cổng duyệt bác sĩ (kèm lý do bắt buộc khi từ chối), quản lý khóa/mở khóa tài khoản người dùng vi phạm.

### 5.2. Ngoài phạm vi hệ thống / Quyết định loại bỏ (Out-of-Scope)
* ❌ **Không tự động chẩn đoán bệnh lý thay Bác sĩ**: Hệ thống chỉ giải thích thông tin thuốc và hỗ trợ ghi nhớ, không đưa ra kết luận chẩn đoán bệnh.
* ❌ **Loại bỏ tính năng Tương tác thuốc tự động (`DEPRECATED`)**: Theo quyết định kiến trúc [ADR-003](file:///d:/AISC26/docs/05-kien-truc/adr.md#adr-003-loai-bo-module-kiem-tra-tuong-tac-thuoc-tu-dong), hệ thống không tự ý đưa ra kết luận tương tác dược lý mà hướng dẫn người dùng hỏi ý kiến bác sĩ/dược sĩ.
* ❌ **Không hỗ trợ Mua bán thuốc & Cổng thanh toán trực tuyến**: MediTwin không phải sàn thương mại điện tử dược phẩm, không tích hợp đặt hàng hay giao vận thuốc.
* ❌ **Không thay thế Hệ thống Bệnh án điện tử (EMR/HIS) của Bệnh viện**: Hệ thống tập trung tối đa vào quản lý thuốc tại nhà của cá nhân và hộ gia đình.

---

## 6. Tiềm năng Mở rộng trong Tương lai (Future Vision)
* **Hệ thống Cảnh báo Tương tác thuốc (Drug-Drug Interaction Alert)**: Nghiên cứu tích hợp Cơ sở dữ liệu Tương tác Dược lâm sàng chuyên sâu (được kiểm duyệt và chứng nhận bởi cơ quan y tế) để tự động phát hiện, cảnh báo mức độ tương tác bất lợi giữa các hoạt chất/biệt dược khi người dùng thêm thuốc vào tủ hoặc quét đơn thuốc mới.
* **Liên kết Nhà thuốc & Đơn thuốc Điện tử Quốc gia**: Tự động tiếp nhận đơn thuốc điện tử có mã định danh liên thông từ Bộ Y Tế.
* **Mô hình Dự báo Nguy cơ Quên thuốc bằng Machine Learning**: Phân tích hành vi lịch sử để tối ưu hóa thời điểm gửi nhắc nhở phù hợp với nhịp sinh học của từng cá nhân.
