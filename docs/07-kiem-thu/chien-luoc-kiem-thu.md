# CHIẾN LƯỢC VÀ KẾ HOẠCH KIỂM THỬ (TEST STRATEGY & PLAN - MEDITWIN)

> **Tiến độ 15/10/2026:** đây là kiến trúc/tiêu chí mục tiêu. Kết quả chạy thực tế và phần chưa tích hợp xem [audit toàn hệ thống](../../reports/system-audit-2026-10-15.md); không suy ra nghiệm thu chỉ từ checklist thiết kế.

> [!NOTE]
> Tài liệu này xác định toàn diện chiến lược kiểm thử, mô hình phân tầng, quy trình kiểm thử tự động hóa CI/CD, ma trận điểm ngắt giao diện (responsive breakpoints) và danh mục kịch bản kiểm thử trọng yếu của hệ sinh thái **MediTwin**.

---

## 1. Phân Tầng Kiểm Thử (Testing Pyramid)

Để đảm bảo chất lượng phần mềm và ngăn ngừa lỗi hồi quy (regression), hệ thống MediTwin áp dụng mô hình kim tự tháp kiểm thử 4 tầng:

```mermaid
graph TD
    UnitTest["🧪 1. Kiểm thử Đơn vị (Unit Tests - Dart / Nghiệp vụ)"]
    WidgetTest["🖼️ 2. Kiểm thử Widget (Giao diện & Thành phần)"]
    ResponsiveTest["📱 3. Kiểm thử Thích ứng (Responsive Breakpoints)"]
    IntegrationTest["🔄 4. Kiểm thử Tích hợp (E2E & Đồng bộ Ngoại tuyến)"]
    
    UnitTest --> WidgetTest
    WidgetTest --> ResponsiveTest
    ResponsiveTest --> IntegrationTest
```

### 1.1. Kiểm thử Đơn vị (Unit Tests)
* **Đối tượng**: Domain Entities, Models, DTO, Mappers, Use Cases và Repository interfaces.
* **Nguyên tắc**: Đảm bảo bao phủ 100% logic cho các bộ chuyển đổi, hàm xác thực (validators), chuyển đổi truy vấn SQLite $\leftrightarrow$ Dart Object. Mọi tương tác mạng đều sử dụng Mock Repository để cách ly phản ứng phụ.
* **Trọng tâm kiểm tra**:
  - Thuật toán tính tỷ lệ tuân thủ điều trị theo công thức (`BR-ADH-001`).
  - Thuật toán cộng dồn và đặt lại (reset) chuỗi Streak (`BR-ADH-002`).
  - Vòng đời cữ uống: Chờ uống, Đã uống khi bấm xác nhận trong ngày, và Bỏ lỡ sau 23:59 (`BR-INT-001`).
  - Logic tự động trừ tồn kho tủ thuốc (`BR-MED-003`).

### 1.2. Kiểm thử Widget & Giao diện (Widget Tests)
* **Đối tượng**: Các widget tái sử dụng (ví dụ: `MedicineCard`, `DoctorCard`, `QuantityStepper`, `IntakeActionBar`).
* **Nguyên tắc**: Xác minh cấu trúc hiển thị, bộ kích hoạt trạng thái (state triggers), tương tác cảm ứng và trạng thái rỗng/đang tải/lỗi.
* **Trọng tâm kiểm tra**:
  - Thao tác nút bấm nhanh `[-] [+]` trên stepper thay đổi số lượng tức thì dưới 100ms.
  - Hiển thị huy hiệu cảnh báo (ví dụ: "ĐÃ HẾT HẠN - CẤM UỐNG").
  - Hành vi đóng mở, phản hồi người dùng trên các hộp thoại Bottom Sheet và Dialog.

### 1.3. Kiểm thử Thích ứng & Điểm ngắt (Responsive Tests / Breakpoint Audits)
* **Đối tượng**: Toàn bộ màn hình hoàn chỉnh và các hộp thoại pop-up.
* **Nguyên tắc**: Ép buộc khung nhìn (viewport) kết xuất tại các điểm ngắt cụ thể (từ 320dp đến 1920dp) kết hợp cùng 4 tỷ lệ phóng đại chữ (1.0x, 1.4x, 1.8x, 2.0x).
* **Tiêu chuẩn Zero Overflow**: Toàn bộ lượt chạy kiểm thử phải đạt kết quả **không có bất kỳ ngoại lệ `RenderFlex` nào**, văn bản dài phải tự động xuống dòng hoặc hiển thị dấu ba chấm (`ellipsis`), không được cắt xén nút hành động.

### 1.4. Kiểm thử Tích hợp & Ngoại tuyến (Integration & Offline E2E Tests)
* **Đối tượng**: Toàn bộ luồng thao tác người dùng đầu cuối (End-to-End User Flows).
* **Môi trường**: Thực thi trên thiết bị thật hoặc máy ảo (emulator/simulator).
* **Trọng tâm kiểm tra**:
  - Luồng ngoại tuyến hoàn toàn: Thêm thuốc $\rightarrow$ lên lịch nhắc $\rightarrow$ nhận thông báo báo thức $\rightarrow$ bấm xác nhận cữ $\rightarrow$ tự động trừ tồn kho trong SQLite cục bộ khi ngắt Internet.
  - Luồng khôi phục kết nối: Thiết bị kết nối mạng trở lại $\rightarrow$ SyncEngine quét hàng đợi `sync_change_log` $\rightarrow$ đẩy dữ liệu lên PostgreSQL $\rightarrow$ xóa hàng đợi thành công.
  - Luồng thẩm định bác sĩ: Bác sĩ đăng ký $\rightarrow$ nộp chứng chỉ hành nghề $\rightarrow$ Admin phê duyệt/từ chối trên Web Admin $\rightarrow$ cập nhật trạng thái tài khoản.

---

## 2. Ma Trận Điểm Ngắt & Khả Năng Tiếp Cận (Responsive Matrix & Accessibility)

### 2.1. Ma Trận Điểm Ngắt Màn Hình Chuẩn

Hệ thống bắt buộc phải vượt qua kiểm thử trên 6 phân lớp kích thước màn hình:

| Phân Lớp Khung Nhìn | Điểm Ngắt (Width) | Kích Thước Điển Hình | Mục Tiêu Xác Minh |
| :--- | :---: | :---: | :--- |
| **Mobile Nhỏ (Small)** | **320dp** | 320 x 568 (iPhone SE gen 1) | Giới hạn hẹp nhất; văn bản phải tự co dòng, không tràn viền ngang. |
| **Mobile Chuẩn (Standard)** | **375dp** | 375 x 812 (iPhone X/13 Mini) | Baseline chuẩn chính của giao diện ứng dụng di động. |
| **Mobile Lớn (Large)** | **412dp** | 412 x 892 (Pixel 7, Galaxy S) | Độ giãn layout màn hình lớn, khoảng đệm danh sách. |
| **Tablet Dọc (Portrait)** | **768dp** | 768 x 1024 (iPad Mini / Air) | Bố cục chia cột thích ứng, mở rộng thẻ thuốc. |
| **Tablet Ngang (Landscape)** | **1024dp** | 1024 x 768 (iPad Pro ngang) | Giao diện điều hướng Navigation Rail / Split View. |
| **Desktop Full HD** | **1920dp** | 1920 x 1080 (Màn hình PC/Web) | Khung lưới Dashboard Web Admin, căn chỉnh bảng dữ liệu lớn. |

### 2.2. Kiểm Thử Khả Năng Tiếp Cận (Accessibility Compliance)

* **Tỷ lệ phóng đại cỡ chữ (Text Scale Factors)**: Mọi màn hình và widget phải được xác minh hoạt động mượt mà ở các mức tỷ lệ: `1.0x`, `1.4x`, `1.8x`, và `2.0x`.
* **Kích thước vùng chạm cảm ứng (Touch Targets)**: Toàn bộ nút bấm, biểu tượng tương tác, ô checkbox phải đảm bảo kích thước tối thiểu **$48 \times 48\text{ dp}$**.
* **Thích ứng bàn phím ảo (Keyboard Occlusion)**: Các biểu mẫu nhập liệu khi bật bàn phím ảo phải tự động cuộn hiển thị ô nhập và giữ nguyên vùng nhìn cho nút bấm hành động (Lưu, Hủy), không bị lỗi che khuất.
* **Độ sạch Console**: Quá trình chạy test suite không được ghi nhận bất kỳ cảnh báo layout hoặc ngoại lệ ràng buộc nào.

---

## 3. Quy Trình Kiểm Thử Tự Động Hóa (CI/CD Pipeline)

Mỗi khi mã nguồn mới được đẩy (`push`) hoặc tạo Pull Request (`pull_request`) vào các nhánh `main` hoặc `develop`, hệ thống GitHub Actions tự động kích hoạt pipeline kiểm tra nghiêm ngặt:

```mermaid
graph LR
    PushPR["🚀 Push / Pull Request"] --> CheckEncoding["1. check_encoding.dart\n(UTF-8, No-BOM, LF)"]
    CheckEncoding --> ParallelTest["2. Chạy Song Song"]
    ParallelTest --> MediTwinTest["📱 MediTwinUI:\n- dart format\n- flutter analyze\n- flutter test"]
    ParallelTest --> AdminTest["🖥️ AdminDoctorUI:\n- flutter analyze\n- flutter test (app & admin_web)"]
    MediTwinTest --> QualityGate{"3. Cổng Chất Lượng\n(Zero Tolerance)"}
    AdminTest --> QualityGate
    QualityGate -->|Thất bại| BlockMerge["❌ Chặn Merge PR"]
    QualityGate -->|Thành công| AllowMerge["✅ Cho phép Review & Merge"]
```

1. **Bước 1 - Quét chuẩn mã hóa**:
   - Chạy tập lệnh `dart run scripts/check_encoding.dart`.
   - Bắt buộc 100% tệp tin thuộc định dạng UTF-8 không có BOM, ký tự kết thúc dòng LF.
2. **Bước 2 - Thực thi kiểm thử song song**:
   - **MediTwinUI (Ứng dụng Bệnh nhân)**: Kiểm tra định dạng `dart format --output=none --set-exit-if-changed .`, phân tích tĩnh `flutter analyze --fatal-infos`, và chạy toàn bộ unit/widget tests `flutter test`.
   - **AdminDoctorUI (Ứng dụng Bác sĩ & Web Quản trị)**: Phân tích tĩnh `flutter analyze` và chạy test trên cả thư mục gốc và thư mục `admin_web`.
3. **Quy tắc chặn tuyệt đối (Zero Tolerance Gate)**:
   - Pipeline sẽ lập tức báo đỏ và chặn hoàn toàn việc merge mã nguồn nếu có bất kỳ lỗi cú pháp, cảnh báo phân tích tĩnh hoặc bài test nào thất bại.

---

## 4. Danh Mục Kịch Bản Kiểm Thử Trọng Yếu (RTM Test Scenarios)

| Mã Kịch Bản | Phân Hệ Mục Tiêu | Mô Tả Kịch Bản | Điều Kiện Thao Tác | Tiêu Chuẩn Đạt Kỳ Vọng | Quy Tắc Liên Quan |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TS-MED-001** | Quản lý Tủ thuốc | Thêm thuốc tự nhập ngoài danh mục | Tìm kiếm thuốc không có trong danh mục, nhập thông tin tay và lưu | Tạo bản ghi SQLite với cờ `IsCustomDrug = TRUE`. | `BR-MED-001` |
| **TS-MED-002** | Quản lý Tủ thuốc | Trừ tồn kho tức thì khi uống | Bấm xác nhận uống 1 viên khi tủ thuốc còn 10 viên | Số lượng tồn kho giảm về 9 đơn vị trong thời gian < 100ms. | `BR-MED-003` |
| **TS-MED-003** | Quản lý Tủ thuốc | Cảnh báo hạn sử dụng & tồn kho thấp | Xem chi tiết thuốc có `ExpiryDate` nhỏ hơn ngày hiện tại hoặc tồn kho <2 ngày/<3 liều | Hiển thị huy hiệu đỏ nổi bật: "ĐÃ HẾT HẠN - CẤM UỐNG" hoặc icon cảnh báo tồn kho thấp. | `BR-MED-003` |
| **TS-OCR-001** | Nhập liệu Đơn thuốc | Chỉnh sửa biểu mẫu sau quét OCR | Người dùng quét đơn, sửa lại tên thuốc hoặc liều dùng sai lệch rồi bấm Lưu | Dữ liệu cập nhật chính xác vào SQLite cục bộ và đồng bộ lên máy chủ. | `BR-MED-002` |
| **TS-SCH-001** | Lịch Nhắc Uống | Đăng ký báo thức Exact Alarm | Lưu lịch uống thuốc mới cho 7 ngày tới | Hệ thống đăng ký thành công Exact Alarm lên AlarmManager của HĐH. | `BR-SCH-001` |
| **TS-SCH-002** | Lịch Nhắc Uống | Cảnh báo cữ uống xung đột thời gian | Thêm 2 cữ uống có khoảng cách giờ nhỏ hơn 4 tiếng | Hiển thị banner cảnh báo nguy cơ quá liều trước khi xác nhận. | `BR-SCH-002` |
| **TS-REM-001** | Nhắc Nhở Ngoại Tuyến | Phát chuông báo giờ khi mất mạng | Thiết lập lịch nhắc lúc 08:00, tắt toàn bộ Wifi/4G | Thiết bị phát chuông báo thức toàn màn hình đúng 08:00. | `BR-REM-001` |
| **TS-REM-002** | Nhắc Nhở Ngoại Tuyến | Gửi lại lịch nhắc khi chưa bấm Đã uống | Người dùng chưa bấm "Đã uống" sau 20 phút | Phát chuông/thông báo nhắc lại sau mỗi 20 phút, dừng sau tối đa 3 lần. | `BR-REM-002` |
| **TS-INT-001** | Nhật Ký Cữ Uống | Vòng đời trạng thái cữ uống trong ngày | Bấm "Đã uống" trong ngày vs chưa uống sau 23:59 | Ghi nhận chính xác trạng thái `Taken` (khi bấm trong ngày) hoặc `Missed` (sau 23:59). | `BR-INT-001` |
| **TS-INT-002** | Nhật Ký Cữ Uống | Điều chỉnh tồn kho khi quên xác nhận cữ | Cữ chuyển sang Missed sau 23:59, người dùng bấm nút `[-]` trên Stepper thẻ thuốc | Giảm số lượng tồn kho thành công mà không làm thay đổi trạng thái Missed của cữ. | `BR-INT-002` |
| **TS-ADH-001** | Tuân Thủ Điều Trị | Kiểm tra công thức tỷ lệ tuân thủ | Cung cấp tập dữ liệu 10 cữ: 8 Đã uống (`taken`), 2 Bỏ lỡ (`missed`) | Tỷ lệ tuân thủ tính toán chính xác bằng $8 / 10 \times 100\% = 80\%$. | `BR-ADH-001` |
| **TS-ADH-002** | Tuân Thủ Điều Trị | Cộng dồn và đặt lại chuỗi Streak | Hoàn thành 100% cữ cả ngày vs Bỏ lỡ cữ qua ngày mới | Streak tăng thêm 1 ngày khi hoàn thành, reset về 0 khi có cữ bỏ lỡ. | `BR-ADH-002` |
| **TS-FAM-001** | Tủ Thuốc Gia Đình | Đồng bộ phân quyền thành viên gia đình | Thành viên gia đình (Member) thực hiện sửa số lượng thuốc | Thay đổi được ghi nhận và đồng bộ tức thì sang thiết bị của Chủ tủ thuốc. | `BR-FAM-001` |
| **TS-ALT-001** | Cảnh Báo Khẩn Cấp | Gửi cảnh báo người giám hộ | Bệnh nhân bỏ lỡ liên tiếp 2 cữ uống | Hệ thống gửi thông báo đẩy khẩn cấp FCM tới người giám hộ liên kết. | `BR-ALT-001` |
| **TS-ALT-003** | Cảnh Báo & Nhắc Lịch | Bật/tắt nhắc lịch riêng cho từng người phụ thuộc | Bật thông báo cho người A, tắt cho người B | Đến giờ cữ người A phát thông báo đến người chăm sóc; cữ người B không phát thông báo. | `BR-ALT-003` |
| **TS-AI-001** | Quyền Riêng Tư AI | Cơ chế hết hạn quyền truy cập sau 24h | Cấp quyền đọc tủ thuốc cho trợ lý AI, kiểm tra sau 24 giờ | Toàn bộ checkbox thu hồi quyền, AI bị từ chối truy cập tủ thuốc. | `BR-AI-001` |
| **TS-DOC-001** | Kết Nối Bác Sĩ | Yêu cầu tư vấn bắt đầu ở trạng thái chờ | Bác sĩ gửi yêu cầu kết nối với hồ sơ bệnh nhân | Yêu cầu ở trạng thái `pending`; bác sĩ không thể nhắn tin trước khi được duyệt. | `BR-DOC-001` |
| **TS-ADM-001** | Quản Trị Hệ Thống | Bắt buộc nhập lý do khi từ chối | Admin bấm nút Từ chối hồ sơ bác sĩ nhưng để trống ô lý do | Hệ thống chặn thao tác, hiển thị thông báo lỗi bắt buộc nhập lý do. | `BR-ADM-001` |
| **TS-SYNC-001** | Đồng Bộ Ngoại Tuyến | Phân giải xung đột dữ liệu máy và máy chủ | Sửa số lượng thuốc khi mất mạng và đồng thời có cập nhật mới hơn trên server | Ưu tiên mốc thời gian mới hơn và hiển thị hộp thoại cho người dùng bấm xác nhận chọn phiên bản. | `BR-SYNC-001` |
