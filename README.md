<p align="center">

  <a href="https://www.uit.edu.vn/" title="Trường Đại học Công nghệ Thông tin">
    <img src="https://i.imgur.com/WmMnSRt.png" alt="Trường Đại học Công nghệ Thông tin | University of Information Technology">
  </a>
</p>

<h1 align="center">MediTwin</h1>
<p align="center"><strong>Nền tảng quản lý thuốc thông minh cho cá nhân và gia đình</strong><br>Nhóm MediXinh · Advanced Information Systems Contest 2026 (AISC'26)</p>

MediTwin tổ chức dữ liệu điều trị thành hồ sơ liên tục: từ đơn thuốc, tồn kho và lịch uống thuốc đến việc chăm sóc người thân, tra cứu thông tin và kết nối bác sĩ. Dự án hướng đến người dùng cá nhân, người chăm sóc trong gia đình, bác sĩ và quản trị viên.

Dự án đang được phát triển, chưa sẵn sàng triển khai production. Phần đã làm và phần còn thiếu của từng phân hệ nằm trong [PROJECT_STATUS.md](PROJECT_STATUS.md).

[Tổng quan](#tổng-quan-đồ-án) · [Kiến trúc](#kiến-trúc-và-công-nghệ) · [Cấu trúc repo](#cấu-trúc-repository) · [Khởi chạy](#khởi-chạy) · [Kiểm thử](#kiểm-thử-và-ci) · [Tài liệu](#tài-liệu-dự-án) · [Nhóm](#nhóm-thực-hiện)

## Tổng quan đồ án

Dự án kết hợp ba nhóm giá trị:

- **Quản lý điều trị:** tủ thuốc cá nhân/gia đình, phân biệt thuốc kê đơn và thuốc tự mua, đơn thuốc, lịch trình, xác nhận uống và theo dõi tồn kho.
- **Chăm sóc có kết nối:** người phụ thuộc, chia sẻ dữ liệu có phạm vi, nhắc lịch và cảnh báo cho người chăm sóc.
- **Hỗ trợ thông tin:** trợ lý AI, diễn đàn sức khỏe, bác sĩ đã xác minh và tư vấn riêng 1–1.

Phạm vi nghiệp vụ gồm **23 use case**, từ UC01 quản lý tủ thuốc đến UC23 khóa/mở tài khoản. Xem [đặc tả use case](docs/02-nghiep-vu/dac-ta-use-case.md), [vai trò và phân quyền](docs/01-tong-quan/vai-tro-va-phan-quyen.md) và [quy tắc nghiệp vụ](docs/02-nghiep-vu/quy-tac-nghiep-vu.md).

## Kiến trúc và công nghệ

Repo tổ chức theo **monorepo**: ba giao diện Flutter gọi FastAPI, dữ liệu server tách System DB và Drug DB. SQLite trên thiết bị giữ dữ liệu thuốc cá nhân khi mất mạng. Khi chạy local, backend cũng có thể dùng SQLite thay cho PostgreSQL.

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

Schema thực thi nằm trong `database/`; các bản SQL trong `docs/` chỉ là thiết kế tham khảo, không chạy trực tiếp. Xem [database README](database/README.md).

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
├── run_forum.py                 # Chạy backend + ba ứng dụng web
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

### 2. Chạy backend và ba ứng dụng web

Trong `backend/.env`, đặt đường dẫn tuyệt đối đến database local của bạn:

```dotenv
SYSTEM_DATABASE_URL=sqlite:///D:/duong-dan/MediTwin/backend/forum.db
COMMUNITY_ALLOW_DEV_IDENTITY=false
```

Khởi tạo schema rỗng, khóa đăng nhập và admin đầu tiên:

```powershell
cd backend
./.venv/Scripts/python -m app.modules.auth.cli init-secret
./.venv/Scripts/python -m app.modules.auth.cli init-db
./.venv/Scripts/python -m app.modules.auth.cli create-admin --email EMAIL_CUA_BAN
cd ..
python run_forum.py --build
```

Lệnh tạo admin sẽ hỏi mật khẩu trong terminal; bệnh nhân và bác sĩ tự đăng ký trong ứng dụng. Các lần sau chỉ cần `python run_forum.py`, dừng bằng `Ctrl+C`. Flutter cần có trong `PATH` hoặc đặt `FLUTTER_ROOT`.

| Thành phần | Địa chỉ mặc định |
|---|---|
| Bệnh nhân | http://localhost:8091 |
| Bác sĩ | http://localhost:8092 |
| Admin | http://localhost:8093 |
| API và Swagger | http://localhost:8011/docs |

Cấu hình Android Emulator, PostgreSQL và các bước kiểm tra nằm trong [hướng dẫn chạy cộng đồng](docs/06-quy-trinh/chay-thu-cong-dong.md).

### 3. Chạy riêng backend

Từ thư mục gốc repo:

```powershell
./backend/.venv/Scripts/python -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 8000
```

Swagger ở `http://localhost:8000/docs`. Khi chạy Flutter riêng, truyền `--dart-define=MEDITWIN_API_URL=http://localhost:8000` trong thư mục ứng dụng.

Trợ lý AI và quét đơn thuốc cần `GEMINI_API_KEY` trong `backend/.env`. Nhắc thuốc qua push cần chạy thêm worker, xem [hướng dẫn Firebase và push](docs/08-trien-khai-push-team.md).

### 4. Khởi tạo PostgreSQL

```powershell
python -m venv database/.venv
./database/.venv/Scripts/python -m pip install -r database/requirements.txt
cd database
docker compose up -d system-db drug-db
cd ..
./database/.venv/Scripts/python database/manage.py upgrade all
```

Cổng mặc định là `55432` cho System DB và `55433` cho Drug DB. Biến môi trường, dữ liệu thuốc và phân quyền database nằm trong [database README](database/README.md) và [auth README](backend/app/modules/auth/README.md).

## Kiểm thử và CI

Chạy từ thư mục gốc repo:

```powershell
cd backend
./.venv/Scripts/python -m pytest tests -q
cd ../MediTwinUI
flutter test
cd ../AdminDoctorUI
flutter test
cd admin_web
flutter test
cd ../..
./database/.venv/Scripts/python -m unittest discover -s database/tests -v
dart run scripts/check_encoding.dart
```

Kiểm thử PostgreSQL chỉ chạy khi đặt `RUN_POSTGRES_TESTS=1` và database đã nâng cấp đúng schema. Trước khi mở PR, chạy thêm `flutter analyze` và `dart format --output=none --set-exit-if-changed lib test` trong từng ứng dụng đã sửa.

GitHub Actions hiện có [Database contract](.github/workflows/database.yml), chạy khi có thay đổi trong `database/`.

## Tài liệu dự án

| Chủ đề | Tài liệu |
|---|---|
| Mục tiêu, phạm vi, đối tượng | [Tổng quan dự án](docs/01-tong-quan/tong-quan-du-an.md) |
| Nghiệp vụ và nghiệm thu | [Use case UC01–UC23](docs/02-nghiep-vu/dac-ta-use-case.md), [User stories](docs/02-nghiep-vu/user-stories.md), [Ma trận truy vết](docs/03-yeu-cau/ma-tran-truy-vet.md) |
| Kiến trúc và bảo mật | [Kiến trúc tổng thể](docs/05-kien-truc/kien-truc-tong-the.md), [An toàn và bảo mật](docs/05-kien-truc/an-toan-va-bao-mat.md) |
| Database thực thi | [Database README](database/README.md), [Tài liệu đầy đủ](database/DATABASE_DOCUMENTATION.md), [Runbook vận hành](database/OPERATIONS.md) |
| Hướng dẫn chạy | [Cộng đồng](docs/06-quy-trinh/chay-thu-cong-dong.md), [Auth và cấp admin](backend/app/modules/auth/README.md), [Quét đơn thuốc](docs/06-quy-trinh/quet-don-thuoc-ocr.md), [Firebase và push](docs/08-trien-khai-push-team.md) |
| Mỗi ứng dụng | [Bệnh nhân](MediTwinUI/README.md), [Bác sĩ](AdminDoctorUI/README.md), [Admin Web](AdminDoctorUI/admin_web/README.md), [Backend](backend/README.md) |
| Phát triển và QA | [Quy trình Git](docs/06-quy-trinh/quy-trinh-git.md), [Quy chuẩn lập trình](docs/06-quy-trinh/quy-chuan-lap-trinh.md), [Quy trình QA](docs/07-kiem-thu/quy-trinh-qa.md) |
| Tiến độ chi tiết | [PROJECT_STATUS.md](PROJECT_STATUS.md), [workflow.md](workflow.md) |

Tài liệu thiết kế mô tả cả phần mục tiêu. Muốn biết tính năng nào đã chạy được, xem [PROJECT_STATUS.md](PROJECT_STATUS.md).

## Nhóm thực hiện

| STT | MSSV | Họ và tên | GitHub | Vai trò |
|---|---|---|---|---|
| 1 | 24521769 | Lê Thị Thanh Tiền | [tienlelttt](https://github.com/tienlelttt) | Trưởng nhóm |
| 2 | 24520442 | Phạm Tuấn Hải | [haiphamt](https://github.com/haiphamt) | Thành viên |
| 3 | 24521776 | Nguyễn Trần Thủy Tiên | [NgKthy](https://github.com/NgKthy) | Thành viên |
| 4 | 24521817 | Đoàn Thị Thùy Trang | [ThorBietBay001](https://github.com/ThorBietBay001) | Thành viên |
| 5 | 24522039 | Nguyễn Tuấn Vũ | [Yuu2006](https://github.com/Yuu2006) | Thành viên |

Đồ án thuộc [AISC'26](https://httt.uit.edu.vn/aisc/) — Khoa Hệ thống Thông tin, Trường Đại học Công nghệ Thông tin, ĐHQG TP.HCM. Repository: [haiphamt/MediTwin](https://github.com/haiphamt/MediTwin).
