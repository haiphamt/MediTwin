# Nghiệm thu push Android và tủ thuốc cá nhân — 15/10/2026

Mã nền: `main` tại commit `091b309077c9652aefa9c195f3336e701154b0a6`, mới hơn `user-ui` khi lấy mã. Các thay đổi hiện nằm trong checkout `latest`, chưa commit/push.

## Kết quả

| Hạng mục | Kết quả cuối |
|---|---|
| Backend unit/integration/regression | 67 passed; 1 module PostgreSQL được tách chạy riêng |
| PostgreSQL runtime, JWT Firebase thật, app/worker RLS | 2 passed |
| Hợp đồng database, gồm hai PostgreSQL thật | 12 passed |
| Flutter unit/widget, gồm responsive 320dp | 38 passed |
| Flutter analyze | Không có vấn đề |
| Android native integration trên AVD API 37 | 3 passed |
| APK Android debug, entrypoint ứng dụng thường | Build và cài thành công |

Các bài thử dùng dữ liệu giả và tài khoản Firebase QA riêng. Không dùng hồ sơ bệnh nhân thật.

## Đã kiểm chứng

- Tủ thuốc cá nhân ghi SQLite thật: thêm, đổi số lượng, xóa mềm, lưu qua lần mở lại; chặn kho âm và truy cập tài khoản khác. Xóa thuốc hủy các lịch/nhắc tương ứng.
- Flutter → Firebase Auth → API → PostgreSQL: đăng ký thiết bị, đẩy mutation thêm/xóa thuốc, kéo delta, không có lỗi đồng bộ ở ca native.
- Nhắc cục bộ được Android phát khi app ở Home; native test kiểm tra notification thực tế và hủy lịch.
- FCM gửi thật từ backend và hiển thị native khi foreground/background. Thử riêng đã xác nhận **không có PID của app trước khi gửi**, sau đó FCM khởi động lại tiến trình và khay Android có thông báo đúng tiêu đề/nội dung. Không dùng `force-stop` cho ca này.
- Cảnh báo bỏ lỡ hai cữ được worker sinh từ PostgreSQL QA với grant caregiver thật, FCM chấp nhận và Android nhận cảnh báo. Cooldown 4 giờ, quyền hết hạn/thu hồi, người dùng bị khóa và thành viên thường được kiểm tra tự động; nhắc định kỳ của caregiver mặc định tắt.
- Payload FCM chỉ chứa data để app kiểm tra người nhận trước khi hiển thị; native test chặn tài khoản khác và thông báo cũ sau đăng xuất. Mỗi lần nhận đọc lại preferences để không dùng cache cũ giữa isolate nền và màn hình đăng nhập.
- Retry chỉ gửi lại thiết bị lỗi; token trùng không tạo hai lần gửi, token hết hiệu lực được thu hồi. Thiếu cấu hình Firebase hoặc không có thiết bị không bị ghi nhận giả là đã gửi.
- API thử push trên môi trường cục bộ sạch trả 401 nếu chưa xác thực.

Ảnh khay thông báo Android sau ca tiến trình đã đóng, chỉ chứa nội dung QA:

![FCM thật và cảnh báo caregiver trên Android](android-fcm-terminated-notification.png)

## Phạm vi và giới hạn

- Đã kiểm tra trên Android emulator của Android Studio; chưa kiểm tra điện thoại vật lý và iOS. Không cam kết banner khi người dùng tắt kênh thông báo, bật chế độ hạn chế của hệ điều hành hoặc force-stop app.
- Mốc 20/40/60 phút và khóa 23:59 được kiểm tra bằng thời điểm mô phỏng trong test; không phải đã chờ qua tất cả các mốc thời gian thật trên điện thoại.
- Giao diện Gia đình/kết nối còn dùng mock. Luồng cấp/nhận lời mời trên UI chưa kết nối backend; quyền push chỉ dựa trên grant/share/membership canonical có hiệu lực trong System DB. Cần hoàn thiện luồng này trước khi demo tự cấp quyền caregiver từ UI.
- Inbox trong app chưa có API lưu lịch sử; nhận thông báo Android không đồng nghĩa đã có inbox đồng bộ.
- Có cảnh báo tương thích tương lai từ plugin Firebase với Kotlin Gradle Plugin; build hiện tại thành công. Backend còn cảnh báo deprecation trong thư viện và mã cũ, không phải lỗi kiểm thử.

## Dọn môi trường và chạy lại

Tài khoản Firebase QA, DB/volume QA và dữ liệu app QA đã được xóa; APK kiểm thử được thay bằng ứng dụng thường không nhúng custom token. Cấu hình Firebase thật và khóa mã hóa được giữ riêng, bị Git ignore. DB cục bộ phát triển mới chỉ có schema, không có bệnh nhân QA.

Xem [hướng dẫn triển khai với team](../docs/08-trien-khai-push-team.md) để cấu hình Firebase, quản lý secret, chạy API + worker + Flutter và nghiệm thu thủ công.
