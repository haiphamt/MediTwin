# 🏛️ MediAdmin - Flutter Frontend Architecture

> [!NOTE]
> Tài liệu thiết kế kiến trúc Frontend cho ứng dụng MediAdmin. Tài liệu này tuân thủ nghiêm ngặt các nguyên tắc UI/UX, Offline First và Material Design 3. Dành cho đội ngũ phát triển Flutter để có thể bắt đầu triển khai ngay.

---

## 1. Kiến trúc tổng thể (Feature-first + Clean Architecture)

Dự án áp dụng kiến trúc **Feature-first** kết hợp với các nguyên lý của **Clean Architecture**.

- **Feature-first**: Mã nguồn được chia theo từng tính năng (Feature) độc lập. Giúp dễ quản lý, dễ scale và dễ chia task cho nhiều thành viên.
- **Clean Architecture** (bên trong mỗi Feature):
  - `Domain`: Chứa các Entity (Models) và Repository Interfaces (nghiệp vụ cốt lõi). Hoàn toàn không phụ thuộc vào Flutter hay UI.
  - `Data`: Chứa Implementation của Repository, Local Datasource (SQLite), Remote Datasource (API/Mock), và DTOs.
  - `Presentation`: Chứa UI (Screens, Widgets) và State Management (Riverpod Providers).

---

## 2. Cấu trúc thư mục dự án Flutter

```text
lib/
├── core/                       # Các thành phần dùng chung toàn app
│   ├── constants/              # AppConstants, ApiEndpoints
│   ├── theme/                  # AppTheme, AppColors, AppTypography
│   ├── router/                 # AppRouter (GoRouter)
│   ├── network/                # NetworkClient, SyncManager (Quản lý đồng bộ)
│   ├── database/               # LocalDatabase (SQLite), Dao
│   ├── error/                  # AppException, Failure
│   ├── utils/                  # Formatters, Validators
│   └── shared_widgets/         # Reusable UI components
├── features/                   # Các tính năng độc lập (Feature-first)
│   ├── auth/                   
│   ├── home/                   
│   ├── medicine/               
│   ├── health_profile/         
│   ├── family/                 
│   ├── community/              
│   └── ai_assistant/           
└── main.dart                   # Entry point
```

---

## 3. Design System

Tuân thủ Material Design 3, thiết kế theo hướng Minimal, Clean, Professional và Healthcare.

### AppColors

- `primary`: `#1E88E5` (Xanh dương - Nút bấm chính, FAB)
- `onPrimary`: `#FFFFFF` (Trắng - Text trên nút chính)
- `secondary`: `#E3F2FD` (Xanh nhạt - Accent, Chip đang chọn)
- `background`: `#FFFFFF` (Trắng - Nền app)
- `surface`: `#F8F9FA` (Xám rất nhạt - Nền Card, List Item)
- `error`: `#E53935` (Đỏ - Dị ứng, Cảnh báo lỗi, Xóa)
- `success`: `#43A047` (Xanh lá - Xác nhận đã uống thuốc)
- `warning`: `#FB8C00` (Cam - Thiếu quyền, Quên thuốc)
- `textPrimary`: `#212121` (Tiêu đề, Text chính)
- `textSecondary`: `#757575` (Subtitles, Helper text)
- `offlineIndicator`: `#9E9E9E` (Màu xám cho Offline Banner)

> [!WARNING]  
> **Nghiêm cấm** sử dụng Gradient cho Button và Card. Chỉ cho phép Gradient rất nhẹ tại Header hoặc Hero Section.

### AppTypography

- Sử dụng font `Inter` hoặc `Roboto`.
- `displayLarge` (H1 - Tiêu đề màn hình): 24sp, Semi-bold.
- `titleLarge` (H2 - Tiêu đề phần): 20sp, Medium.
- `titleMedium` (H3 - Tiêu đề Card): 18sp, Medium.
- `bodyLarge` (Text chính): 16sp, Regular.
- `bodyMedium` (Text phụ): 14sp, Regular.
- `labelSmall` (Gợi ý/Ngày tháng): 12sp, Regular.

### Spacing & Border Radius

- `Grid`: Thiết kế dựa trên lưới bội số của 8dp.
- `Padding`: Chuẩn 16dp.
- `Radius`: Card/Dialog (16dp), Button (12dp), Chip (24dp), BottomSheet (24dp Top-Left, Top-Right).
- `Elevation`: Loại bỏ bóng đổ sâu, dùng viền mỏng (1dp `#EEEEEE`) hoặc màu nền `#F8F9FA` để phân biệt.

---

## 4. Shared Components

Các component tái sử dụng đặt tại `core/shared_widgets/`.

### UI Components chung

- **PrimaryButton**: Nút bấm chính, text màu trắng, nền Primary.
- **SecondaryButton**: Nút phụ, viền Primary, nền trong suốt.
- **AppBottomSheet**: Chuẩn hóa Bottom Sheet trượt mượt mà.
- **AppDialog**: Dialog xác nhận chuẩn Material 3.
- **OfflineBanner**: Thanh thông báo xám hiển thị "Không có kết nối Internet" khi mất mạng.
- **LoadingSkeleton**: Hiệu ứng shimmer chữ nhật xám.
- **QuantityStepper**: Component `[-] 12 [+]` để chỉnh sửa số lượng nhanh.
- **PermissionCard**: Card chứa Switch để bật/tắt quyền (Ví dụ: Chia sẻ Đơn thuốc, Chia sẻ Kết quả xét nghiệm).

### Domain Components (Dùng chéo Feature)

- **MedicineCard**: Hiển thị thông tin thuốc (Tên, Loại, Số lượng còn lại, Lịch).
- **DoctorCard**: Hiển thị Avatar, Huy hiệu đã xác minh, Chuyên khoa, Nút tương tác (Yêu cầu Chat).
- **ReminderCard**: Hiển thị giờ, tên thuốc, nút đánh dấu đã uống.
- **PrescriptionCard**: Hiển thị tên bác sĩ, ngày, chẩn đoán.
- **ChatBubble**: Khung chat hỗ trợ hiển thị text và embed các Health Record (Prescription, Medicine, Lab Result...).

---

## 5. Navigation

Sử dụng thư viện **GoRouter** để quản lý điều hướng chuẩn hóa.

- **Bottom Navigation**: Sử dụng `StatefulShellRoute` để giữ nguyên State của các tab (Trang chủ, Sức khỏe, Gia đình, Cộng đồng). Tránh load lại trang khi chuyển tab.
- **Nested Navigation**: Dùng cho các luồng phức tạp bên trong một tab.
- **Modal & Bottom Sheet**: Sử dụng `showModalBottomSheet` và `showDialog` chuẩn của Flutter, ưu tiên trả về kết quả qua `Navigator.pop(context, result)`. Mọi hành động ưu tiên Bottom Sheet tối đa 3 bước.

---

## 6. Cấu trúc từng Feature

Ví dụ cấu trúc chi tiết cho Feature `medicine`:

```text
features/medicine/
├── domain/
│   ├── models/
│   │   ├── medicine_model.dart
│   │   ├── prescription_model.dart
│   │   └── reminder_model.dart
│   └── repositories/
│       └── medicine_repository.dart       # Interface
├── data/
│   ├── datasources/
│   │   ├── medicine_local_datasource.dart # SQLite thao tác nội bộ
│   │   └── medicine_remote_datasource.dart# Fetch từ API/Mock
│   ├── dtos/                              # Data Transfer Objects
│   └── repositories/
│       └── medicine_repository_impl.dart  # Implementation của interface
└── presentation/
    ├── providers/
    │   ├── medicine_list_provider.dart    # Riverpod StateNotifier
    │   └── medicine_detail_provider.dart
    ├── screens/
    │   ├── medicine_list_screen.dart
    │   └── medicine_detail_screen.dart
    └── widgets/
        ├── medicine_list_item.dart
        └── add_stock_bottom_sheet.dart
```

---

## 7. State Management (Riverpod)

Sử dụng thư viện **Riverpod** (khuyến nghị dùng `AsyncNotifierProvider` thông qua Riverpod Generator).

- **Quy tắc**:
  - Hạn chế tối đa dùng `StatefulWidget`, trừ khi cần quản lý Controller (TextEditingController, ScrollController) hoặc Animation.
  - Sử dụng `ConsumerWidget` hoặc `ConsumerStatefulWidget` cho các màn hình.
  - Phân tách UI và Logic: UI chỉ lắng nghe (watch/listen) và gọi action (read) từ Provider. Tuyệt đối không viết logic xử lý dữ liệu trong Widget.
  - Mọi trạng thái bất đồng bộ phải xử lý qua `AsyncValue` để bọc toàn bộ các trạng thái: `Đang tải...`, Dữ liệu, và `Error Message`.

---

## 8. Chiến lược Offline First

Để đảm bảo đáp ứng quy tắc **Offline First**, ứng dụng phải áp dụng cơ chế Sync Queue.

### Luồng dữ liệu (Data Flow)

1. **Đọc (Read)**: UI luôn `watch` dữ liệu trực tiếp từ Local Database (Khuyến nghị dùng `sqflite` hoặc `drift`). Khi có mạng, Data đồng bộ về Local -> Local cập nhật -> UI tự động cập nhật.
2. **Ghi (Write)**:
   - Lưu trực tiếp vào Local Database ngay lập tức (Optimistic UI).
   - Đẩy một bản ghi hành động (ví dụ: `Action: CREATE, Entity: MEDICINE, Data: {...}`) vào bảng `SyncQueue` trong Local.
3. **Đồng bộ (SyncManager)**:
   - Chạy ngầm lắng nghe trạng thái kết nối Internet (`connectivity_plus`).
   - Khi có mạng, tự động đọc bảng `SyncQueue` và đẩy API.
   - Nếu lỗi API, tăng biến đếm `retry_count` và thử lại vào lần sau. Trạng thái bản ghi sẽ hiển thị trên UI là "Chờ đồng bộ".

### Conflict Resolution (Xử lý xung đột)

- Áp dụng Field-level merge dựa trên `updated_at`.
- Nếu Backend phát hiện xung đột phiên bản, Backend gửi lại mã lỗi. SyncManager sẽ xử lý tùy theo rule (Ưu tiên client mới nhất, hoặc sinh ra bản ghi Duplicate để người dùng chọn).

---

## 9. Repository Interface và Mock Data

Để tách biệt tiến độ của Frontend và Backend, mọi Repository phải được Interface hóa và sử dụng Mock Data ở giai đoạn đầu.

```dart
// 1. Interface (thuộc tầng Domain)
abstract class MedicineRepository {
  Future<List<MedicineModel>> getMedicines();
  Future<void> addMedicine(MedicineModel medicine);
  Future<void> updateQuantity(String id, int quantity);
}

// 2. Mock Implementation (thuộc tầng Data)
class MockMedicineRepositoryImpl implements MedicineRepository {
  @override
  Future<List<MedicineModel>> getMedicines() async {
    // Giả lập độ trễ mạng
    await Future.delayed(const Duration(seconds: 1)); 
    return [
      MedicineModel(id: '1', name: 'Panadol', quantity: 12, type: MedicineType.otc),
    ];
  }
  // ... các hàm khác trả về dữ liệu giả
}
```

Sử dụng tính năng `override` của Riverpod trong `ProviderScope` để dễ dàng đổi sang `RealMedicineRepositoryImpl` khi có Backend.

---

## 10. Coding Convention và Quy tắc đặt tên

### Quy ước chung

- **Ngôn ngữ Code**: 100% Tiếng Anh.
- **Ngôn ngữ hiển thị UI (Microcopy)**: 100% Tiếng Việt (Trừ tên thuốc/thương hiệu).
- Cài đặt và kích hoạt bộ quy tắc `flutter_lints` chuẩn.

### Quy tắc đặt tên (Naming)

- **Tệp tin (File)**: `snake_case` (ví dụ: `medicine_detail_screen.dart`, `add_stock_bottom_sheet.dart`).
- **Class/Enum/Widget**: `PascalCase` (ví dụ: `MedicineDetailScreen`, `MedicineType`).
- **Biến/Hàm**: `camelCase` (ví dụ: `fetchMedicineList()`, `isLoading`).
- **Hằng số**: `camelCase` đi kèm `static const` (ví dụ: `static const double defaultPadding = 16.0;`).
- **Hậu tố bắt buộc**:
  - Màn hình chính: `...Screen` (ví dụ: `HomeScreen`)
  - Widget tái sử dụng: `...Widget` hoặc `...Card` (ví dụ: `DoctorCard`)
  - Provider: `...Provider`
  - Repository: `...Repository`
  - Model/Entity: `...Model`
  - Bottom Sheet nội bộ: `...BottomSheet`

---
> [!IMPORTANT]
> Toàn bộ UI hiển thị (Error Message, Empty State, Label, v.v...) phải được gán vào một file quản lý chuỗi ngôn ngữ (Localizations/I18n) bằng tiếng Việt để dễ dàng đồng bộ toàn app.
