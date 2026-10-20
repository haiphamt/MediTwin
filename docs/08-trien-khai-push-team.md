# Triển khai lại MediTwin với team

Mã đã sửa nằm ở checkout `latest`. Nhánh `main` mới hơn `user-ui` tại thời điểm lấy mã. Không đưa thư mục secrets, .env hoặc APK kiểm thử chứa token QA lên Git.

## 1. Phân chia cấu hình

| File/giá trị | Ai cần | Cách quản lý |
|---|---|---|
| `MediTwinUI/android/app/google-services.json` | Người build Android/CI Android | Tải từ cùng Firebase project và đúng package `com.example.meditwin`; cấp riêng qua kho cấu hình của team. File này chứa định danh và API key phía client, không phải private key Admin. |
| `backend/secrets/firebase-credentials.json` | Máy chạy backend/worker | Secret manager hoặc file chỉ tài khoản dịch vụ đọc được; không đưa vào Flutter, APK, Docker image hay Git. Frontend không cần file này. |
| `PUSH_TOKEN_ENCRYPTION_KEY` | Backend/worker | Cùng một khóa cho các instance dùng chung kho token. Lưu bền vững và sao lưu riêng; không tạo lại mỗi lần deploy. |
| URL/mật khẩu PostgreSQL, Redis | Backend/worker | Biến môi trường hoặc secret manager; không truyền bằng `--dart-define`. |
| `MEDITWIN_API_URL` | Flutter | URL API công khai; bản triển khai dùng HTTPS. Không đặt secret trong Dart define vì có thể trích xuất từ APK. |

Cấu hình Firebase client được thiết kế để phân phối cùng ứng dụng; quyền dữ liệu không dựa vào việc giấu API key client. Dự án vẫn ignore file này theo yêu cầu của team. [Tài liệu Firebase về config](https://firebase.google.com/docs/projects/learn-more#config-files-objects).

Nếu private key Admin hoặc `.env` đã từng bị commit, xóa khỏi Git ở hiện tại chưa đủ: thu hồi khóa cũ, tạo khóa mới trên Firebase/Google Cloud và xử lý lịch sử Git. Không gửi khóa vào chat nhóm, issue hoặc ảnh chụp màn hình.

## 2. Chuẩn bị Firebase

1. Dùng Firebase project của team; Android app phải có đúng package phía trên.
2. Bật Authentication → Sign-in method → Email/Password. Không cần bật email link hoặc nâng gói trả phí để thử FCM này.
3. Tải cấu hình Android vào vị trí trong bảng. Tài khoản người dùng phải xác minh email trước khi đăng nhập backend.
4. Người vận hành backend lưu service account riêng. Người nhận khóa chỉ nên là người quản trị backend/CI cần sử dụng nó.

## 3. Chạy môi trường phát triển mới

Các lệnh bên dưới chạy ở **gốc repository**, PowerShell. Cần Python, Docker Desktop đang chạy, Flutter trong PATH và Android Studio với AVD có Google APIs/Google Play.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt -r database/requirements.txt
docker compose -p meditwin -f database/docker-compose.yml up -d system-db drug-db

# Dùng IPv4 để khớp port DB chỉ mở trên localhost.
$env:SYSTEM_DB_URL='postgresql+psycopg://meditwin:meditwin_dev@127.0.0.1:55432/meditwin_system'
$env:DRUG_DB_URL='postgresql+psycopg://meditwin:meditwin_dev@127.0.0.1:55433/meditwin_drug'
.\.venv\Scripts\python.exe database/manage.py upgrade all
```

Mật khẩu trong ví dụ Docker chỉ dành cho phát triển cục bộ. Máy chủ thật phải dùng thông tin đăng nhập riêng.

Người quản trị DB áp dụng `database/operations/notification-worker-rls.sql` bằng kết nối migration/admin, sau khi chạy migration. Đây là ngoại lệ sửa quyền worker đã được chủ dự án đồng ý: không đổi bảng/cột hoặc tắt RLS người dùng. Ví dụ với DB Docker ở trên:

```powershell
Get-Content database/operations/notification-worker-rls.sql -Raw |
  docker compose -p meditwin -f database/docker-compose.yml exec -T system-db psql -v ON_ERROR_STOP=1 -U meditwin -d meditwin_system
```

Tạo `backend/.env` từ `backend/.env.example`, sửa URL DB phù hợp rồi chạy:

```powershell
.\.venv\Scripts\python.exe backend/scripts/configure_push.py
```

Script chỉ tạo khóa mã hóa nếu chưa có, không in khóa. Đặt service account vào đường dẫn trong bảng. Giữ `ENABLE_LEGACY_API=false`: các REST prototype cũ tin user ID từ client và không dùng cho triển khai.

Mở **hai terminal** ở gốc repository:

```powershell
# Terminal API
.\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 8000
```

```powershell
# Terminal worker
Set-Location backend
..\.venv\Scripts\python.exe -m app.workers.run_notifications
```

Mở AVD rồi chạy ở terminal thứ ba:

```powershell
Set-Location MediTwinUI
flutter pub get
flutter run -d emulator-5554 --dart-define=MEDITWIN_API_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` dành cho Android emulator. Thiết bị thật phải dùng địa chỉ API mà thiết bị truy cập được. Bản release phải dùng HTTPS. Không mở PostgreSQL/Redis trực tiếp ra Internet cho frontend kết nối.

## 4. Đưa lên server/CI

1. Provision PostgreSQL/Drug DB, chạy các migration hiện có và policy worker đã duyệt bằng tài khoản vận hành riêng.
2. Tạo tài khoản đăng nhập DB riêng cho dịch vụ. Backend cần chuyển role nội bộ `meditwin_system_app`/`meditwin_system_worker` theo transaction; người dùng trong app không nhận thông tin đăng nhập DB. Không dùng tài khoản migration/superuser cho dịch vụ sản phẩm.
3. Nạp `.env`/secret qua hệ thống triển khai; mount service account vào backend. Giữ nguyên khóa mã hóa và kho token giữa các lần triển khai.
4. Một backend host có thể dùng `PUSH_TOKEN_STORE=file` trên ổ bền vững. Nhiều host dùng `PUSH_TOKEN_STORE=redis` với Redis riêng và cùng khóa mã hóa; không dùng file cục bộ riêng cho từng instance.
5. Chạy API và **một bộ worker scheduler** được supervisor/container tự khởi động lại. Worker nhận cùng cấu hình Firebase, DB và kho token. Chỉ chạy API sẽ không có cảnh báo người chăm sóc từ lịch trình.
6. Đặt API sau HTTPS/reverse proxy. Build Flutter với `--dart-define=MEDITWIN_API_URL=https://<ten-mien>/api/v1`. CI Android chỉ cần config client và khóa ký ứng dụng, không cần private key Firebase Admin.
7. Giữ đồng hồ server đồng bộ. Xác thực JWT vẫn kiểm tra chữ ký, project, email đã xác minh và tài khoản bị thu hồi; có dung sai lệch đồng hồ 30 giây.

## 5. Checklist nghiệm thu với team

- Đăng ký bằng email thử của chính người kiểm thử, xác minh email, đăng nhập. Không dùng tài khoản bệnh nhân thật để demo.
- Bật Thông báo và Báo thức & lời nhắc trên Android. Trong Hồ sơ → Thông báo và nhắc thuốc, trạng thái phải báo máy chủ đã đăng ký thiết bị.
- Thêm thuốc, thoát/mở lại app, kiểm tra tồn kho còn đúng. Xóa thuốc và kiểm tra các lịch nhắc tương ứng được hủy.
- Tạo lịch gần hiện tại, bấm Home: kiểm tra banner/âm báo; xác nhận “ĐÃ UỐNG” chỉ ghi nhận một lần và hủy các lần nhắc lại. Kiểm tra không mạng cho nhắc cục bộ.
- Dùng nút **Thử thông báo từ máy chủ** trong cùng màn hình cài đặt: app chỉ xếp hàng cho chính tài khoản đang đăng nhập; worker phải đang chạy. Nút này kiểm tra cả đường backend → Firebase → Android.
- Kiểm tra lịch 20 phút × tối đa 3 lần, dừng sau khi đã uống và khóa cữ lúc 23:59. Các mốc thời gian này có kiểm thử tự động; nếu nghiệm thu thời gian thật thì chờ đúng mốc, không đổi giờ thiết bị sản phẩm.
- Với người chăm sóc, dùng liên kết **đã được chấp nhận/cấp quyền thật trong System DB**. Nhắc định kỳ mặc định tắt theo hồ sơ; cảnh báo 2 cữ bỏ lỡ độc lập tùy chọn này, cooldown 4 giờ. Thành viên thường, quyền hết hạn hoặc bị thu hồi không được nhận.
- Màn hình Gia đình/luồng kết nối prototype còn dùng dữ liệu mô phỏng không được xem là bằng chứng đã cấp quyền backend. Không dùng API legacy hay sửa user ID để tạo quyền. Phần push chỉ tin các liên kết canonical có hiệu lực trong DB.
- Đăng xuất/đổi tài khoản: thông báo của tài khoản cũ phải bị bỏ qua. Android “Force stop” là thao tác chặn app của hệ điều hành; người dùng phải mở lại app. Phân biệt nó với về Home hoặc tiến trình bị hệ điều hành đóng.
- Khi thử liên tục trên AVD Android 37, máy đã hiện cảnh báo hệ thống “Notification cooldown is now on”; lúc đó kiểm tra cả khay thông báo, quyền kênh và cài đặt âm báo của Android. Không suy ra lỗi gửi chỉ từ việc banner không xuất hiện ở một lần thử dồn dập.

Push từ máy chủ dùng FCM; nhắc đúng giờ của chính người dùng dùng báo thức cục bộ để vẫn chạy khi mất mạng. WebSocket phục vụ kết nối trực tiếp khi app đang hoạt động và không thay thế đường đánh thức Android đã kiểm thử ở đây.

Chạy kiểm thử từ gốc repository:

```powershell
# Terminal test riêng; không dùng các biến SQLite này cho API/worker.
$env:SYSTEM_DATABASE_URL='sqlite://'
$env:DATABASE_URL='sqlite://'
.\.venv\Scripts\python.exe -m pytest backend/tests -q
.\.venv\Scripts\python.exe -m unittest discover -s database/tests -v
Set-Location MediTwinUI
flutter analyze
flutter test
```

Các ca PostgreSQL runtime và Android FCM dùng DB/tài khoản QA riêng, cần cấu hình fixture; không chạy chúng trên DB có dữ liệu người dùng. Token QA không được commit hoặc đưa vào APK phân phối.

## 6. Việc bạn cần làm tiếp

1. Đăng nhập bằng tài khoản thử của bạn, xác minh email; bật quyền thông báo và báo thức trên Android. Trong màn hình cài đặt thông báo, thử cả nút cục bộ và nút từ máy chủ.
2. Chia sẻ mã nguồn đã review với team. Người build Android nhận config client qua kho cấu hình riêng; chỉ người vận hành backend nhận service account và khóa mã hóa qua secret manager. Không gửi private key cho toàn nhóm frontend.
3. Khi triển khai server thật, đặt URL HTTPS vào bản Flutter, nạp secret phía server, chạy migration + policy worker qua quản trị DB và giữ API/worker hoạt động. Đây chưa phải một bản đã deploy công khai.
4. Nghiệm thu thêm trên điện thoại Android thật trước phát hành. Muốn demo caregiver tự kết nối qua màn hình Gia đình, cần nối luồng cấp quyền UI với backend; phần prototype hiện tại chưa làm việc đó.

Trên máy đã kiểm thử, Flutter nằm ở `D:\Projects\AISC26\.tools\flutter\bin`. Nếu terminal chưa nhận lệnh Flutter, thêm đường dẫn này vào PATH của **phiên terminal hiện tại**. Với lỗi đường dẫn pipe JVM trên Windows, tạo thư mục `.java-tmp` tại gốc repository và đặt `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=<đường-dẫn-tuyệt-đối-không-dấu-cách>` trước khi build. Giữ giá trị này riêng cho môi trường cần nó.

## Ghi nhận audit 15/10/2026

App bệnh nhân analyze/test đã chạy lại; bác sĩ/admin analyze pass trong bản sao
tạm với dependency tương thích SDK. Lockfile bác sĩ/admin hiện chưa qua
`flutter pub get --enforce-lockfile` trên SDK cục bộ: cần đối chiếu SDK CI rồi
review cập nhật matcher/meta/test_api/vector_math. Không tự nâng dependency của
checkout chung chỉ để lấy kết quả pass. Chi tiết và các phần còn mock xem
[audit toàn hệ thống](../reports/system-audit-2026-10-15.md).
