# QUY CHUẨN LẬP TRÌNH & PHÁT TRIỂN (CODING STANDARDS - MEDITWIN)

> [!NOTE]
> Tài liệu này quy chuẩn cấu trúc thư mục, quy tắc phân lớp Clean Architecture, quản lý trạng thái Riverpod, quy tắc đặt tên và các công cụ phân tích tĩnh bắt buộc của dự án **MediTwin**. Tất cả lập trình viên tham gia dự án bắt buộc phải tuân thủ nghiêm ngặt.

---

## 1. Cấu Trúc Thư Mục Theo Tính Năng (Feature-First)

Mã nguồn ứng dụng Flutter (`MediTwinUI`, `AdminDoctorUI`) được tổ chức theo từng tính năng nghiệp vụ trong thư mục `lib/features/` (ví dụ: `auth`, `medicine`, `schedule`, `family`, `ai_assistant`, `forum`). Mỗi tính năng áp dụng mô hình phân lớp Clean Architecture 3 tầng:

1. **Tầng Nghiệp vụ (Domain Layer)**:
   - `models/`: Chứa các thực thể dữ liệu thuần Dart (ví dụ: `medicine_model.dart`).
   - `repositories/`: Khai báo giao diện trừu tượng (`abstract class`) định nghĩa các thao tác nghiệp vụ, không phụ thuộc vào Flutter framework (ví dụ: `medicine_repository.dart`).
2. **Tầng Dữ liệu (Data Layer)**:
   - `datasources/`: Xử lý truy vấn CSDL cục bộ SQLite hoặc gửi yêu cầu HTTP gọi API Backend.
   - `dtos/`: Các đối tượng truyền dữ liệu (Data Transfer Objects) phục vụ serialize/deserialize JSON.
   - `repositories/`: Triển khai chi tiết của repository interface từ tầng Domain (ví dụ: `medicine_repository_impl.dart`).
3. **Tầng Giao diện (Presentation Layer)**:
   - `providers/`: Quản lý trạng thái giao diện bằng Riverpod StateNotifier / Notifier.
   - `screens/`: Các widget màn hình hoàn chỉnh.
   - `widgets/`: Các thành phần giao diện nhỏ có thể tái sử dụng.

---

## 2. Quy Tắc Quản Lý Trạng Thái (Riverpod State Management)

1. **Xử lý Bất đồng bộ qua `AsyncValue`**: Toàn bộ các thao tác bất đồng bộ (truy vấn CSDL, gọi API, quét OCR) bắt buộc phải được bọc trong `AsyncValue` để quản lý trọn vẹn 3 trạng thái: `loading`, `data` và `error`.
2. **Tách biệt Logic và Giao diện**: Widget tuyệt đối không chứa logic xử lý dữ liệu hoặc truy vấn CSDL. Widget chỉ đảm nhiệm:
   - Lắng nghe trạng thái từ provider thông qua `ref.watch(provider)`.
   - Kích hoạt hành động nghiệp vụ thông qua `ref.read(provider.notifier).action()`.
3. **Lựa chọn Loại Widget**: Ưu tiên sử dụng `ConsumerWidget` hoặc `ConsumerStatefulWidget`. Chỉ sử dụng `StatefulWidget` tiêu chuẩn cho các bộ điều khiển UI cục bộ (ví dụ: `TextEditingController`, `AnimationController`, `FocusNode`).

---

## 3. Quy Tắc Đặt Tên & Hậu Tố Bắt Buộc (Naming Conventions)

* **Tên tệp tin**: Dùng kiểu `snake_case` (ví dụ: `medicine_detail_screen.dart`, `medicine_repository_impl.dart`).
* **Tên Lớp / Widget / Enum**: Dùng kiểu `PascalCase` (ví dụ: `MedicineDetailScreen`, `IntakeStatus`).
* **Tên Biến & Hàm**: Dùng kiểu `camelCase` (ví dụ: `fetchMedicineList()`, `isLoading`).
* **Hằng số**: Dùng kiểu `camelCase` với tiền tố `static const` (ví dụ: `static const double defaultPadding = 16.0;`).
* **Hậu tố bắt buộc theo vai trò**:
  - Màn hình chính: `...Screen` (ví dụ: `HomeScreen`, `AddMedicineScreen`).
  - Hộp thoại nổi: `...Dialog` (ví dụ: `DoctorVerificationDialog`, `ReminderDialog`).
  - Hộp thoại trượt từ đáy: `...BottomSheet` (ví dụ: `AddStockBottomSheet`, `AIConsentBottomSheet`).
  - Thẻ giao diện nhỏ: `...Card` hoặc `...Widget` (ví dụ: `MedicineCard`, `DoctorCard`).
  - Quản lý trạng thái: `...Provider` hoặc `...Notifier` (ví dụ: `MedicineNotifier`).
  - Giao diện Repository: `...Repository` (ví dụ: `MedicineRepository`).
  - Triển khai Repository: `...RepositoryImpl` (ví dụ: `MedicineRepositoryImpl`).
  - Thực thể dữ liệu: `...Model` (ví dụ: `MedicineModel`).

---

## 4. Kiểm Tra Phân Tích Tĩnh & Định Dạng Mã Nguồn (Linter & CI Gates)

Trước khi tạo commit hoặc mở Pull Request, lập trình viên bắt buộc phải thực thi các lệnh kiểm tra tự động:

1. **Kiểm tra Mã hóa UTF-8 Không BOM**:
   ```bash
   dart run scripts/check_encoding.dart
   ```
   *(Chi tiết quy chuẩn xem tại [quy-chuan-ma-hoa.md](file:///d:/AISC26/docs/06-quy-trinh/quy-chuan-ma-hoa.md))*.
2. **Kiểm tra Định dạng Mã nguồn Chuẩn**:
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   ```
3. **Kiểm tra Phân tích Tĩnh (Zero Linter Warnings)**:
   ```bash
   flutter analyze
   ```
4. **Chạy Toàn bộ Kiểm thử Tự động (100% Tests Pass)**:
   ```bash
   flutter test
   ```
5. **Tuân thủ Phân quyền Nhánh Monorepo**: Xem chi tiết tại [quy-trinh-git.md](file:///d:/AISC26/docs/06-quy-trinh/quy-trinh-git.md).
