# KIẾN TRÚC ĐIỀU HƯỚNG & ĐỊNH TUYẾN (NAVIGATION & ROUTING - MEDITWIN)

> [!NOTE]
> Tài liệu này đặc tả cấu trúc điều hướng, cấu hình định tuyến GoRouter, chiến lược bảo toàn trạng thái màn hình và quy tắc chuyển trang cho cả Ứng dụng Di động (`MediTwinUI`, `AdminDoctorUI`) và Trang Quản trị Web (`AdminDoctorUI/admin_web`).

---

## 1. Bản Đồ Điều Hướng Ứng Dụng Bệnh Nhân (`MediTwinUI`)

Hệ thống sử dụng thư viện **GoRouter** để quản lý định tuyến. Khung ứng dụng chính được bọc trong `StatefulShellRoute.indexedStack` nhằm bảo toàn trạng thái tab khi chuyển đổi trang (tránh vẽ lại giao diện hoặc tải lại dữ liệu mạng lặp đi lặp lại).

```mermaid
graph TD
    Splash["Màn hình Chào (Splash)"] --> Onboarding["Giới thiệu (Onboarding)"]
    Onboarding --> Login["Đăng nhập (SĐT/Email + Mật khẩu)"]
    
    subgraph Khung Điều Hướng Dưới (StatefulShellRoute)
        HomeTab["1. Trang chủ (Lịch thuốc & Tiêm chủng hôm nay, Streak)"]
        HealthTab["2. Sức khỏe (Tủ thuốc cá nhân & Đơn thuốc)"]
        FamilyTab["3. Gia đình (Nhóm gia đình & Tủ thuốc chung)"]
        CommunityTab["4. Diễn đàn (Hỏi đáp & Danh bạ Bác sĩ)"]
        AITab["5. Trợ lý AI (Cổng cấp quyền 24h & Hỏi đáp)"]
    end
    
    Login --> HomeTab
```

### Cấu hình 5 Tab Chính:
1. **Trang chủ** (`/home`): Lịch uống thuốc hôm nay, Lịch hẹn tiêm chủng trong ngày, Chuỗi ngày tuân thủ (Streak), nút tạo nhanh FAB (Thêm thuốc, Quét đơn, Tạo lịch, Thêm xét nghiệm, Thêm lịch tiêm).
2. **Sức khỏe** (`/health`): Quản lý Tủ thuốc cá nhân, Đơn thuốc khám bệnh, Chỉ số sinh tồn và Lịch tiêm chủng.
3. **Gia đình** (`/family`): Danh sách nhóm gia đình. Điều hướng sang Tủ thuốc chung & Giám sát sức khỏe gia đình (`/shared-cabinet?familyId=...`).
4. **Diễn đàn** (`/community`): Bảng tin cộng đồng, Danh bạ bác sĩ xác thực và Hộp thư tư vấn 1-1.
5. **Trợ lý AI** (`/ai`): Truy cập tức thì vào cổng cấp quyền 24 giờ và khung chat Trợ lý Dược AI.

### Các Tuyến đường Phụ quan trọng (Sub-Routes):
* `/create-schedule`: Màn hình Tạo lịch uống thuốc mới kèm cảnh báo khoảng cách 2 cữ dưới 4 giờ.
* `/shared-cabinet?familyId=...`: Tủ thuốc dùng chung của cả gia đình, tích hợp thẻ Giám sát tuân thủ, Cảnh báo 2 cữ khẩn cấp và Lịch sử thuốc chung.
* `/add-medicine`: Thêm thuốc mới vào tủ (hỗ trợ nhập hạn sau mở nắp và kiểm tra trùng lặp).
* `/add-prescription`: Tạo đơn thuốc thủ công hoặc kích hoạt luồng quét OCR đối chiếu.

---

## 2. Bản Đồ Điều Hướng & Rào Chắn Bác Sĩ (`AdminDoctorUI` Mobile)

Ứng dụng Bác sĩ vận hành theo khung điều hướng 4 tab dưới (`StatefulShellRoute.indexedStack`):

```mermaid
graph TD
    DoctorShell["Khung Điều Hướng Bác sĩ (StatefulShellRoute)"]
    DoctorShell --> DHome["/home (Trang chủ KPI & Hoạt động)"]
    DoctorShell --> DForum["/forum (Diễn đàn Y khoa & Tư vấn)"]
    DoctorShell --> DChat["/chat (Danh sách Tư vấn 1-1)"]
    DoctorShell --> DProfile["/profile (Hồ sơ & Hướng dẫn Bác sĩ)"]
    
    DoctorShell -.-> DPatients["/patients (Danh sách Bệnh nhân của tôi)"]
    DoctorShell -.-> DVerification["/verification (Xác minh Chứng chỉ Hành nghề)"]
    DoctorShell -.-> DNoti["/notifications (Thông báo Bác sĩ)"]
```

### Cơ Chế Chuyển Hướng & Rào Chắn Bảo Vệ (Doctor Router Guard):
Nhằm ngăn chặn các tài khoản bác sĩ chưa được xác thực tương tác với bệnh nhân hoặc đăng bài trên diễn đàn, router áp dụng cơ chế kiểm tra điều hướng toàn cục:

```dart
// Vị trí cấu hình: lib/app/router.dart
String? redirect(BuildContext context, GoRouterState state) {
  final user = ref.read(authProvider).user;
  if (user?.role == UserRole.doctor) {
    final status = user?.doctorVerificationStatus;
    if (status != VerificationStatus.approved) {
      final isGoingToAllowed = state.matchedLocation == '/profile' || 
                               state.matchedLocation == '/verification';
      if (!isGoingToAllowed) {
        return '/verification';
      }
    }
  }
  return null;
}
```

* **Trạng thái Chờ duyệt (`pending`)**: Hiển thị thẻ thông báo hồ sơ chứng chỉ hành nghề đang được Quản trị viên đối soát, tạm khóa các tính năng tư vấn.
* **Trạng thái Bị từ chối (`rejected`)**: Hiển thị chính xác lý do từ chối do Quản trị viên nhập (`reject_reason`) và hiển thị nút cho phép cập nhật lại hồ sơ mới.

---

## 3. Bản Đồ Điều Hướng Trang Quản Trị Web (`AdminDoctorUI/admin_web`)

Trang Quản trị Web vận hành theo kiến trúc Single-Page Dashboard với thanh điều hướng bên (Sidebar Navigation Shell - `AdminSidebar` + `AdminMainLayout`):

```mermaid
graph LR
    AdminShell["Khung Sidebar Quản trị (AdminMainLayout)"]
    AdminShell --> ViewDashboard["1. Tổng quan Hệ thống (AdminDashboardScreen)"]
    AdminShell --> ViewVerifications["2. Xét duyệt Bác sĩ (VerificationListScreen)"]
    AdminShell --> ViewUsers["3. Quản lý Người dùng (UserManagementScreen)"]
    AdminShell --> ViewForum["4. Kiểm duyệt Diễn đàn (ForumModerationScreen)"]
    AdminShell --> ViewSettings["5. Cài đặt Hệ thống (AdminSettingsScreen)"]
```

| Phân hệ / Màn hình | Component thực tế | Mục đích nghiệp vụ | Quyền truy cập |
| :--- | :--- | :--- | :---: |
| **1. Tổng quan Hệ thống** | `AdminDashboardScreen` | Thống kê số lượng người dùng, bác sĩ, tỷ lệ duyệt và biểu đồ đăng ký. | `admin` |
| **2. Xét duyệt Bác sĩ** | `VerificationListScreen` | Xem ảnh CCHN gốc, phê duyệt cấp tích xanh hoặc từ chối bắt buộc mở `RejectReasonDialog`. | `admin` |
| **3. Quản lý Người dùng** | `UserManagementScreen` | Tìm kiếm tài khoản, thêm/sửa, khóa (`disabled`) hoặc mở khóa (`active`) người dùng. | `admin` |
| **4. Kiểm duyệt Diễn đàn** | `ForumModerationScreen` | Tiếp nhận danh sách báo cáo vi phạm (`ReportedPostModel`), xử lý ẩn/xóa bài viết. | `admin` |
| **5. Cài đặt Hệ thống** | `AdminSettingsScreen` | Quản lý danh mục chủ đề y tế diễn đàn (`AdminSettingsTopicsScreen`), cấu hình thông báo. | `admin` |

---

## 4. Quy Chuẩn Hiệu Ứng Chuyển Trang & Nút Quay Lại (Back Actions)

* **Chuyển Tab**: Chuyển đổi giữa các tab trong `StatefulShellRoute` sử dụng hiệu ứng mờ dần nhẹ nhàng (`FadeTransition` 180ms) để giao diện mượt mà và phản hồi tức thì.
* **Mở Trang con**: Điều hướng vào màn hình chi tiết hoặc biểu mẫu sử dụng hiệu ứng trượt từ phải sang kết hợp làm mờ (`SlideTransition` + `FadeTransition` 280ms).
* **Bảo vệ Dữ liệu chưa lưu (`PopScope`)**:
  - Mọi màn hình con bắt buộc phải có nút quay lại rõ ràng (`AppBar.leading`).
  - Toàn bộ các biểu mẫu nhập liệu (như màn hình Thêm thuốc, Tạo lịch, Chỉnh sửa thông tin cá nhân) phải được bọc trong `PopScope` để chặn thao tác vuốt ngược hoặc phím Back hệ thống.
  - Khi phát hiện có dữ liệu đang nhập dở chưa bấm lưu, hệ thống bắt buộc hiển thị hộp thoại xác nhận:
    > *"Bạn có thay đổi chưa lưu. Bạn có chắc chắn muốn quay lại và hủy các thay đổi này?"*
