# QUYẾT ĐỊNH KIẾN TRÚC HỆ THỐNG (ARCHITECTURE DECISION RECORDS - ADR)

> [!NOTE]
> Tài liệu này ghi nhận toàn bộ các Quyết định Kiến trúc kỹ thuật quan trọng của hệ sinh thái **MediTwin**, mô tả chi tiết bối cảnh, bài toán, quyết định lựa chọn, các giải pháp thay thế đã xem xét và hệ quả kỹ thuật.

---

## ADR-001: Đồng Bộ Ngoại Tuyến & Phân Giải Xung Đột (Offline-First Sync & Conflict Resolution)
* **Trạng thái**: `DEFINED / PLANNED` (Đã phê duyệt thiết kế / Đang triển khai).
* **Bối cảnh**: Ứng dụng di động MediTwin vận hành trong nhiều môi trường mạng chập chờn hoặc không có mạng (bệnh viện, vùng sâu, khi di chuyển). Thao tác ghi nhận nhật ký uống thuốc và kiểm tra tủ thuốc bắt buộc phải hoạt động ngoại tuyến trơn tru $100\%$.
* **Bài toán**: Làm thế nào để đồng bộ các thay đổi ngoại tuyến lên CSDL PostgreSQL trung tâm mà không gây khóa chết bảng (write lock) hoặc làm mất mát dữ liệu?
* **Quyết định**:
  1. Triển khai CSDL cục bộ trên máy bằng SQLite (được mã hóa bảo mật bằng SQLCipher AES-256).
  2. Lưu trữ toàn bộ các thao tác thay đổi (Thêm, Sửa, Xóa) vào bảng hàng đợi cục bộ `sync_change_log`.
  3. Khi có mạng, tiến hành đồng bộ hai chiều theo lô (Batch Sync) và phân giải xung đột:
     - **Ưu tiên mốc thời gian**: Mặc định ưu tiên bản ghi có mốc thời gian cập nhật mới hơn (`updated_at`).
     - **Xác nhận với người dùng**: Đồng thời hiển thị hộp thoại phân giải xung đột trực quan để người dùng trực tiếp đối chiếu và chủ động xác nhận giữ bản ghi cục bộ hay bản ghi trên máy chủ nếu có nhu cầu kiểm soát dữ liệu.
* **Các phương án thay thế đã xem xét**:
  - *Last-Write-Wins (LWW) thuần túy không có xác nhận*: Nguy cơ vô tình ghi đè dữ liệu y tế nhạy cảm khi đồng hồ thiết bị bị lệch hoặc người dùng muốn giữ thao tác ngoại tuyến.
  - *Operational Transformation (OT)*: Bị loại bỏ vì quá phức tạp đối với mô hình dữ liệu quan hệ có cấu trúc.
* **Hệ quả**: Đảm bảo vừa tự động hóa đồng bộ ưu tiên mốc thời gian mới nhất, vừa bảo toàn quyền quyết định tối cao của người dùng đối với các dữ liệu điều trị quan trọng.

---

## ADR-002: Kiểm Soát Ngữ Cảnh Trợ Lý AI Theo Phiên 24 Giờ (Session-Bound AI Context Consent)
* **Trạng thái**: `DEFINED / PLANNED` (Đã phê duyệt thiết kế / Đang triển khai).
* **Bối cảnh**: Dữ liệu hồ sơ bệnh án và đơn thuốc là thông tin cá nhân đặc biệt nhạy cảm. Mô hình ngôn ngữ lớn (LLM) không được phép tự ý quét hoặc lưu trữ vĩnh viễn dữ liệu người dùng.
* **Bài toán**: Làm thế nào để cung cấp ngữ cảnh điều trị (thuốc đang dùng, kết quả xét nghiệm) cho Gemini API trả lời câu hỏi mà không vi phạm quyền riêng tư y tế?
* **Quyết định**:
  1. Bắt buộc hiển thị Cổng cấp quyền (Privacy Consent Bottom Sheet) trước khi người dùng bắt đầu phiên chat mới với AI.
  2. Lưu trữ token cấp quyền theo phiên trong bảng `ai_consents` với thời hạn hiệu lực chính xác **24 giờ** (`ExpiresAt = GrantedAt + 24h`).
  3. Tầng Backend RAG chỉ truy vấn dữ liệu từ PostgreSQL đưa vào prompt ngữ cảnh khi phiên cấp quyền còn hiệu lực và đúng phạm vi người dùng đã tích chọn.
* **Các phương án thay thế đã xem xét**:
  - *Cấp quyền vĩnh viễn (Permanent Access)*: Bị loại bỏ vì vi phạm nguyên tắc "Privacy by Default".
  - *Chạy mô hình LLM on-device trên điện thoại*: Bị loại bỏ vì chip di động không đủ năng lực xử lý tập danh mục Dược lớn một cách nhanh chóng.
* **Hệ quả**: Đảm bảo tuân thủ tuyệt đối quy định bảo vệ dữ liệu cá nhân; người dùng cần thao tác cấp quyền lại mỗi 24 giờ.

---

## ADR-003: Loại Bỏ Module Kiểm Tra Tương Tác Thuốc Tự Động (Removal of Drug Interaction Module)
* **Trạng thái**: `DEPRECATED` (Đã chính thức loại bỏ khỏi phạm vi hệ thống).
* **Bối cảnh**: Ý tưởng ban đầu có đề xuất chức năng tự động phát hiện và cảnh báo tương tác thuốc khi người dùng thêm thuốc vào tủ.
* **Bài toán**: Phân tích tương tác thuốc đòi hỏi CSDL tương tác dược lâm sàng có bản quyền y tế chuyên sâu, tiềm ẩn rủi ro pháp lý và trách nhiệm đạo đức rất cao nếu cảnh báo sai hoặc bỏ sót tương tác nguy hiểm.
* **Quyết định**:
  1. Loại bỏ hoàn toàn module kiểm tra tương tác thuốc tự động (`DRUG_INTERACTION`) khỏi phạm vi dự án.
  2. Định hướng lại Cơ sở dữ liệu Dược (`Drug Database`) thuần túy phục vụ việc chuẩn hóa tên thuốc, hỗ trợ gợi ý và đối soát mờ (Fuzzy Search Trigram) khi quét ảnh OCR đơn thuốc.
  3. Mọi thắc mắc về tương tác dược lý được hệ thống khuyến cáo hỏi trực tiếp ý kiến Bác sĩ / Dược sĩ trên Diễn đàn hoặc phòng chat tư vấn 1-1.
* **Các phương án thay thế đã xem xét**:
  - *Tích hợp API tương tác thuốc của bên thứ ba*: Bị loại bỏ vì chi phí bản quyền quốc tế quá cao và không tương thích hoàn toàn với danh mục biệt dược tại Việt Nam.
* **Hệ quả**: Triệt tiêu rủi ro pháp lý y khoa; đơn giản hóa kiến trúc tra cứu CSDL.

---

## ADR-004: Phân Tách CSDL Vật Lý & Tham Chiếu Logic (Decoupled Database Architecture)
* **Trạng thái**: `PLANNED` (Đã phê duyệt thiết kế / Đang triển khai).
* **Bối cảnh**: CSDL Hệ thống lưu thông tin người dùng có tính động cao và nhạy cảm. CSDL Dược lưu danh mục thuốc quốc gia có tính ổn định cao và là dữ liệu dùng chung.
* **Bài toán**: Việc tạo khóa ngoại cứng (Foreign Key) hoặc lệnh SQL JOIN trực tiếp giữa 2 cơ sở dữ liệu sẽ ép buộc chúng phải đặt trên cùng một máy chủ vật lý, hạn chế khả năng mở rộng phân tán.
* **Quyết định**:
  1. Tách biệt vật lý hoàn toàn giữa System DB và Drug DB.
  2. System DB chỉ lưu trường `drug_id` (dạng chuỗi) như một tham chiếu logic, không tạo khóa ngoại vật lý sang Drug DB.
  3. Tầng Backend API đảm nhiệm vai trò kết hợp dữ liệu (Hydration Pattern): Đọc dữ liệu từ System DB, gom danh sách `drug_id`, truy vấn sang Drug DB và gộp thành payload JSON hoàn chỉnh trả về cho Client.
* **Các phương án thay thế đã xem xét**:
  - *SQL JOIN trực tiếp trên 1 CSDL duy nhất*: Bị loại bỏ vì gắn chặt CSDL người dùng với CSDL danh mục thuốc dùng chung.
* **Hệ quả**: Cho phép mở rộng và sao lưu độc lập 2 CSDL; tầng Backend API cần xử lý thêm logic tổng hợp dữ liệu.

---

## ADR-005: Quản Lý Phiên Bản Danh Mục Dược SCD Type 2 (Slowly Changing Dimensions)
* **Trạng thái**: `PLANNED` (Đã phê duyệt thiết kế / Đang triển khai).
* **Bối cảnh**: Thông tin đăng ký thuốc, dạng bào chế và hoạt chất có thể được cơ quan quản lý cập nhật thay đổi theo thời gian, tuy nhiên các đơn thuốc đã kê trong quá khứ của người bệnh bắt buộc phải giữ nguyên tính xác thực lịch sử.
* **Bài toán**: Cập nhật trực tiếp (`UPDATE`) sẽ ghi đè thuộc tính cũ, làm sai lệch hồi tố thông tin thuốc của các đơn thuốc kê trước đó.
* **Quyết định**:
  1. Áp dụng kỹ thuật Slowly Changing Dimensions (SCD Type 2) trong CSDL Dược.
  2. Bổ sung các cột `valid_from`, `valid_to` và `is_current` trên bảng thuốc để quản lý thời gian hiệu lực của từng phiên bản dữ liệu.
* **Các phương án thay thế đã xem xét**:
  - *Ghi đè trực tiếp lên dòng dữ liệu cũ*: Bị loại bỏ vì phá hủy tính toàn vẹn và khả năng kiểm toán lịch sử điều trị.
* **Hệ quả**: Bảo toàn $100\%$ tính toàn vẹn của hồ sơ bệnh án cũ; dung lượng bảng danh mục thuốc sẽ tăng dần theo số lần cập nhật phiên bản.
