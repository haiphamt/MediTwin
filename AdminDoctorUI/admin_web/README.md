# MediTwin Admin — quản trị cộng đồng

Ứng dụng quản trị dùng tài khoản `admin` thật và dữ liệu từ backend. Đăng nhập là bắt buộc; API luôn kiểm tra quyền ở máy chủ. Cổng cộng đồng chỉ mở các chức năng đã nối dữ liệu thật:

- Tổng quan: số bài viết, bình luận, chuyên mục hoạt động, báo cáo và hồ sơ bác sĩ đang chờ.
- Kiểm duyệt: báo cáo bài viết/bình luận, phân trang, bộ lọc trạng thái, ẩn nội dung hoặc bỏ qua báo cáo kèm lý do lưu vào lịch sử.
- Chuyên mục: thêm, sửa, sắp thứ tự, lưu trữ và mở lại; lưu trữ giữ nguyên lịch sử.
- Xác minh bác sĩ: xem giấy phép bằng yêu cầu có xác thực, duyệt, từ chối, đình chỉ; phải xem giấy phép trước khi duyệt.

Danh sách trống hiển thị trạng thái trống. Cổng này chưa có quản lý người dùng, hồ sơ và cài đặt thông báo của admin, hay biểu đồ đăng ký mới, vì backend chưa có API tương ứng.

## Chạy

Chuẩn bị database, migration và tài khoản admin theo hướng dẫn backend. Cấu hình CORS của backend cho phép địa chỉ cổng admin. Sau đó chạy tại thư mục này:

```powershell
flutter pub get
flutter run -d chrome --web-port 8093 --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

Hoặc tạo bản web tĩnh:

```powershell
flutter build web --dart-define=MEDITWIN_API_URL=http://localhost:8011
python -m http.server 8093 --bind 127.0.0.1 --directory build/web
```

Đặt `MEDITWIN_API_URL` thành địa chỉ backend thật khi triển khai; phục vụ cả hai qua HTTPS. Không truyền email, mật khẩu hoặc token bằng cấu hình build. JWT và refresh token chỉ giữ trong bộ nhớ phiên, làm mới khi API trả 401; tải lại trang yêu cầu đăng nhập lại. Đăng xuất thu hồi phiên ở backend và xóa phiên tại client.

## Kiểm tra

```powershell
flutter analyze
flutter test
```

Các kiểm tra bao phủ chặn truy cập chưa đăng nhập, từ chối tài khoản không phải admin, thu hồi phiên, làm mới token đồng thời, tải giấy phép bằng Bearer, xử lý báo cáo bình luận và giữ nội dung biểu mẫu khi máy chủ từ chối lưu.
