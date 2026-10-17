# MediTwin — Ứng dụng bác sĩ và quản trị cộng đồng

Thư mục này có hai ứng dụng độc lập: **ứng dụng bác sĩ** trong `lib/` và **cổng quản trị** trong `admin_web/`. Cả hai dùng đăng nhập, phân quyền và API thật. Không tự chọn danh tính phát triển và không chuyển sang dữ liệu mẫu khi API lỗi.

## Ứng dụng bác sĩ hiện tại

- Đăng ký tài khoản bác sĩ bằng họ tên, email, mật khẩu; đăng nhập, gia hạn phiên và đăng xuất thực.
- Bác sĩ mới gửi số giấy phép, cơ sở công tác, chuyên khoa và ảnh giấy phép PNG/JPEG tối đa 5 MB. Ảnh thật được tải lên backend trước khi gửi hồ sơ.
- Bác sĩ chưa được duyệt xem được trạng thái hồ sơ và lý do từ chối; cần quản trị viên xét duyệt trước khi đăng bài, trả lời hoặc nhắn tin. Không tự cấp huy hiệu dựa trên thông tin người dùng tự nhập.
- Bác sĩ được duyệt sử dụng diễn đàn thật: tìm kiếm, lọc, phân trang, đăng bài, xem bài của tôi, bình luận theo luồng, thích, sửa / xóa nội dung của mình và báo cáo vi phạm.
- Tin nhắn dùng hội thoại thật có yêu cầu kết nối, chấp nhận / từ chối, lịch sử, trạng thái đọc và hồ sơ mà người bệnh chủ động chia sẻ.
- Tài khoản hiển thị danh tính phiên hiện tại và hỗ trợ đăng xuất. Dữ liệu theo người dùng được làm mới khi đổi tài khoản.

Điều hướng hiện tại chỉ mở xác minh, diễn đàn, tin nhắn và tài khoản. Dashboard/KPI, danh sách bệnh nhân, chỉnh sửa hồ sơ và thông báo cũ còn trong mã nguồn nhưng **chưa được mở trước khi hoàn tất tích hợp dữ liệu thực**.

## Cổng quản trị

Mở ứng dụng riêng trong `admin_web/` bằng tài khoản quản trị đã được tạo trên backend. Cổng này quản lý kiểm duyệt bài viết / bình luận và báo cáo, chủ đề, quy tắc nội dung, tài khoản và hồ sơ xác minh bác sĩ bằng dữ liệu thực. Tài khoản quản trị không được đăng ký công khai từ ứng dụng bác sĩ.

## Chạy sản phẩm

Làm theo [hướng dẫn chạy toàn bộ sản phẩm](../docs/06-quy-trinh/chay-thu-cong-dong.md) để khởi động backend, chuẩn bị tài khoản quản trị đầu tiên và chạy các giao diện:

| Giao diện | Địa chỉ cục bộ |
|---|---|
| Bệnh nhân | `http://localhost:8091` |
| Bác sĩ | `http://localhost:8092` |
| Quản trị | `http://localhost:8093` |
| Backend | `http://localhost:8011` |

Từ thư mục `AdminDoctorUI`, có thể chạy bác sĩ trực tiếp:

```sh
flutter pub get
flutter run -d chrome --web-port=8092 --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

Cổng quản trị chạy từ `admin_web/`:

```sh
flutter pub get
flutter run -d chrome --web-port=8093 --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

`MEDITWIN_API_URL` chỉ định máy chủ, không gồm `/api/v1`; thiết bị thật cần địa chỉ máy chủ trong cùng mạng. Không cần cờ bật API cộng đồng, ID người dùng cố định hoặc token trong lệnh build.

Các ứng dụng giữ phiên **trong bộ nhớ** để không lưu mật khẩu / refresh token vào localStorage hoặc SharedPreferences; tải lại / đóng ứng dụng cần đăng nhập lại. Không có tài khoản đăng nhập giả được cài sẵn.

## Kiểm tra ứng dụng bác sĩ

```sh
flutter test test/auth_session_test.dart test/community_api_test.dart test/community_widgets_test.dart
flutter build web --release --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

Các phần chính: `lib/core/auth/auth_session.dart`, `lib/core/network/community_api.dart`, `lib/app/router.dart`, `lib/features/auth`, `lib/features/verification`, `lib/features/forum`, `lib/features/chat`. Hướng dẫn kiểm tra cổng quản trị nằm trong [hướng dẫn chung](../docs/06-quy-trinh/chay-thu-cong-dong.md).

## Tài liệu giao diện lịch sử

Phần dưới bảo lưu ý tưởng ban đầu về những module và màn hình khác. Đây không phải danh sách tính năng đã tích hợp vào sản phẩm hiện tại; các mô tả về dashboard, quyền tự động, hồ sơ mở rộng hay hoạt ảnh cần được đối chiếu với trạng thái triển khai ở đầu tài liệu.

<details>
<summary>Mở tài liệu thiết kế giao diện cũ</summary>

### 1. 📱 Phân Hệ Bác Sĩ (Doctor Mobile App)

*   **🔐 Xác thực & Xác minh hành nghề (Doctor Verification)**:
    *   *Luồng 1 (Bệnh viện liên kết)*: Tự động kích hoạt trạng thái Verified khi thuộc danh sách đối tác.
    *   *Luồng 2 (Bác sĩ độc lập)*: Form tải lên CCCD, Chứng chỉ hành nghề, Giấy xác nhận công tác để Admin xét duyệt.
    *   *Điều hướng thông minh*: Tự động giới hạn truy cập và hiển thị thẻ trạng thái (*Chờ duyệt / Đã xác thực / Bị từ chối*) trước khi mở toàn bộ tính năng.
*   **📊 Bảng điều khiển Bác sĩ (Doctor Dashboard / Home)**:
    *   Thống kê KPI nhanh: Số ca tư vấn đang hoạt động, câu hỏi diễn đàn chờ phản hồi, điểm đánh giá.
    *   Danh sách hoạt động và lối tắt thao tác nhanh (Tạo trao đổi, Xem lịch trình, Kiểm tra thông báo).
*   **💬 Hệ thống Tư vấn & Nhắn tin (Doctor Chat)**:
    *   Khởi tạo lời mời trò chuyện trực tiếp đến bệnh nhân theo tên/SĐT.
    *   Xử lý 2 trạng thái hội thoại: *Đang chờ phản hồi (Pending)* và *Đang trò chuyện (Active)*.
    *   Giao diện chat chi tiết kèm chức năng báo cáo vi phạm (`VIOLATION_REPORT`) và bảo vệ quyền riêng tư.
*   **🩺 Diễn đàn Y khoa & Cộng đồng (Forum)**:
    *   Danh sách câu hỏi chuyên môn từ người bệnh kèm bộ lọc đa tầng (*Tất cả / Chưa trả lời / Đã trả lời*).
    *   Bác sĩ đã xác thực trả lời câu hỏi sẽ tự động gắn **Huy hiệu Bác sĩ Chuyên khoa**.
*   **👥 Danh sách Bệnh nhân Quản lý (Doctor Patients)**:
    *   Xem danh sách các bệnh nhân đã cấp quyền chia sẻ hồ sơ qua cơ chế `PROFILE_SHARE`.
    *   Xem tóm tắt thông tin sức khỏe, tiền sử bệnh án và đơn thuốc khi được bệnh nhân cho phép.
*   **⚙️ Quản lý Hồ sơ Bác sĩ (Doctor Profile)**:
    *   Cập nhật thông tin cá nhân, chuyên khoa, nơi công tác.
    *   Quản lý chứng chỉ hành nghề, cài đặt thông báo, hướng dẫn bác sĩ và đăng xuất.

---

### 2. 🛡️ Phân Hệ Quản Trị Viên (Admin Web Portal - `admin_web/`)

*   **📈 Dashboard Phân tích**: Biểu đồ trực quan theo dõi lượng người dùng mới đăng ký theo ngày phân theo Role (`fl_chart`), tỷ lệ bác sĩ đã xác minh.
*   **✅ Duyệt Chứng chỉ Bác sĩ**: Bảng danh sách hồ sơ hành nghề chờ phê duyệt, xem chi tiết ảnh chứng chỉ và thao tác Duyệt / Từ chối.
*   **👤 Quản lý Người dùng Toàn hệ thống**: Kích hoạt / Khóa tài khoản (`active`/`disabled`) độc lập với trạng thái hành nghề.
*   **🚨 Kiểm duyệt Diễn đàn & Xử lý Báo cáo**: Tiếp nhận báo cáo vi phạm tin nhắn/bài viết và thực hiện chế tài xử lý.

---

### 3. ✨ Trải Nghiệm UI/UX & Animation Nâng Cao

*   **Micro-Interactions**: Cảm ứng chạm phản hồi xúc giác nhẹ (`scale 0.975x` khi nhấn nút/card, `scale 1.015x` khi hover chuột trên desktop/web).
*   **Staggered Fade-Slide Entry**: Hiệu ứng chuyển động xuất hiện tuần tự mượt mà (`AppFadeSlide`) trên toàn bộ danh sách và màn hình chính.
*   **Floating Dock Navigation**: Thanh điều hướng dạng Island Dock viên nang bo tròn nổi, tích hợp huy hiệu số lượng thông báo (`badge count`).
*   **Design Tokens Chuẩn hóa**: Đồng bộ 100% màu sắc và khoảng cách theo `DESIGN.md` (3 cấp độ cảnh báo: `Major` = Đỏ, `Moderate` = Vàng, `Minor` = Xám).

---


</details>
