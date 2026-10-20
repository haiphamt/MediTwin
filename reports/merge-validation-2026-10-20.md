# Kiểm chứng tích hợp GitHub và code local — 20/10/2026

Repository: `D:\Projects\AISC26\latest`, nhánh `main`, remote `https://github.com/haiphamt/MediTwin.git`.

Nhánh bàn giao theo lựa chọn của người dùng: `user-ui`. Bản này dựa trên baseline `main` đã kiểm thử bên dưới; lịch sử `origin/user-ui` được giữ nguyên khi cập nhật nhánh.

Đã cập nhật từ `091b309077c9652aefa9c195f3336e701154b0a6` lên `94e2eca8a65611b7d0e95d514cb0cde5a977c243` (9 commit). Đã ghép lại thay đổi local và giải quyết 27 file conflict. Tại mốc nghiệm thu, code tích hợp nằm trong working tree, chưa commit hoặc push; Git không còn unmerged entry, staging trống và `git diff --check` đạt.

## Rà file trước khi push

Build Flutter, cache, môi trường Python QA, log runtime, `.env`, database local và cấu hình Firebase được Git bỏ qua. Hai file `ios/Flutter/Generated.xcconfig` chứa đường dẫn riêng của máy đã được bỏ theo dõi và bổ sung ignore; file trên máy vẫn giữ để build. Danh sách thay đổi chuẩn bị commit không có file đuôi tạm/log/APK hoặc file lớn hơn 5 MiB; lượt quét mẫu private key/API token không phát hiện kết quả. Báo cáo và ảnh trong `reports/` là bằng chứng kiểm thử được giữ có chủ đích.

## Bảo toàn code local

Trước khi cập nhật đã lưu 97 file tracked thay đổi và 33 file untracked. Sau tích hợp đã đối chiếu, không thiếu đường dẫn untracked ban đầu nào. File bị ignore như `.env` vẫn nằm tại chỗ, không thuộc snapshot Git.

- Snapshot gốc: `refs/codex/local-backup-20261020-085720` (`84e4aa33b7fddd2a4aa049d390ca5e2de447b573`).
- Snapshot chuẩn hóa: `refs/codex/local-backup-20261020-normalized` (`72109ae505b7729537d68b493a74a5433dc43242`).
- Stash vẫn giữ: `7a71170ba0e8d47bb06184f70586f902b336d9bc`, thông điệp `Safety backup before integrating origin/main 2026-10-20`.

## Các điểm đã ghép và sửa

- Giữ luồng thuốc cá nhân/SQLite/sync/nhắc thuốc local, bổ sung routes và API cộng đồng, chat, OCR từ upstream.
- Dùng chung phiên MediTwin JWT cho mobile, đồng bộ, thông báo và chatbot; Firebase đã xác minh có thể đổi sang phiên backend. Đăng nhập JWT có hồ sơ mobile ổn định. Token refresh giữ profile; đăng xuất thu hồi phiên.
- Backend xác minh danh tính từ token, không tin `user_id` do client gửi cho chatbot. Truy vấn tồn kho dùng schema chuẩn và giới hạn theo hồ sơ/quyền chia sẻ.
- Đồng bộ kiểu UUID và cấu hình database giữa PostgreSQL/SQLite; giữ dữ liệu, trường và route cần thiết của cả hai bên.
- Sửa layout đăng nhập bệnh nhân, badge đăng nhập bác sĩ và header cộng đồng bị tràn ở màn hình nhỏ/chữ lớn. Bộ kiểm tra responsive chuyển tiếp cả lỗi Flutter ngoài layout để tránh bỏ sót.
- Khi mở APK chính đã phát hiện app chờ Firebase trước `runApp`. Đã chuyển khởi tạo dịch vụ sang sau frame đầu, giới hạn thời gian chờ Firebase, bảo vệ phiên trước kết quả restore đến muộn và thêm regression test cho dịch vụ treo/lỗi.
- Cập nhật mock/test cũ theo API và màn hình hiện tại; tách unit test backend khỏi secret store và dịch vụ thật trong `.env`.

## Kết quả kiểm thử

| Phạm vi | Kết quả |
|---|---|
| Backend pytest | 156 đạt, 1 mục tích hợp tùy chọn bỏ qua, 0 lỗi |
| Flutter bệnh nhân | 80 đạt |
| Flutter bác sĩ | 15 đạt |
| Flutter admin | 13 đạt |
| Database | 16 đạt: 6 SQLite + 10 PostgreSQL thật |
| Android native | 1 đạt: persistence, đặt/hủy báo thức, thông báo khi ở nền |
| Tổng test đạt | **281** |
| Flutter analyze | Cả 3 dự án: `No issues found` |
| Build web | Bệnh nhân, bác sĩ, admin đều thành công |
| Android APK debug | Build thành công, APK chính được giữ riêng trước khi chạy integration test |
| Mở APK chính trên Android API 37 | Cài thành công, cold start `Status: ok`, tiến trình sống, giao diện onboarding hiển thị; không có lỗi Dart/layout/crash trong log kiểm tra |
| Kiểm tra import/asset | 0 import local thiếu; 5 migration SQLite đóng gói khớp nguồn |

Responsive sweep của 16 màn hình bệnh nhân chạy mỗi màn qua 48 tổ hợp: rộng 320/375/768/1440dp, dọc/ngang, chữ 1/1.5/2 lần, sáng/tối. Đây là kiểm tra layout; không phải benchmark hiệu năng trên thiết bị người dùng.

PostgreSQL QA dùng hai container riêng, cổng 56532/56533, không dùng database phát triển của người dùng. Migration và chuỗi API thật đã đạt: đăng ký → JWT → tạo hồ sơ mobile → sync pull → chatbot truy cập DB → kiểm tra input OCR → đăng xuất → token cũ bị từ chối. Không gọi Gemini hoặc gửi FCM thật trong chuỗi này.

## Bằng chứng và chạy lại

- JUnit backend: `reports/merge-backend-junit.xml`.
- Log chạy QA và script điều phối trên máy: `.git/codex-pull-check/` (`patient-test-final.txt`, `doctor-test-final.txt`, `admin-test-final.txt`, `database-final.txt`, `android-native-test.txt`, các log build).
- APK chính: `MediTwinUI/build/merge-20261020/app-debug.apk`.
- SHA-256 APK: `fe4793a618d50c6f37e810e18ee5d5101fd8db3c388cee0e4ea8e0c5d3593d1d`.
- Ảnh giao diện sau khởi động: `reports/android-main-startup-2026-10-20.png`; log và kết quả máy đọc được: `.git/codex-pull-check/android-main-runtime.txt`, `android-main-smoke.json`.
- Flutter: `D:\Projects\AISC26\.tools\flutter\bin\flutter.bat` (3.47.7/Dart 3.13.5).
- Python QA: `.qa-runtime\Scripts\python.exe` (3.13.15).

Các lệnh cơ bản, chạy trong thư mục dự án tương ứng:

```text
flutter analyze --no-pub
flutter test test --no-pub
flutter build web --no-pub
python -m pytest tests --junitxml=../reports/merge-backend-junit.xml
```

Android trên Windows cần thư mục tạm ngắn cho JDK theo `docs/08-trien-khai-push-team.md`; script QA truyền `-Djdk.net.unixdomain.tmpdir` và `-Djava.io.tmpdir` cho riêng tiến trình build. Không đổi cấu hình Java toàn máy.

## Phạm vi chưa xác nhận

- Đẩy FCM thật và Gemini thật chưa được kiểm chứng ở bản tích hợp. Emulator ghi nhận Firebase `BAD_CONFIG`/đăng ký dịch vụ thất bại với cấu hình hiện có. Cần cấu hình Firebase hợp lệ để xác nhận push end-to-end; app phải vẫn mở được khi dịch vụ này lỗi.
- Một mục kiểm thử tích hợp notification PostgreSQL/Firebase bật bằng biến môi trường vẫn bị bỏ qua trong pytest mặc định. Kiểm tra schema/API PostgreSQL và thông báo local Android ở trên đã chạy riêng.
- Chưa kiểm tra iOS, máy Android vật lý, release ký số, tải đồng thời, hoặc hiệu năng mạng/thiết bị ngoài môi trường QA. APK cung cấp là bản debug.
- Backend còn cảnh báo deprecation từ thư viện/datetime; Android build còn cảnh báo tương thích Kotlin plugin cho phiên bản Flutter tương lai. Build hiện tại đạt.
- Cold start bản debug trên emulator mất khoảng 12,2 giây và Android có log skipped frames. Lượt này xác nhận app vẽ được giao diện và không treo vì Firebase; chưa chứng minh hiệu năng release hoặc độ mượt trên máy thật.
- Báo cáo này xác nhận phạm vi tích hợp và kiểm thử đã chạy, không thay thế audit mức hoàn thiện sản phẩm. Các màn hình/chức năng dùng dữ liệu mẫu còn được ghi trong audit lịch sử `reports/system-audit-2026-10-15.md`.
