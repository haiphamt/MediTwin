# KIẾN TRÚC ĐIỀU HƯỚNG & ĐỊNH TUYẾN (NAVIGATION & ROUTING - MEDITWIN)

> [!NOTE]
> Tài liệu này đặc tả cấu trúc điều hướng, cấu hình định tuyến GoRouter, chiến lược bảo toàn trạng thái màn hình và quy tắc chuyển trang cho cả Ứng dụng Di động (`MediTwinUI`, `AdminDoctorUI`) và Trang Quản trị Web (`admin_web`).

---

## 1. Bản Đồ Điều Hướng Ứng Dụng Di Động (GoRouter Shell)

Hệ thống sử dụng thư viện **GoRouter** để quản lý định tuyến. Khung ứng dụng chính được bọc trong `StatefulShellRoute.indexedStack` nhằm bảo toàn trạng thái tab khi chuyển đổi trang (tránh vẽ lại giao diện hoặc tải lại dữ liệu mạng lặp đi lặp lại).

```mermaid
graph TD
    Splash["Màn hình Chào (Splash)"] --> Onboarding["Giới thiệu (Onboarding)"]
    Onboarding --> Login["Đăng nhập / Chọn Vai trò"]
    
    subgraph Khung Điều Hướng Dưới (StatefulShellRoute)
        HomeTab["1. Trang chủ (Today View)"]
        HealthTab["2. Sức khỏe (Tủ thuốc & Đơn thuốc)"]
        FamilyTab["3. Gia đình (Tủ thuốc chung & Thành viên)"]
        CommunityTab["4. Diễn đàn (Hỏi đáp & Danh bạ Bác sĩ)"]
        AITab["5. Trợ lý AI (Cổng cấp quyền & Hỏi đáp)"]
    end
    
    Login --> HomeTab
```

### Cấu hình 5 Tab Chính:
1. **Trang chủ** (`/home`): Lịch uống thuốc hôm nay, chuỗi ngày tuân thủ (Streak), nút tạo nhanh FAB.
2. **Sức khỏe** (`/health`): Danh sách tủ thuốc, Đơn thuốc khám bệnh, Chỉ số sinh tồn và Lịch tiêm chủng.
3. **Gia đình** (`/family`): Danh sách thành viên, Tủ thuốc gia đình dùng chung và cài đặt chia sẻ hồ sơ.
4. **Diễn đàn** (`/community`): Bảng tin cộng đồng, Danh bạ bác sĩ xác thực và Hộp thư tư vấn.
5. **Trợ lý AI** (`/ai`): Truy cập tức thì vào cổng cấp quyền và khung chat Trợ lý Dược AI.

---

## 2. Cơ Chế Chuyển Hướng & Rào Chắn Bảo Vệ (Doctor Router Guard)

Nhằm ngăn chặn các tài khoản bác sĩ chưa được xác thực tương tác với bệnh nhân hoặc đăng bài trên diễn đàn, router áp dụng cơ chế kiểm tra điều hướng toàn cục:

```dart
// Vị trí cấu hình: lib/app/routes/router.dart
String? redirect(BuildContext context, GoRouterState state) {
  final user = ref.read(authProvider);
  if (user.role == UserRole.doctor) {
    final status = user.doctorVerificationStatus;
    if (status != VerificationStatus.verified) {
      // Nếu bác sĩ đang ở trạng thái pending hoặc rejected, ép buộc chuyển hướng về trang xác thực
      final isGoingToProfile = state.matchedLocation == '/profile' || 
                               state.matchedLocation == '/verification';
      if (!isGoingToProfile) {
        return '/verification';
      }
    }
  }
  return null;
}
```

* **Trạng thái Chờ duyệt (`pending`)**: Hiển thị màn hình khóa thông báo hồ sơ chứng chỉ hành nghề đang được Quản trị viên đối soát.
* **Trạng thái Bị từ chối (`rejected`)**: Hiển thị chính xác lý do từ chối do Quản trị viên nhập (`reject_reason`) và hiển thị nút cho phép cập nhật lại hồ sơ mới.

---

## 3. Bản Đồ Điều Hướng Trang Quản Trị Web (`admin_web`)

Trang Quản trị Web vận hành theo cấu trúc thanh điều hướng bên (Sidebar Navigation Shell):

```mermaid
graph LR
    AdminLogin["/admin/login"] --> AdminShell["Khung Sidebar Quản trị"]
    AdminShell --> RouteVerifications["/admin/verifications (Xét duyệt Bác sĩ)"]
    AdminShell --> RouteUsers["/admin/users (Quản lý Người dùng)"]
    AdminShell --> RouteTopics["/admin/topics (Quản lý Chủ đề Diễn đàn)"]
    AdminShell --> RouteReports["/admin/reports (Báo cáo Vi phạm Nội dung)"]
```

| Đường dẫn (Route) | Màn hình / Component | Mục đích nghiệp vụ | Vai trò truy cập |
| :--- | :--- | :--- | :---: |
| `/admin/verifications` | `AdminDoctorVerificationScreen` | Xem ảnh CCHN, duyệt cấp tích xanh hoặc từ chối kèm lý do bắt buộc. | `admin` |
| `/admin/users` | `AdminUserManagementScreen` | Tìm kiếm tài khoản, khóa (`disabled`) hoặc mở khóa (`active`). | `admin` |
| `/admin/topics` | `AdminTopicManagementScreen` | Quản lý danh mục chủ đề y tế trên Diễn đàn hỏi đáp cộng đồng. | `admin` |
| `/admin/reports` | `AdminViolationReportsScreen` | Tiếp nhận và xử lý các bài viết, bình luận bị báo cáo vi phạm tiêu chuẩn. | `admin` |

---

## 4. Quy Chuẩn Hiệu Ứng Chuyển Trang & Nút Quay Lại (Back Actions)

* **Chuyển Tab**: Chuyển đổi giữa các tab trong `StatefulShellRoute` sử dụng hiệu ứng mờ dần nhẹ nhàng (`FadeTransition` 180ms) để giao diện mượt mà và phản hồi tức thì.
* **Mở Trang con**: Điều hướng vào màn hình chi tiết hoặc biểu mẫu sử dụng hiệu ứng trượt từ phải sang kết hợp làm mờ (`SlideTransition` + `FadeTransition` 280ms).
* **Bảo vệ Dữ liệu chưa lưu (`PopScope`)**:
  - Mọi màn hình con bắt buộc phải có nút quay lại rõ ràng (`AppBar.leading`).
  - Toàn bộ các biểu mẫu nhập liệu (như màn hình Thêm thuốc, Tạo lịch, Chỉnh sửa thông tin cá nhân) phải được bọc trong `PopScope` để chặn thao tác vuốt ngược hoặc phím Back hệ thống.
  - Khi phát hiện có dữ liệu đang nhập dở chưa bấm lưu, hệ thống bắt buộc hiển thị hộp thoại xác nhận:
    > *"Bạn có thay đổi chưa lưu. Bạn có chắc chắn muốn quay lại và hủy các thay đổi này?"*
