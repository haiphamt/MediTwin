# Cộng đồng với dữ liệu thật

Forum, tư vấn 1–1, xét duyệt bác sĩ và trang quản trị dùng API FastAPI cùng một database lưu bền vững. Ba ứng dụng Flutter giữ theme và cách tổ chức của repo. Server khởi động không tạo tài khoản, bác sĩ, bài viết hay báo cáo mẫu.

## Khởi động local

Yêu cầu Python 3.10+ và Flutter đáp ứng `pubspec.yaml`. Chạy từ thư mục gốc repo trong PowerShell:

```powershell
python -m venv backend/.venv
./backend/.venv/Scripts/python -m pip install -r backend/requirements.txt
```

Nếu chưa có `backend/.env`, sao chép `.env.example`. Giữ nguyên file đã cấu hình. Với SQLite local, đặt hai đường dẫn tuyệt đối cùng trỏ tới database riêng của bạn:

```dotenv
DATABASE_URL=sqlite:///D:/duong-dan/MediTwin/backend/forum.db
SYSTEM_DATABASE_URL=sqlite:///D:/duong-dan/MediTwin/backend/forum.db
COMMUNITY_ALLOW_DEV_IDENTITY=false
```

Khởi tạo schema rỗng và tài khoản quản trị đầu tiên:

```powershell
cd backend
./.venv/Scripts/python -m app.modules.auth.cli init-secret
./.venv/Scripts/python -m app.modules.auth.cli init-db
./.venv/Scripts/python -m app.modules.auth.cli create-admin --email EMAIL_CUA_BAN
cd ..
```

Lệnh tạo admin yêu cầu nhập mật khẩu riêng trong terminal và lưu bản băm scrypt. Không đưa mật khẩu vào source hay tham số lệnh. `init-secret` giữ nguyên khóa đã có. `init-db` chỉ tạo bảng còn thiếu trên SQLite, không nâng cấp bảng cũ; dùng database mới hoặc migration có kiểm soát cho database đã dùng phiên bản cũ. Không xóa database để cập nhật ứng dụng.

Build ba giao diện và chạy toàn bộ phân hệ:

```powershell
python run_forum.py --build
```

Những lần sau dùng `python run_forum.py`; dừng bằng `Ctrl+C`. Flutter cần có trong `PATH` hoặc đặt `FLUTTER_ROOT` tới SDK. Nếu cổng đang được dùng, dừng phiên chạy trước của chính bạn rồi chạy lại.

| Giao diện | Địa chỉ local |
|---|---|
| Bệnh nhân | http://localhost:8091 |
| Bác sĩ | http://localhost:8092 |
| Quản trị | http://localhost:8093 |
| API / tài liệu endpoint | http://localhost:8011/docs |

Admin đăng nhập bằng tài khoản vừa tạo. Bệnh nhân và bác sĩ tự đăng ký trong ứng dụng tương ứng. Database chưa có dữ liệu sẽ hiển thị trạng thái trống. Admin tạo chuyên mục trước để người dùng đăng bài.

Có thể chạy riêng backend:

```powershell
cd backend
./.venv/Scripts/python -m uvicorn app.main:app --host 127.0.0.1 --port 8011
```

Trong thư mục app, chạy `flutter run -d chrome --dart-define=MEDITWIN_API_URL=http://localhost:8011`. Android Emulator dùng `http://10.0.2.2:8011` và địa chỉ backend lắng nghe phù hợp. Không truyền ID người dùng hoặc bật danh tính phát triển.

## Luồng đã nối dữ liệu thật

1. **Tài khoản:** đăng ký bệnh nhân/bác sĩ, đăng nhập email/mật khẩu, JWT có hạn, refresh luân chuyển và đăng xuất thu hồi phiên. Vai trò và trạng thái bác sĩ được đọc từ database. Public API không cấp quyền admin. Phiên client giữ trong bộ nhớ; tải lại app cần đăng nhập lại.
2. **Chuyên mục:** admin tạo/sửa, sắp xếp, lưu trữ và khôi phục. Chuyên mục lưu trữ không nhận bài mới; bài cũ giữ nguyên lịch sử.
3. **Forum:** tìm kiếm, lọc chủ đề/bài của tôi, phân trang, đăng/sửa/xóa bài và bình luận của chính mình, trả lời theo luồng. Chặn cụm từ vi phạm và spam liên kết khi gửi; lỗi hiển thị rõ và giữ nội dung đang soạn.
4. **Kiểm duyệt:** báo cáo bài/bình luận có lý do. Admin xem nội dung, tác giả, người báo cáo rồi ẩn hoặc bỏ qua với ghi chú. Nội dung bị ẩn không xuất hiện công khai. Nếu tác giả sửa trong lúc admin đang xem, quyết định bị chặn để tải lại phiên bản mới. Lịch sử giữ nội dung đã duyệt; nội dung được sửa sau quyết định có thể bị báo cáo lại. Báo cáo đang chờ được chống trùng.
5. **Bác sĩ:** đăng ký, tải ảnh chứng chỉ PNG/JPEG thật tối đa 5 MB, nộp thông tin hành nghề. Ảnh lưu riêng, admin xem qua API có xác thực. Phải mở được ảnh trước khi duyệt; chặn duyệt hồ sơ đã thay đổi. Có từ chối kèm lý do và đình chỉ xác minh. Huy hiệu/danh bạ lấy trạng thái hiện tại từ server.
6. **Tư vấn 1–1:** bệnh nhân kết nối bác sĩ đã xác minh hoặc bác sĩ gửi yêu cầu để bệnh nhân chấp nhận/từ chối. Tin nhắn thời gian thực, đã đọc, gửi lại an toàn và thẻ đơn thuốc thuộc người gửi. Người ngoài không đọc được hội thoại hay thẻ đính kèm. Bệnh nhân chủ động mở lại kết nối đã từ chối; bác sĩ không tự đảo quyết định này.

Chặn nội dung dùng chuẩn hóa Unicode và danh sách cụm từ, không phân loại mọi vi phạm ngữ cảnh/y khoa. Có thể cấu hình `COMMUNITY_BLOCKED_TERMS` trong `.env`; hàng đợi báo cáo và quyết định admin xử lý các trường hợp còn lại.

## PostgreSQL và triển khai

PostgreSQL dùng migration thay vì `init-db`:

```powershell
python database/manage.py upgrade system
```

Migration `system_0003` tạo community, `system_0004` tạo auth và `system_0005` bổ sung kiểm duyệt/chứng chỉ/quyền admin. Không seed tài khoản/chuyên mục. RLS, guard và audit bảo vệ từng dòng; app thường không đọc được bản băm mật khẩu hoặc tự nâng quyền admin. Cấu hình `AUTH_DATABASE_URL` bằng login server riêng được cấp role `meditwin_system_auth`; xem [auth/README](../../backend/app/modules/auth/README.md). Migration và cấp admin dùng tài khoản vận hành riêng.

Production cần khóa JWT ngẫu nhiên ít nhất 32 byte trong secret store, HTTPS, bảo vệ và sao lưu database cùng thư mục `COMMUNITY_EVIDENCE_DIR`. Khóa local `.env.jwt-key`, database và ảnh chứng chỉ nằm ngoài Git. Client dùng `MEDITWIN_API_URL` lúc build; đổi máy chủ cần build lại.

WebSocket hiện phát sự kiện trong một tiến trình API; cần pub/sub chung trước khi chạy nhiều worker. Forum/chat cần mạng. Thẻ xét nghiệm chưa có nguồn server tương ứng, nên chỉ cung cấp thẻ đơn thuốc thật có sẵn. Chưa có email xác minh/khôi phục mật khẩu, thông báo đẩy hoặc đồng bộ chat ngoại tuyến. Bản local chưa phải môi trường hosting production.

## Kiểm thử

Kiểm thử dùng database và ảnh riêng trong thư mục tạm, không ghi nội dung thử vào database đang sử dụng.

```powershell
cd backend
./.venv/Scripts/python -m pytest tests/test_config.py tests/test_auth.py tests/test_forum_product.py tests/test_community.py tests/test_community_realtime.py -q
cd ../MediTwinUI
flutter test test/auth_session_test.dart test/community test/community_screens_test.dart
cd ../AdminDoctorUI
flutter test test/auth_session_test.dart test/community_api_test.dart test/community_widgets_test.dart
cd admin_web
flutter test
cd ../..
dart run scripts/check_encoding.dart
```

Kết quả ngày 16/10/2026: 40 bài backend được xác nhận qua các lượt chạy; 25 bài bệnh nhân, 13 bài bác sĩ và 10 bài admin đạt. Lượt cuối riêng cấu hình/forum có 17 bài đạt, bao gồm chặn quyết định trên nội dung cũ, giữ lịch sử và từ chối JWT trong URL WebSocket. Phân tích tĩnh các phần thay đổi sạch, cả ba build web thành công. Migration PostgreSQL 001–005, quyền auth/admin, RLS, báo cáo lại sau sửa, lịch sử bất biến và downgrade chạy bằng PostgreSQL PGlite tạm. Kiểm thử PostgreSQL ngoài cần `RUN_POSTGRES_TESTS=1` và `SYSTEM_DB_TEST_URL`. Các lỗi cabinet/overflow ngoài cộng đồng ở commit gốc không được tính là đã sửa.
