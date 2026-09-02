# KẾ HOẠCH VÀ CHIẾN LƯỢC KIỂM THỬ (TEST STRATEGY & PLAN - MEDITWIN)

Tài liệu này xác định chiến lược kiểm thử phần mềm, phân tầng kiểm thử, quy trình tự động hóa CI/CD và các kịch bản kiểm thử mẫu của hệ sinh thái **MediTwin**.

---

## 1. Phân Tầng Kiểm Thử (Testing Pyramid)

Hệ thống áp dụng mô hình kiểm thử 3 tầng:

1. **Kiểm thử Đơn vị (Unit Tests)**:
   - Kiểm tra tính đúng đắn của các hàm tính toán: công thức tỷ lệ tuân thủ (`BR-ADH-001`), thuật toán reset chuỗi Streak (`BR-ADH-002`), bộ lọc giờ cữ uống (`BR-INT-001`).
   - Kiểm tra các DTO và hàm chuyển đổi JSON $\leftrightarrow$ Dart Object.
2. **Kiểm thử Widget & Giao diện (Widget Tests)**:
   - Kiểm tra tính tương tác của các widget nút bấm nhanh `[-] [+]` trên thẻ thuốc.
   - Kiểm tra khả năng co giãn giao diện dưới tỷ lệ font chữ 2.0x (không bị lỗi tràn `RenderFlex overflow`).
   - Kiểm tra hành vi đóng mở của các hộp thoại Bottom Sheet và Dialog.
3. **Kiểm thử Tích hợp & Ngoại tuyến (Integration & Offline Tests)**:
   - Kiểm tra luồng thêm thuốc $\rightarrow$ lên lịch nhắc $\rightarrow$ bấm xác nhận cữ $\rightarrow$ tự động trừ tồn kho trong SQLite khi ngắt mạng hoàn toàn.
   - Kiểm tra luồng đồng bộ đẩy dữ liệu từ SQLite lên PostgreSQL khi thiết bị có mạng trở lại.

---

## 2. Quy Trình Kiểm Thử Tự Động Hóa (CI/CD Pipeline)

Mỗi khi có mã nguồn mới được đẩy (`push`) hoặc mở `pull_request` lên nhánh `main`, pipeline GitHub Actions tự động thực thi các bước kiểm tra nghiêm ngặt:

1. **Bước 1**: Quét sạch mã hóa UTF-8 toàn bộ dự án (`dart run scripts/check_encoding.dart`).
2. **Bước 2**: Chạy đồng thời 2 tiến trình kiểm thử:
   - **MediTwinUI (App Bệnh nhân)**: Kiểm tra định dạng `dart format`, chạy phân tích tĩnh `flutter analyze` và chạy toàn bộ unit/widget tests (`flutter test`).
   - **AdminDoctorUI (App Bác sĩ & Web Quản trị)**: Phân tích tĩnh `flutter analyze` và chạy test trên cả thư mục gốc và thư mục `admin_web`.
3. **Quy tắc chặn lỗi (Zero Tolerance)**: Nếu phát hiện bất kỳ cảnh báo linter, lỗi format hoặc bài test thất bại, pipeline sẽ báo đỏ và chặn không cho merge mã nguồn.

---

## 3. Danh Sách Kịch Bản Kiểm Thử Trọng Yếu Mẫu

| Mã Kịch bản | Tính năng Kiểm thử | Điều kiện Thao tác | Kết quả Kỳ vọng |
| :--- | :--- | :--- | :--- |
| **TS-MED-001** | Thêm thuốc tự nhập | Nhập tên thuốc không có trong danh mục và lưu | Tạo bản ghi SQLite với `IsCustomDrug = TRUE`. |
| **TS-MED-002** | Trừ tồn kho khi uống | Bấm "Đã uống" cữ thuốc 1 viên khi kho còn 10 viên | Tồn kho trong tủ tự động giảm xuống 9 viên. |
| **TS-REM-001** | Báo thức ngoại tuyến | Cài đặt lịch nhắc lúc 08:00, tắt mạng Internet | Điện thoại phát chuông báo đúng 08:00. |
| **TS-INT-001** | Uống bù trong 48h | Bấm xác nhận uống bù cữ thuốc bị bỏ lỡ hôm qua | Chuyển trạng thái sang `Taken Late` và trừ tồn kho. |
| **TS-AI-001** | Cấp quyền AI 24h | Cấp quyền đọc tủ thuốc, kiểm tra sau 24 giờ | Quyền tự động hết hạn, AI từ chối đọc tủ thuốc. |
| **TS-ADM-001** | Bắt buộc lý do từ chối | Admin bấm Từ chối bác sĩ nhưng để trống lý do | Hệ thống chặn thao tác và hiển thị cảnh báo lỗi. |
