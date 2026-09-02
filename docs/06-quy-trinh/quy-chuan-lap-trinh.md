# QUY CHUẨN LẬP TRÌNH VÀ PHÁT TRIỂN (CODING STANDARDS - MEDITWIN)

Tài liệu này quy chuẩn cấu trúc thư mục, quy tắc đặt tên, quản lý trạng thái, chuẩn mã hóa UTF-8 và quy trình làm việc trên Git của dự án **MediTwin**.

---

## 1. Cấu Trúc Thư Mục Theo Tính Năng (Feature-First)

Mã nguồn ứng dụng Flutter (`MediTwinUI`, `AdminDoctorUI`) được tổ chức theo từng tính năng nghiệp vụ trong thư mục `lib/features/`. Mỗi tính năng áp dụng mô hình phân lớp Clean Architecture:

1. **Tầng Nghiệp vụ (Domain Layer)**:
   - `models/`: Chứa các thực thể dữ liệu thuần Dart (ví dụ: `medicine_model.dart`).
   - `repositories/`: Khai báo giao diện trừu tượng (`abstract class`) của repository.
2. **Tầng Dữ liệu (Data Layer)**:
   - `datasources/`: Xử lý truy vấn CSDL cục bộ SQLite hoặc gọi API Backend.
   - `repositories/`: Triển khai chi tiết của repository (`..._impl.dart`).
3. **Tầng Giao diện (Presentation Layer)**:
   - `providers/`: Quản lý trạng thái bằng Riverpod StateNotifier.
   - `screens/`: Các màn hình hoàn chỉnh.
   - `widgets/`: Các thành phần giao diện nhỏ có thể tái sử dụng.

---

## 2. Quy Tắc Đặt Tên & Hậu Tố Bắt Buộc

* **Tên tệp tin**: Dùng kiểu `snake_case` (ví dụ: `medicine_detail_screen.dart`).
* **Tên Lớp / Widget / Enum**: Dùng kiểu `PascalCase` (ví dụ: `MedicineDetailScreen`).
* **Tên Biến & Hàm**: Dùng kiểu `camelCase` (ví dụ: `fetchMedicineList()`, `isLoading`).
* **Hậu tố bắt buộc theo vai trò**:
  - Màn hình chính: `...Screen` (ví dụ: `HomeScreen`, `AddMedicineScreen`).
  - Hộp thoại nổi: `...Dialog` (ví dụ: `DoctorVerificationDialog`).
  - Hộp thoại trượt từ đáy: `...BottomSheet` (ví dụ: `AddStockBottomSheet`).
  - Thẻ giao diện: `...Card` hoặc `...Widget` (ví dụ: `MedicineCard`).
  - Quản lý trạng thái: `...Provider` hoặc `...Notifier`.
  - Thực thể dữ liệu: `...Model`.

---

## 3. Quy Chuẩn Mã Hóa UTF-8 Sạch

* 100% tệp tin trong toàn bộ dự án (`.dart`, `.py`, `.sql`, `.md`, `.arb`, `.yaml`) bắt buộc phải được lưu ở định dạng **UTF-8 tiêu chuẩn không có BOM** (UTF-8 without BOM).
* Trước khi đẩy mã nguồn lên Git, bắt buộc chạy kiểm tra:
  ```bash
  dart run scripts/check_encoding.dart
  ```

---

## 4. Kiểm Tra Phân Tích Tĩnh & Định Dạng Mã Nguồn

Trước khi tạo commit hoặc mở Pull Request, lập trình viên phải bảo đảm:
1. **Định dạng code chuẩn**:
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   ```
2. **Không có cảnh báo / lỗi linter**:
   ```bash
   flutter analyze
   ```
3. **Toàn bộ unit test vượt qua 100%**:
   ```bash
   flutter test
   ```
