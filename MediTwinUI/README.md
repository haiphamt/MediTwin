# MediTwinUI — Ứng dụng bệnh nhân

Ứng dụng Flutter cho bệnh nhân và người thân, chạy trên Android và web. Mọi dữ liệu gắn với tài khoản MediTwin đang đăng nhập.

## Chức năng

| Tab | Nội dung |
|---|---|
| Trang chủ | Cữ thuốc hôm nay, xác nhận uống, streak và biểu đồ tuân thủ, lịch tiêm sắp tới |
| Sức khỏe | Hồ sơ cá nhân, tủ thuốc, đơn thuốc (nhập tay hoặc quét ảnh), lịch uống, tiêm chủng, xét nghiệm |
| Gia đình | Tạo nhóm, mời thành viên bằng mã, tủ thuốc chung có lịch sử thay đổi |
| Cộng đồng | Diễn đàn, danh bạ bác sĩ đã xác minh, tư vấn 1–1 |
| Trợ lý AI | Hỏi đáp có nguồn, đọc ảnh đơn thuốc, nhập bằng giọng nói |

Phần còn thiếu của từng phân hệ nằm trong [PROJECT_STATUS.md](../PROJECT_STATUS.md).

## Dữ liệu và phiên đăng nhập

- **Android:** thuốc, đơn và lịch uống lưu trong SQLite trên máy, dùng được khi mất mạng và đồng bộ với server khi có mạng.
- **Web:** thuốc, đơn và lịch uống đọc/ghi trực tiếp qua API.
- **Gia đình, sức khỏe, cộng đồng và AI** cần có mạng trên cả hai nền tảng.
- Phiên đăng nhập chỉ giữ trong bộ nhớ, nên tải lại hoặc đóng ứng dụng thì phải đăng nhập lại.
- Firebase chỉ dùng để nhận thông báo đẩy, không dùng để đăng nhập.

## Chạy ứng dụng

Để chạy backend cùng cả ba ứng dụng web, xem [hướng dẫn chạy cộng đồng](../docs/06-quy-trinh/chay-thu-cong-dong.md). Nếu backend đã chạy ở cổng 8011, từ thư mục này:

```sh
flutter pub get
flutter run -d chrome --web-port=8091 --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

`MEDITWIN_API_URL` là địa chỉ máy chủ, không kèm `/api/v1`. Android Emulator dùng `http://10.0.2.2:8011`; điện thoại thật dùng địa chỉ của máy chủ trong cùng mạng. Nếu bỏ trống, ứng dụng gọi cổng 8000.

Thông báo đẩy trên Android cần file cấu hình Firebase, xem [hướng dẫn Firebase và push](../docs/08-trien-khai-push-team.md).

## Kiểm tra

```sh
flutter analyze
flutter test
```

Hai bài trong `test/e2e/` gọi API thật nên mặc định được bỏ qua; cách chạy nằm trong [database/OPERATIONS.md](../database/OPERATIONS.md#family-and-personal-health-checks).

## Cấu trúc mã nguồn

```text
lib/
├── core/
│   ├── auth/             # Phiên đăng nhập, gọi API có xác thực
│   ├── database/         # SQLite trên thiết bị
│   ├── notifications/    # Báo thức, push và đồng bộ dữ liệu thuốc
│   ├── router/           # GoRouter, 5 tab chính
│   └── ...               # constants, network, providers, shared_widgets, theme, utils
├── features/             # ai_assistant, auth, community, family,
│                         # health_profile, home, medicine, profile
├── l10n/                 # Tiếng Việt và tiếng Anh
└── main.dart
```

Mỗi tính năng chia thành `domain/` (model, interface), `data/` (repository) và `presentation/` (provider, màn hình, widget). Trạng thái dùng Riverpod.

## Quy tắc phát triển

- [Hệ thống thiết kế](../docs/04-giao-dien/he-thong-thiet-ke.md): màu, kiểu chữ, khoảng cách, chống tràn giao diện. Không dùng gradient cho nút và thẻ.
- [Quy chuẩn lập trình](../docs/06-quy-trinh/quy-chuan-lap-trinh.md): cấu trúc thư mục, Riverpod, đặt tên.
- [Quy tắc nghiệp vụ](../docs/02-nghiep-vu/quy-tac-nghiep-vu.md) và [đặc tả use case](../docs/02-nghiep-vu/dac-ta-use-case.md).

Trước khi commit, chạy từ thư mục gốc repo: `dart run scripts/check_constraints.dart`.
