# Tổng Quan Nghiệp Vụ - Nền tảng MediTwin

> [!IMPORTANT]
> **Định vị cốt lõi của Dự án**: MediTwin là **Nền tảng Quản lý và Nhắc nhở sử dụng thuốc thông minh cho Cá nhân và Gia đình** (*Smart Medication Management Platform for Individuals and Families*), vận hành theo mô hình dữ liệu định hướng (*Data-Driven Health*). Trọng tâm nghiệp vụ của hệ thống là **Quản lý thuốc, Tự động hóa lịch nhắc, Theo dõi tuân thủ điều trị (Adherence Tracking) và Phối hợp chăm sóc gia đình**.

---

## 1. Bối cảnh & Vấn đề Thực tế (Background & Problem Statement)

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

### 1.4. Đối tượng phục vụ (Target Users)
1. **Người dùng cá nhân / Bệnh nhân (Patient)**: Bệnh nhân mạn tính, người đang trong đợt điều trị cấp tính cần nhắc giờ uống thuốc chính xác và tự quản lý tủ thuốc cá nhân.
2. **Người quản lý gia đình / Người chăm sóc (Family Manager / Caregiver)**: Thành viên đứng ra quán xuyến tủ thuốc chung gia đình, thiết lập lịch uống thuốc hộ cho người thân và nhận cảnh báo khi có người quên uống thuốc.
3. **Người phụ thuộc (Dependent)**: Trẻ em, người cao tuổi không sử dụng smartphone hoặc không thể tự thao tác ứng dụng, được người chăm sóc quản lý hộ toàn bộ lịch trình.
4. **Bác sĩ / Dược sĩ tư vấn (Verified Doctor)**: Tham gia giải đáp thắc mắc về cách dùng thuốc trên diễn đàn và hỗ trợ tư vấn chuyên môn khi được người dùng chủ động chia sẻ thẻ đơn thuốc.

---

## 2. Mục tiêu Nghiệp vụ (Business Goals)

* **G-01: Số hóa & Chuẩn hóa dữ liệu thuốc đầu vào**: Cho phép quét đơn thuốc bằng OCR và đối soát với Cơ sở dữ liệu Dược phẩm chuẩn hóa (Cục Quản lý Dược, WHO ATC) với độ chính xác trích xuất $P \ge 98\%$ và khả năng truy vết nguồn gốc đạt $100\%$.
* **G-02: Tự động hóa Lịch nhắc & Hoạt động Offline-First**: Đảm bảo $100\%$ các thông báo nhắc thuốc được kích hoạt đúng giờ ngay cả khi thiết bị di động không có kết nối Internet (thông qua SQLite cục bộ).
* **G-03: Nâng cao tỷ lệ Tuân thủ điều trị (Adherence)**: Trực quan hóa nhật ký uống thuốc (Đã uống, Uống trễ, Bỏ lỡ) và tạo động lực duy trì điều trị thông qua Chỉ số tuân thủ (%) và Chuỗi ngày tuân thủ liên tục (*Adherence Streak*).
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

## 4. Phạm vi Nghiệp vụ (Business Scope)

Hệ thống phân định rõ **3 Phân vùng Dữ liệu & Nghiệp vụ**:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            HỆ SINH THÁI MEDITWIN                            │
├───────────────────────────────┬─────────────────────────────┬───────────────┤
│ 1. PRIVATE DATA ZONE          │ 2. SHARED FAMILY ZONE       │ 3. EXPERT &   │
│    (Phân vùng Cá nhân)        │    (Phân vùng Gia đình)     │    COMMUNITY  │
├───────────────────────────────┼─────────────────────────────┼───────────────┤
│ • Tủ thuốc cá nhân            │ • Tủ thuốc chung gia đình   │ • Trợ lý AI   │
│ • Quét OCR & Lưu đơn thuốc    │ • Phân quyền quản lý        │   (RAG 24h)   │
│ • Lịch trình & Giờ uống thuốc │ • Lịch thuốc người phụ thuộc│ • Diễn đàn    │
│ • Nhật ký Intake Log          │ • Cảnh báo Caregiver Alert  │   hỏi đáp     │
│ • Thống kê Adherence Streak   │ • Giám sát tuân thủ từ xa   │ • Chat Bác sĩ │
└───────────────────────────────┴─────────────────────────────┴───────────────┘
```

### 4.1. Thuộc phạm vi hệ thống (In-Scope)
1. **Phân hệ Quản lý Thuốc & Tủ thuốc**:
   - Quản lý danh mục thuốc cá nhân và tủ thuốc gia đình dùng chung.
   - Theo dõi số lượng tồn kho (`Quantity`), đơn vị tính và hạn sử dụng (`ExpiryDate`).
   - Tự động trừ tồn kho khi người dùng xác nhận đã uống thuốc.
   - Cảnh báo thuốc sắp hết liều hoặc thuốc đã quá hạn sử dụng.
2. **Phân hệ Quản lý Đơn thuốc & Số hóa OCR**:
   - Chụp ảnh đơn thuốc, tự động nhận diện tên thuốc, hàm lượng, số lượng, liều dùng.
   - Quy trình kiểm duyệt Human-in-the-loop: Bắt buộc người dùng kiểm tra và xác nhận trước khi lưu.
   - Đối soát tên thuốc với Cơ sở dữ liệu Dược phẩm chuẩn hóa (Fuzzy Search Trigram).
3. **Phân hệ Lịch trình, Nhắc nhở & Tuân thủ (Core Engine)**:
   - Thiết lập lịch uống thuốc linh hoạt (hàng ngày, cách ngày, theo chu kỳ, theo đơn thuốc).
   - Đẩy thông báo nhắc nhở chuẩn xác tại các khung giờ cài đặt (hỗ trợ nhắc Offline).
   - Ghi nhận trạng thái uống thuốc thực tế: *Đã uống (Taken), Uống trễ (Taken Late), Bỏ lỡ (Missed), Bỏ qua (Skipped)*.
   - Tính toán Chỉ số tuân thủ (%) và Chuỗi ngày tuân thủ liên tục (*Adherence Streak*).
4. **Phân hệ Chăm sóc Gia đình & Cảnh báo Người thân**:
   - Tạo nhóm gia đình, mời thành viên tham gia qua mã mời/email.
   - Quản lý hồ sơ người phụ thuộc (Dependent - trẻ em, người già) qua cơ chế đại diện `CanManage`.
   - Cơ chế **Caregiver Alert**: Tự động gửi thông báo khẩn cấp đến người chăm sóc khi người bệnh bỏ lỡ 2 liều thuốc liên tiếp.
5. **Phân hệ Trợ lý AI Hướng dẫn Thuốc & Diễn đàn Chuyên môn**:
   - Trợ lý AI giải thích hướng dẫn sử dụng, liều dùng tham khảo và lưu ý bảo quản thuốc.
   - Cơ chế bảo mật phiên (Privacy by Default): Người dùng chủ động chọn cấp quyền dữ liệu cho AI trong vòng 24 giờ.
   - Diễn đàn hỏi đáp y tế cộng đồng có gắn huy hiệu kiểm chứng của Bác sĩ.

### 4.2. Ngoài phạm vi hệ thống / Loại bỏ (Out-of-Scope)
* ❌ **Không tự động chẩn đoán bệnh lý thay Bác sĩ**: Hệ thống chỉ giải thích thông tin thuốc và hỗ trợ ghi nhớ, không đưa ra kết luận chẩn đoán bệnh.
* ❌ **Loại bỏ tính năng Tương tác thuốc tự động (`DEPRECATED`)**: Nhằm đảm bảo an toàn y khoa tuyệt đối và tránh cảnh báo sai lệch, hệ thống không tự ý đưa ra kết luận tương tác dược lý mà hướng dẫn người dùng hỏi ý kiến bác sĩ/dược sĩ.
* ❌ **Không hỗ trợ Mua bán thuốc & Cổng thanh toán trực tuyến**: MediTwin không phải sàn thương mại điện tử dược phẩm, không tích hợp đặt hàng hay giao vận thuốc.
* ❌ **Không thay thế Hệ thống Bệnh án điện tử (EMR/HIS) của Bệnh viện**: Hệ thống tập trung tối đa vào quản lý thuốc tại nhà của cá nhân và hộ gia đình.

---

## 5. Tiềm năng Mở rộng trong Tương lai (Future Vision)
* **Kết nối Thiết bị Hộp chia thuốc thông minh (Smart Pillbox)**: Tự động phát hiện mở nắp hộp thuốc để đồng bộ dữ liệu Intake Log qua Bluetooth/IoT.
* **Liên kết Nhà thuốc & Đơn thuốc Điện tử Quốc gia**: Tự động tiếp nhận đơn thuốc điện tử có mã định danh liên thông từ Bộ Y Tế.
* **Mô hình Dự báo Nguy cơ Quên thuốc bằng Machine Learning**: Phân tích hành vi lịch sử để tối ưu hóa thời điểm gửi nhắc nhở phù hợp với nhịp sinh học của từng cá nhân.
