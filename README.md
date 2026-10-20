> **Tiến độ 15/10/2026:** khoảng 50% toàn phạm vi, chưa tích hợp đầy đủ. Xem [PROJECT_STATUS](PROJECT_STATUS.md), [audit theo module](reports/system-audit-2026-10-15.md) và [API runtime](docs/05-kien-truc/dac-ta-api.md).

<p align="center">

  <a href="https://www.uit.edu.vn/" title="Trường Đại học Công nghệ Thông tin">
    <img src="https://i.imgur.com/WmMnSRt.png" alt="Trường Đại học Công nghệ Thông tin | University of Information Technology">
  </a>
</p>

<h1 align="center">MediTwin</h1>
<p align="center"><strong>Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình</strong><br>Nhóm MediXinh · Advanced Information Systems Contest 2026 (AISC'26)</p>

MediTwin tổ chức dữ liệu điều trị thành hồ sơ liên tục: từ đơn thuốc, tồn kho và lịch uống thuốc đến việc chăm sóc người thân, tra cứu thông tin và kết nối bác sĩ. Dự án hướng đến người dùng cá nhân, người chăm sóc trong gia đình, bác sĩ và quản trị viên.

**Cập nhật ngày 17/10/2026:** phân hệ cộng đồng đã nối tài khoản, forum, tư vấn 1–1 và quản trị với database thật. Các phân hệ còn lại có mức độ hoàn thiện khác nhau; bảng dưới đây mô tả hiện trạng mã nguồn, không đồng nghĩa toàn bộ đồ án đã sẵn sàng triển khai production.

[Tổng quan](#tổng-quan-đồ-án) · [Hiện trạng](#hiện-trạng-từng-phân-hệ) · [Kiến trúc](#kiến-trúc-và-công-nghệ) · [Cấu trúc repo](#cấu-trúc-repository) · [Khởi chạy](#khởi-chạy) · [Kiểm thử](#kiểm-thử-và-ci) · [Tài liệu](#tài-liệu-dự-án) · [Lộ trình](#công-việc-tiếp-theo) · [Nhóm](#nhóm-thực-hiện)

## Tổng quan đồ án

Dự án kết hợp ba nhóm giá trị:

- **Quản lý điều trị:** tủ thuốc cá nhân/gia đình, phân biệt thuốc kê đơn và thuốc tự mua, đơn thuốc, lịch trình, xác nhận uống và theo dõi tồn kho.
- **Chăm sóc có kết nối:** người phụ thuộc, chia sẻ dữ liệu có phạm vi, nhắc lịch và cảnh báo cho người chăm sóc.
- **Hỗ trợ thông tin:** trợ lý AI, diễn đàn sức khỏe, bác sĩ đã xác minh và tư vấn riêng 1–1.

Phạm vi nghiệp vụ gồm **23 use case**, từ UC01 quản lý tủ thuốc đến UC23 khóa/mở tài khoản. Xem [đặc tả use case](docs/02-nghiep-vu/dac-ta-use-case.md), [vai trò và phân quyền](docs/01-tong-quan/vai-tro-va-phan-quyen.md) và [quy tắc nghiệp vụ](docs/02-nghiep-vu/quy-tac-nghiep-vu.md).

## Hiện trạng từng phân hệ

| Phân hệ | Đã có trong mã nguồn | Phần còn cần hoàn thiện/tích hợp |
|---|---|---|
| Tài khoản và phân quyền | Đăng ký bệnh nhân/bác sĩ, đăng nhập, JWT, refresh luân chuyển, logout thu hồi phiên; cấp admin bằng công cụ server | Email xác minh/khôi phục mật khẩu; tích hợp danh tính thật cho các API cũ ngoài cộng đồng |
| Tủ thuốc và tồn kho | API tủ thuốc, chia sẻ, tồn kho, biến động kho, hạn dùng; mô hình tách nguồn kê đơn/tự mua và nghiệp vụ chống âm kho | Nối toàn bộ giao diện với dữ liệu thật, thống nhất API cũ/mới và xử lý các lỗi kiểm thử cabinet còn tồn tại |
| Đơn thuốc và OCR | Mô hình đơn thuốc/chi tiết thuốc; API nhận dữ liệu đơn đã bóc tách để nhập tủ | Khép kín quét ảnh → OCR có cấu trúc → người dùng duyệt → lưu đơn; giao diện quản lý đơn thật |
| Lịch uống thuốc và tuân thủ | API lịch trình/cữ hôm nay, ghi nhận uống và trừ kho; worker mở rộng lịch, quét nhắc phụ/cữ bỏ lỡ | Báo thức cục bộ, xử lý khi app đóng, giao diện tuân thủ và luồng đầu cuối trên thiết bị |
| Gia đình và người phụ thuộc | Schema/models, quyền chia sẻ, một số API chia sẻ tủ và nghiệp vụ cảnh báo người chăm sóc | API/giao diện nhóm gia đình đầy đủ, quản lý người phụ thuộc và nhận cảnh báo trên thiết bị |
| Hồ sơ sức khỏe | Schema/models cho hồ sơ, nền tảng phân quyền và khung giao diện | Nối dữ liệu thật cho chỉ số sức khỏe, vaccine, xét nghiệm và các màn hình hồ sơ |
| Đồng bộ và ngoại tuyến | API push/pull, cursor `server_seq`, xử lý xung đột; SQLite client và 5 migration | Repository local cho các module, điều phối đồng bộ và kiểm thử mất mạng đầu cuối; forum/chat hiện cần mạng |
| Dữ liệu thuốc | Drug DB riêng, quản lý phiên bản/SCD2, provenance/evidence và gateway lấy thông tin thuốc | Nhập và duyệt bộ dữ liệu có nguồn hợp lệ; nối tra cứu trên ứng dụng |
| Trợ lý AI | `POST /api/chat` nhận chữ/ảnh, nhận diện intent, Gemini và ngữ cảnh đơn do client gửi | Tích hợp lại giao diện, kiểm soát cấp quyền đọc hồ sơ theo phiên ở server; giọng nói và RAG hồ sơ đầy đủ |
| Forum cộng đồng | Dữ liệu thật: chuyên mục, tìm kiếm/lọc/phân trang, bài viết, bình luận, thích, sửa/xóa của chủ sở hữu | Mở rộng chính sách nội dung theo nhu cầu vận hành; thông báo đẩy |
| Tư vấn bác sĩ 1–1 | Danh bạ đã xác minh, yêu cầu kết nối/chấp nhận/từ chối, WebSocket, đã đọc, thẻ đơn thuốc có kiểm tra quyền | Chia sẻ xét nghiệm khi có nguồn server; thông báo đẩy và chat ngoại tuyến |
| Quản trị | Đăng nhập admin, tổng quan cộng đồng, chuyên mục, báo cáo bài/bình luận, ảnh chứng chỉ riêng tư và duyệt/từ chối/đình chỉ bác sĩ | Quản lý khóa/mở người dùng và thống kê toàn hệ thống |

**Luồng đang mở trong ba ứng dụng là luồng cộng đồng:** bệnh nhân đăng ký/đăng nhập → forum/tin nhắn/tài khoản; bác sĩ đăng ký/đăng nhập → xác minh → forum/tư vấn; admin đăng nhập → tổng quan/kiểm duyệt/chuyên mục/xác minh. Các màn hình thuốc, gia đình, sức khỏe và AI cũ vẫn giữ trong mã nguồn, chờ hoàn tất tích hợp trước khi đưa lại vào điều hướng.

### Cộng đồng dùng dữ liệu thật

- Không tự tạo tài khoản, bác sĩ, bài viết, báo cáo hay chuyên mục mẫu khi khởi động. Database rỗng được hiển thị đúng trạng thái rỗng; admin tạo chuyên mục đầu tiên.
- Mật khẩu được băm scrypt; JWT kiểm tra hạn, issuer và phiên thiết bị. Client giữ phiên trong bộ nhớ, tải lại ứng dụng cần đăng nhập lại.
- Nội dung vi phạm cụm từ cấu hình/spam liên kết bị chặn khi gửi. Báo cáo bài và bình luận được admin xử lý với lý do; quyết định giữ bản nội dung đã duyệt và chặn xử lý phiên bản cũ nếu tác giả vừa sửa.
- Chứng chỉ bác sĩ là ảnh PNG/JPEG tải lên thật, lưu riêng và chỉ admin xem qua API có xác thực. Huy hiệu/danh bạ phụ thuộc trạng thái xác minh hiện tại ở server.
- Tin nhắn và thẻ đơn thuốc chỉ được đọc bởi thành viên hội thoại; gửi lại tin không tạo trùng theo mã yêu cầu.

Xem [hướng dẫn cộng đồng](docs/06-quy-trinh/chay-thu-cong-dong.md) và [cấu hình xác thực](backend/app/modules/auth/README.md).

## Kiến trúc và công nghệ

Repo tổ chức theo **monorepo**: ba giao diện Flutter gọi FastAPI, dữ liệu server tách System DB và Drug DB. SQLite trên thiết bị là nền tảng cho lộ trình ngoại tuyến. Bản cộng đồng local có thể dùng SQLite lưu bền vững ở backend để chạy độc lập.

| Thành phần | Công nghệ và vai trò |
|---|---|
| Ứng dụng bệnh nhân | Flutter/Dart, Riverpod, GoRouter; SQLite `sqflite` cho nền tảng local |
| Ứng dụng bác sĩ | Flutter/Dart, Riverpod, GoRouter; HTTP/WebSocket cho forum và tư vấn |
| Cổng quản trị | Flutter Web, Riverpod; dashboard cộng đồng, kiểm duyệt và xác minh |
| Backend | Python, FastAPI, SQLAlchemy, Pydantic; REST, WebSocket, JWT |
| System DB | PostgreSQL 16; tài khoản, hồ sơ, điều trị, tồn kho, chia sẻ, cộng đồng, audit và change feed |
| Drug DB | PostgreSQL 16 + pgvector; danh mục thuốc, phiên bản, bằng chứng và metadata phát hành |
| Local DB | SQLite; dữ liệu trên thiết bị, hàng đợi mutation và cursor đồng bộ |
| Tác vụ nền | Các worker nhắc lịch/outbox; tích hợp Redis/FCM cần cấu hình dịch vụ và thông tin xác thực |
| AI | Gemini qua HTTP; cần `GEMINI_API_KEY` để gọi dịch vụ thật |
| Migration và CI | Alembic, migration SQLite, Docker Compose cho database, GitHub Actions kiểm tra hợp đồng dữ liệu |

**Nguồn schema thực thi là `database/`.** Các bản SQL trong `docs/` là thiết kế lịch sử, không chạy trực tiếp. Migration System hiện gồm `system_0001` → `system_0005`; Drug DB dùng `drug_0001`. Quyền từng dòng (RLS), guard, audit và change feed thuộc lớp database; việc chạy nhiều worker/triển khai công khai cần cấu hình vận hành tương ứng.

## Cấu trúc repository

```text
MediTwin/
├── MediTwinUI/                  # Ứng dụng bệnh nhân
├── AdminDoctorUI/               # Ứng dụng bác sĩ
│   └── admin_web/               # Cổng quản trị Flutter Web
├── backend/
│   ├── app/core/                # Cấu hình, database, context và API contract
│   ├── app/modules/             # auth, community, cabinet, medication, sync, chatbot...
│   ├── app/workers/             # Lịch nhắc, mở rộng lịch, outbox thông báo
│   └── tests/                   # Unit, API và integration tests
├── database/                    # Migration, schema, Docker Compose, database tests
├── docs/                        # Nghiệp vụ, kiến trúc, giao diện, quy trình, QA
├── scripts/                     # Kiểm tra UTF-8 và quy ước mã nguồn
├── .github/workflows/           # Database contract CI
├── run_forum.py                 # Chạy backend + ba web app cộng đồng
├── run_meditwin.py              # Chạy backend + một Flutter app khi phát triển
└── PROJECT_STATUS.md            # Theo dõi công việc và lộ trình chi tiết
```

## Khởi chạy

### 1. Chuẩn bị

- Python **3.10+**; Flutter có Dart đáp ứng **`^3.12.2`** trong các `pubspec.yaml`.
- Git; Docker chỉ cần khi chạy PostgreSQL bằng Compose.
- Các lệnh dưới dùng PowerShell, bắt đầu tại thư mục gốc repo.

```powershell
git clone https://github.com/haiphamt/MediTwin.git
cd MediTwin
python -m venv backend/.venv
./backend/.venv/Scripts/python -m pip install -r backend/requirements.txt
if (!(Test-Path backend/.env)) { Copy-Item backend/.env.example backend/.env }
```

Nếu mã nguồn đang ở nhánh tính năng, checkout nhánh đó trước khi chạy các bước còn lại. Không ghi đè `.env` hay database đang sử dụng.

### 2. Chạy luồng cộng đồng đầy đủ

Trong `backend/.env`, đặt đường dẫn tuyệt đối đến database local của bạn:

```dotenv
SYSTEM_DATABASE_URL=sqlite:///D:/duong-dan/MediTwin/backend/forum.db
COMMUNITY_ALLOW_DEV_IDENTITY=false
```

`DATABASE_URL` là alias tương thích; nếu cùng khai báo với `SYSTEM_DATABASE_URL`, cả hai phải trỏ cùng database.

Khởi tạo schema rỗng, khóa đăng nhập và admin đầu tiên:

```powershell
cd backend
./.venv/Scripts/python -m app.modules.auth.cli init-secret
./.venv/Scripts/python -m app.modules.auth.cli init-db
./.venv/Scripts/python -m app.modules.auth.cli create-admin --email EMAIL_CUA_BAN
cd ..
python run_forum.py --build
```

Lệnh tạo admin yêu cầu nhập mật khẩu riêng trong terminal. Bệnh nhân/bác sĩ tự đăng ký ở ứng dụng tương ứng. `init-db` dành cho SQLite mới, chỉ tạo bảng còn thiếu và không nâng cấp bảng cũ; PostgreSQL dùng migration. Các lần sau chạy `python run_forum.py`; `Ctrl+C` dừng dịch vụ do lệnh tạo. Flutter cần có trong `PATH` hoặc đặt `FLUTTER_ROOT`.

| Thành phần | Địa chỉ mặc định |
|---|---|
| Bệnh nhân | http://localhost:8091 |
| Bác sĩ | http://localhost:8092 |
| Admin | http://localhost:8093 |
| API và Swagger | http://localhost:8011/docs |

Chi tiết cấu hình thiết bị thật/Android Emulator, thư mục chứng chỉ, PostgreSQL và các bước kiểm tra nằm trong [hướng dẫn chạy cộng đồng](docs/06-quy-trinh/chay-thu-cong-dong.md).

### 3. Chạy backend và phát triển từng module

Chạy riêng backend từ repo root:

```powershell
./backend/.venv/Scripts/python -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 8000
```

Swagger ở `http://localhost:8000/docs`. Khi chạy Flutter riêng, truyền `--dart-define=MEDITWIN_API_URL=http://localhost:8000` trong thư mục ứng dụng. Script `run_meditwin.py -d chrome` cũng chạy backend cổng 8000 và một Flutter app; script này không khởi tạo database/tài khoản.

Chatbot nằm cùng backend tại `POST /api/chat`, không cần dịch vụ chatbot riêng. Đặt `GEMINI_API_KEY` trong `backend/.env` để sử dụng Gemini thật. Worker lịch nhắc và outbox cần được tổ chức chạy riêng; việc khởi động API chưa đồng nghĩa các tác vụ định kỳ/FCM đã được triển khai.

### 4. Khởi tạo PostgreSQL

```powershell
python -m venv database/.venv
./database/.venv/Scripts/python -m pip install -r database/requirements.txt
cd database
docker compose up -d system-db drug-db
cd ..
./database/.venv/Scripts/python database/manage.py upgrade all
```

Cổng dev mặc định là `55432` cho System DB và `55433` cho Drug DB. Công cụ migration đọc `SYSTEM_DB_URL`/`DRUG_DB_URL` từ môi trường; backend đọc `SYSTEM_DATABASE_URL`/`DRUG_DATABASE_URL`. Khi đổi máy chủ, cấu hình đúng cả hai phía. PostgreSQL auth dùng login riêng được cấp role `meditwin_system_auth`; chi tiết trong [auth README](backend/app/modules/auth/README.md).

Migration không tự nạp nội dung forum. Thư mục seed dành cho kiểm thử/phát triển phải được gọi tường minh, không dùng làm dữ liệu người dùng thật. Hướng dẫn nguồn dữ liệu thuốc nằm trong [database README](database/README.md) và [tài liệu tích hợp của kho dữ liệu thuốc](https://github.com/NgKthy/medi-drug-database/blob/main/docs/integration/MEDITWIN_V01_ADAPTER.md).

## Kiểm thử và CI

Chạy nhóm kiểm thử tài khoản/cộng đồng từ repo root:

```powershell
cd backend
./.venv/Scripts/python -m pytest tests/test_config.py tests/test_auth.py tests/test_forum_product.py tests/test_community.py tests/test_community_realtime.py -q
cd ../MediTwinUI
flutter test test/auth_session_test.dart test/community test/community_screens_test.dart
cd ../AdminDoctorUI
flutter test test/auth_session_test.dart test/community_api_test.dart test/community_widgets_test.dart
cd admin_web
flutter test
```

Tại repo root: `dart run scripts/check_encoding.dart`. Kiểm tra định dạng và phân tích tĩnh trong từng app bằng `dart format --output=none --set-exit-if-changed lib test` và `flutter analyze`. Bộ kiểm thử toàn backend: `python -m pytest tests -q` từ `backend`; xem kết quả thực tế, không suy từ một nhóm test sang toàn dự án.

Database tests:

```powershell
./database/.venv/Scripts/python -m unittest discover -s database/tests -v
# Bật khi đã có PostgreSQL nâng cấp đúng schema:
$env:RUN_POSTGRES_TESTS = '1'
./database/.venv/Scripts/python -m unittest discover -s database/tests -v
```

Kiểm tra lại ngày **17/10/2026**: toàn backend có **78 bài đạt, 6 bài lỗi thuộc `test_cabinet.py`**; sáu lỗi này cũng tái hiện khi chạy toàn bộ backend ở mã gốc `091b309`. Nhóm cấu hình/tài khoản/cộng đồng gồm **40 bài đều đạt**. Các lỗi cabinet và overflow ở màn hình cũ ngoài cộng đồng vẫn cần xử lý; repo chưa được coi là toàn bộ test đều xanh.

Kiểm chứng giao diện ngày **16/10/2026**: 25 bài bệnh nhân, 13 bài bác sĩ và 10 bài admin đạt; cả ba build web thành công. Migration/RLS/auth/admin và downgrade 001–005 được chạy bằng PostgreSQL PGlite tạm. Nhóm PostgreSQL ngoài được bỏ qua khi chưa bật cấu hình.

Workflow [Database contract](.github/workflows/database.yml) chạy khi PR sửa `database/**` hoặc file workflow, và khi push các thay đổi đó vào `main`. Workflow khởi tạo PostgreSQL 16/pgvector, nâng cấp schema và chạy database tests; chưa phải pipeline build/deploy đầy đủ cả ba app.

## Tài liệu dự án

| Chủ đề | Tài liệu |
|---|---|
| Mục tiêu, phạm vi, đối tượng | [Tổng quan dự án](docs/01-tong-quan/tong-quan-du-an.md) |
| Nghiệp vụ và nghiệm thu | [Use case UC01–UC23](docs/02-nghiep-vu/dac-ta-use-case.md), [User stories](docs/02-nghiep-vu/user-stories.md), [Ma trận truy vết](docs/03-yeu-cau/ma-tran-truy-vet.md) |
| Kiến trúc và bảo mật | [Kiến trúc tổng thể](docs/05-kien-truc/kien-truc-tong-the.md), [An toàn và bảo mật](docs/05-kien-truc/an-toan-va-bao-mat.md) |
| Database thực thi | [Database README](database/README.md), [Tài liệu đầy đủ](database/DATABASE_DOCUMENTATION.md), [Runbook vận hành](database/OPERATIONS.md) |
| Chạy cộng đồng | [Cài đặt và luồng kiểm tra](docs/06-quy-trinh/chay-thu-cong-dong.md), [Auth và cấp admin](backend/app/modules/auth/README.md) |
| Mỗi ứng dụng | [Bệnh nhân](MediTwinUI/README.md), [Bác sĩ](AdminDoctorUI/README.md), [Admin Web](AdminDoctorUI/admin_web/README.md), [Backend](backend/README.md) |
| Phát triển và QA | [Quy trình Git](docs/06-quy-trinh/quy-trinh-git.md), [Quy chuẩn lập trình](docs/06-quy-trinh/quy-chuan-lap-trinh.md), [Quy trình QA](docs/07-kiem-thu/quy-trinh-qa.md) |
| Tiến độ chi tiết | [PROJECT_STATUS.md](PROJECT_STATUS.md), [workflow.md](workflow.md) |

Các tài liệu thiết kế/lộ trình thể hiện cả trạng thái mục tiêu; khi đối chiếu tính năng đã chạy, đọc bảng hiện trạng ở trên và README của phân hệ tương ứng.

## Công việc tiếp theo

1. Nối các module tủ thuốc, đơn thuốc, hồ sơ và gia đình với tài khoản/dữ liệu thật; hoàn thiện phân quyền các API cũ.
2. Khép kín lịch thuốc → báo thức local → xác nhận uống → trừ kho → đồng bộ; kiểm thử mất mạng và khi app đóng.
3. Hoàn thiện OCR có bước người dùng duyệt, dữ liệu thuốc có provenance và tra cứu trên client.
4. Hoàn thiện cấp quyền AI theo phiên ở server, tích hợp giao diện trợ lý; nghiên cứu phần giọng nói theo thiết kế.
5. Mở rộng quản trị người dùng; hoàn thiện thông báo đẩy, vận hành worker, backup/restore, HTTPS và triển khai môi trường dùng chung. WebSocket cần pub/sub trước khi chạy nhiều API worker.

Theo dõi công việc chi tiết trong [PROJECT_STATUS.md](PROJECT_STATUS.md). Bản chạy local chưa phải một môi trường production đã được triển khai.

## Nhóm thực hiện

| STT | MSSV | Họ và tên | Vai trò |
|---|---|---|---|
| 1 | 24521769 | Lê Thị Thanh Tiền | Trưởng nhóm |
| 2 | 24520442 | Phạm Tuấn Hải | Thành viên |
| 3 | 24521776 | Nguyễn Trần Thủy Tiên | Thành viên |
| 4 | 24521817 | Đoàn Thị Thùy Trang | Thành viên |
| 5 | 24522039 | Nguyễn Tuấn Vũ | Thành viên |

GitHub: [haiphamt](https://github.com/haiphamt) · [tienlelttt](https://github.com/tienlelttt) · [ThorBietBay001](https://github.com/ThorBietBay001) · [NgKthy](https://github.com/NgKthy) · [Yuu2006](https://github.com/Yuu2006).

Đồ án thuộc [AISC'26](https://httt.uit.edu.vn/aisc/) — Khoa Hệ thống Thông tin, Trường Đại học Công nghệ Thông tin, ĐHQG TP.HCM. Repository: [haiphamt/MediTwin](https://github.com/haiphamt/MediTwin).

## Đóng góp

Tạo nhánh `feature/*`, `fix/*` hoặc `docs/*`, kiểm tra phần thay đổi và mở Pull Request vào nhánh tích hợp phù hợp. Commit theo Conventional Commits. Những thay đổi schema/API dùng chung cần người phụ trách phân hệ liên quan review; không push trực tiếp vào `main`. Xem [quy trình Git](docs/06-quy-trinh/quy-trinh-git.md).

## Nhắc thuốc và đồng bộ Android

Hướng dẫn [triển khai Firebase và push notification với team](docs/08-trien-khai-push-team.md). Luồng thuốc cá nhân dùng SQLite, đồng bộ qua `/api/v1/sync/*` và giữ hàng đợi khi offline. Các REST cabinet prototype chỉ được mount khi `ENABLE_LEGACY_API=true`.
