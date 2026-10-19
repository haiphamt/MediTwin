# MediTwinUI — Ứng dụng cộng đồng bệnh nhân

Ứng dụng hiện mở **đăng ký / đăng nhập → cộng đồng → tài khoản**. Danh tính được lấy từ phiên đăng nhập thực với backend; diễn đàn, bình luận, chủ đề, danh sách bác sĩ và hội thoại đều đọc/ghi dữ liệu trong database. Không tạo bài viết, bác sĩ hay người dùng mẫu khi khởi chạy.

## Chức năng đang sử dụng

- Đăng ký tài khoản bệnh nhân bằng họ tên, email và mật khẩu; đăng nhập, gia hạn phiên và đăng xuất có thu hồi phiên.
- Diễn đàn: tìm kiếm, lọc chủ đề, xem bài của tôi, phân trang, đăng / sửa / xóa bài của mình, thích bài viết.
- Bình luận: đăng / sửa / xóa nội dung của mình; báo cáo bài viết hoặc bình luận để quản trị viên xử lý. Thông báo chặn nội dung do backend kiểm tra được hiển thị và bản nháp được giữ khi gửi lỗi.
- Danh sách và hồ sơ bác sĩ chỉ hiển thị thông tin thực đã xác minh. Nhắn tin 1–1 có luồng chấp nhận / từ chối yêu cầu, lịch sử và trạng thái đọc; chia sẻ hồ sơ sẵn có cần xác nhận của người dùng.
- Nếu chưa có chuyên mục, quản trị viên phải tạo chuyên mục trước khi người dùng đăng bài. Dữ liệu rỗng được hiển thị đúng trạng thái rỗng.

Các màn hình thuốc, gia đình, sức khỏe, AI và hồ sơ cũ còn trong mã nguồn nhưng **chưa được mở từ bộ định tuyến cộng đồng hiện tại**. Chúng cần hoàn tất tích hợp riêng trước khi đưa lại vào sản phẩm; mô tả lịch sử nằm ở cuối tài liệu.

## Chạy ứng dụng

Xem [hướng dẫn chạy toàn bộ sản phẩm](../docs/06-quy-trinh/chay-thu-cong-dong.md) để khởi động backend, tạo quản trị viên đầu tiên và mở ba giao diện. Ứng dụng bệnh nhân chạy ở `http://localhost:8091`, backend sản phẩm cục bộ ở `http://localhost:8011`.

Từ thư mục này, nếu chạy Flutter trực tiếp:

```sh
flutter pub get
flutter run -d chrome --web-port=8091 --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

`MEDITWIN_API_URL` chỉ là địa chỉ máy chủ, không gồm `/api/v1`; thiết bị thật cần địa chỉ máy chủ trong cùng mạng. Không cấu hình ID người dùng hay token trong lệnh build. Không có chế độ tự đăng nhập hoặc chuyển sang dữ liệu mẫu khi máy chủ lỗi.

Phiên đăng nhập được giữ **trong bộ nhớ**; tải lại / đóng ứng dụng cần đăng nhập lại. Mật khẩu và refresh token không được lưu vào localStorage hay SharedPreferences. WebSocket dùng token của phiên hiện tại qua subprotocol, không đưa token vào URL.

## Kiểm tra

```sh
flutter test test/auth_session_test.dart test/community test/community_screens_test.dart
flutter analyze lib/core/auth lib/core/router lib/features/auth/presentation lib/features/community
flutter build web --release --dart-define=MEDITWIN_API_URL=http://localhost:8011
```

## Vị trí mã nguồn chính

- `lib/core/auth/auth_session.dart`: HTTP, đăng nhập, refresh và logout.
- `lib/core/router/app_router.dart`: các màn hình sản phẩm được mở và bảo vệ phiên.
- `lib/features/community/`: repository thật, dữ liệu diễn đàn / chat và giao diện.
- `lib/features/auth/presentation/`: đăng ký, đăng nhập và người dùng hiện tại.

## Tài liệu thiết kế lịch sử của các module khác

Phần dưới bảo lưu định hướng và cấu trúc cũ. Các tính năng ngoài cộng đồng không được xem là đã tích hợp hoặc khả dụng trong sản phẩm hiện tại chỉ vì xuất hiện trong tài liệu này.

<details>
<summary>Mở tài liệu giao diện và các module trước khi tích hợp cộng đồng</summary>

<p align="center">
  <a href="https://www.uit.edu.vn/" title="Trường Đại học Công nghệ Thông tin">
    <img src="https://i.imgur.com/WmMnSRt.png" alt="Trường Đại học Công nghệ Thông tin | University of Information Technology">
  </a>
</p>

<h1 align="center"><b>AISC'26 - ADVANCED INFORMATION SYSTEMS CONTEST</b></h1>
<h2 align="center">MediTwin - Giao diện người dùng (MediTwinUI)</h2>

## BẢNG MỤC LỤC
* [Giới thiệu Giao diện người dùng](#giới-thiệu-giao-diện-người-dùng)
* [Các tính năng chính trên Giao diện](#các-tính-năng-chính-trên-giao-diện)
* [Công nghệ sử dụng](#công-nghệ-sử-dụng)
* [Kiến trúc mã nguồn](#kiến-trúc-mã-nguồn)
* [Hệ thống thiết kế & Ràng buộc phát triển](#hệ-thống-thiết-kế--ràng-buộc-phát-triển)
* [Hướng dẫn cài đặt & Chạy thử](#hướng-dẫn-cài-đặt--chạy-thử)

---

## GIỚI THIỆU GIAO DIỆN NGƯỜI DÙNG (MediTwinUI)

Tài liệu này đặc tả và hướng dẫn phát triển phần **Giao diện người dùng di động (MediTwinUI)** chạy trên nền tảng Flutter. Đây là ứng dụng dành riêng cho Bệnh nhân và các Thành viên Gia đình, tương tác trực tiếp với Backend API và Local Database để thực hiện các nghiệp vụ chăm sóc sức khỏe chủ động.

### 🎯 Mục tiêu đồ án (UI/UX Goals)
* **Thân thiện với mọi đối tượng:** Giao diện được tối ưu hóa độ tương phản, hỗ trợ font chữ rõ ràng, kích thước vùng chạm (touch targets) tối thiểu `48dp` giúp người lớn tuổi dễ dàng thao tác bằng một tay.
* **Đảm bảo tính sẵn sàng (Availability):** Người dùng có thể tra cứu tủ thuốc, kiểm tra hồ sơ sức khỏe và nhận thông báo nhắc uống thuốc ngay cả khi thiết bị đang offline (chế độ **Offline First**).
* **Tối giản & Trấn an tinh thần:** Tránh sự phức tạp, màu mè hoặc các hiệu ứng bóng đổ chuyển động không cần thiết.
* **Tôn trọng quyền riêng tư:** Toàn bộ dữ liệu nhạy cảm (đơn thuốc, kết quả xét nghiệm) đều yêu cầu người dùng tích chọn cấp quyền tường minh trước khi chia sẻ cho Bác sĩ hoặc gửi lên Trợ lý AI.

---

## CÁC TÍNH NĂNG CHÍNH TRÊN GIAO DIỆN

### 💊 1. Quản lý thuốc & Tủ thuốc (Manage Medicine & Inventory)
* **Phân loại thuốc:** Hỗ trợ nhập liệu thuốc kê đơn (Prescription), thuốc không kê đơn (OTC), và thuốc tự định nghĩa (Custom Medicine - hỗ trợ chụp hình, chọn màu sắc, hình dáng thuốc trực quan).
* **Quản lý kho cực nhanh:** Mỗi thẻ thuốc (Medicine Card) tích hợp sẵn bộ tăng giảm số lượng stepper `[-] số_lượng [+]` giúp điều chỉnh số lượng thuốc hiện có ngay tại màn hình danh sách mà không cần mở form chi tiết.
* **Xác nhận uống thuốc tự động:** Khi người dùng xác nhận đã uống thuốc từ lịch nhắc, hệ thống tự động trừ tương ứng số lượng thuốc trong tủ thuốc cá nhân/gia đình.
* **Bottom Sheet tiện lợi:** Hỗ trợ thêm nhanh số lượng thuốc bằng các chip gợi ý (+5, +10, +20 viên).

### ⏰ 2. Nhắc uống thuốc tự động (Manage Reminder)
* **Lịch nhắc linh hoạt:** Phân chia lịch nhắc theo buổi (sáng, trưa, chiều, tối) hoặc cấu hình giờ cụ thể cho từng loại thuốc.
* **Thông báo Offline (Local Notification):** Ứng dụng tự động lên lịch nhắc cục bộ trên thiết bị, hoạt động chính xác ngay cả khi điện thoại không có kết nối mạng.
* **Hồ sơ sử dụng:** Lưu lại lịch sử uống thuốc của người dùng nhằm cung cấp báo cáo tuân thủ điều trị cho bác sĩ khi cần thiết.

### 📝 3. Quản lý Đơn thuốc & Số hóa AI (Manage Prescription & OCR)
* **Lưu trữ đơn thuốc:** Hệ thống lưu thông tin chi tiết về bác sĩ điều trị, chẩn đoán bệnh, ngày khám và danh sách thuốc đi kèm.
* **Quét đơn thuốc bằng OCR:** Người dùng có thể chụp ảnh đơn thuốc bằng camera, công nghệ AI OCR phía backend sẽ tự động nhận dạng, khớp với từ điển thuốc và điền trước (pre-fill) thông tin đơn thuốc.
* **Nguyên tắc phê duyệt:** Dữ liệu sau khi chạy OCR bắt buộc phải qua bước người dùng kiểm tra, chỉnh sửa thủ công và bấm "Lưu" để lưu trữ chính thức. Không tự động lưu kết quả OCR thô.

### ❤️ 4. Hồ sơ sức khỏe & Kết quả xét nghiệm (Health Profile & Lab Results)
* **Chỉ số sức khỏe:** Theo dõi chiều cao, cân nặng, nhóm máu, tiền sử bệnh nền, danh sách chất dị ứng và chống chỉ định.
* **Lịch sử tiêm chủng:** Quản lý lịch sử tiêm vaccine (loại vaccine, ngày tiêm, số mũi) kèm theo thông báo nhắc lịch tiêm mũi tiếp theo.
* **Số hóa phiếu xét nghiệm:** Lưu trữ và sắp xếp các phiếu kết quả xét nghiệm, hỗ trợ công nghệ quét AI OCR để phân tích các chỉ số xét nghiệm và cảnh báo chỉ số bất thường.

### 🤖 5. Trợ lý ảo sức khỏe AI (AI Assistant)
* Hỏi đáp sức khỏe tự nhiên, giải thích các thuật ngữ y khoa chuyên môn trong đơn thuốc hoặc tóm tắt kết quả xét nghiệm phức tạp.
* **Nhập liệu bằng giọng nói:** Nhận dạng tiếng Việt/Anh theo thời gian thực bằng dịch vụ speech-to-text của thiết bị; hỗ trợ dừng, hủy và chỉnh sửa transcript trước khi gửi.
* **Phân tích hình ảnh:** Chụp hoặc chọn ảnh JPEG/PNG/WebP của đơn thuốc, kết quả xét nghiệm, bao bì thuốc hay triệu chứng; xem trước ảnh trước khi gửi đến Gemini Vision.
* **Quyền riêng tư tuyệt đối (Explicit Permission):** Mỗi phiên làm việc yêu cầu người dùng tích chọn thủ công các nguồn dữ liệu cho phép AI đọc (Ví dụ: Đơn thuốc, Chỉ số sức khỏe).
* Sau khi đóng phiên trò chuyện, quyền truy cập tạm thời sẽ hết hiệu lực; AI không lưu trữ dữ liệu cá nhân này và không sử dụng lại ở các phiên sau.

### 👨‍👩‍👧 6. Quản lý sức khỏe Gia đình (Family)
* **Tủ thuốc chung:** Quản lý chung tủ thuốc gia đình với 2 tab riêng biệt (Cá nhân / Gia đình) ngay trên màn hình thuốc chính.
* **Hồ sơ người phụ thuộc:** Hỗ trợ quản lý thông tin sức khỏe cho trẻ em hoặc người cao tuổi không sử dụng điện thoại thông minh.
* **Phân quyền chi tiết:** Bật/tắt quyền xem tủ thuốc hoặc xem hồ sơ xét nghiệm cho từng thành viên trong gia đình thông qua các thẻ Toggle tiện lợi.
* **Chia sẻ Tủ thuốc cá nhân:** Cho phép thành viên chia sẻ tủ thuốc cá nhân (chế độ chỉ xem VIEW_ONLY) cho thành viên khác trong Family. Người được chia sẻ có thể xem danh sách thuốc/đơn thuốc và chủ động bật/tắt nhận thông báo nhắc uống thuốc của người chia sẻ.

### 🌍 7. Cộng đồng & Kết nối Bác sĩ

Phần cộng đồng hiện dùng API và phiên đăng nhập thật như mô tả ở đầu tài liệu. Nội dung chi tiết các module khác dưới đây là tài liệu thiết kế lịch sử, chưa được mở trong luồng cộng đồng hiện tại.

---

## CÔNG NGHỆ SỬ DỤNG
* **Frontend SDK:** [Flutter](https://flutter.dev/) (Dart ^3.12.2) hoạt động đa nền tảng.
* **Quản lý trạng thái (State Management):** [Riverpod](https://riverpod.dev/) (kết hợp với Riverpod Generator `@riverpod`) giúp phân tách hoàn hảo Logic (Providers) và Giao diện (Widgets).
* **Điều hướng (Routing):** [GoRouter](https://pub.dev/packages/go_router) - Sử dụng `StatefulShellRoute` để giữ nguyên trạng thái (State) của các Tab chính (Home, Health, Family, Community) khi chuyển đổi.
* **Cơ sở dữ liệu cục bộ:** [SQLite](https://sqlite.org/) (thao tác qua `sqflite`) giúp truy xuất dữ liệu tức thời và hỗ trợ chế độ Offline.
* **Đồng bộ ngầm (Sync Queue):** Lắng nghe trạng thái mạng bằng `connectivity_plus`. Khi có Internet, hệ thống tự động đẩy các thay đổi từ hàng đợi đồng bộ cục bộ lên Server backend FastAPI.
* **Fonts & Icons:** Google Fonts (`Inter`), `CupertinoIcons` và `flutter_svg`.
* **Địa phương hóa (Localization):** Flutter Localization chuẩn (`.arb` và `AppLocalizations`), tài nguyên ngôn ngữ mặc định `app_vi.arb` đảm bảo 100% hiển thị tiếng Việt trên giao diện người dùng.

---

## KIẾN TRÚC MÃ NGUỒN

Dự án áp dụng cấu trúc thư mục theo tính năng (**Feature-first**) kết hợp với nguyên lý **Clean Architecture** để tách biệt rõ ràng các tầng nghiệp vụ:

```text
lib/
├── core/                       # Thành phần dùng chung toàn hệ thống
│   ├── constants/              # Các hằng số layout (AppConstants)
│   ├── theme/                  # Định nghĩa màu sắc (AppColors), Typography, ThemeData
│   ├── router/                 # Cấu hình định tuyến GoRouter (AppRouter)
│   ├── network/                # Kết nối HTTP, WebSocket và SyncManager
│   ├── database/               # Khởi tạo CSDL SQLite cục bộ
│   ├── error/                  # Định nghĩa ngoại lệ AppException và Failure
│   ├── utils/                  # Tiện ích định dạng ngày tháng, validate biểu mẫu
│   └── shared_widgets/         # Các Widget tái sử dụng (PrimaryButton, OfflineBanner...)
├── features/                   # Các thư mục tính năng độc lập (Feature-first)
│   ├── auth/                   # Xác thực (Đăng nhập, Onboarding, Splash)
│   ├── home/                   # Bảng điều khiển chính, Lịch nhắc trong ngày
│   ├── medicine/               # Quản lý thuốc, đơn thuốc, lịch nhắc uống
│   ├── health_profile/         # Chỉ số sức khỏe, Tiêm chủng, Kết quả xét nghiệm
│   ├── family/                 # Quản lý gia đình, phân quyền
│   ├── community/              # Hỏi đáp, Danh sách Bác sĩ, Chat realtime
│   ├── ai_assistant/           # Trò chuyện trợ lý ảo AI
│   └── profile/                # Hồ sơ cá nhân người dùng, Đổi mật khẩu
└── main.dart                   # Điểm khởi chạy ứng dụng (Entry Point)
```

### 🏛️ Cấu trúc bên trong mỗi Feature:
Mỗi feature độc lập chứa 3 tầng Clean Architecture:
* `domain/`: Nghiệp vụ cốt lõi không phụ thuộc Flutter.
  * `models/`: Định nghĩa các cấu trúc dữ liệu (`..._model.dart`).
  * `repositories/`: Giao diện (Interfaces) của Repository (`..._repository.dart`).
* `data/`: Triển khai các phương thức truy xuất dữ liệu.
  * `datasources/`: Đọc/Ghi dữ liệu cục bộ (`local_datasource`) hoặc gọi API (`remote_datasource`).
  * `repositories/`: Triển khai cụ thể của repository (`..._repository_impl.dart`).
* `presentation/`: Giao diện người dùng và trạng thái.
  * `providers/`: Quản lý trạng thái bằng Riverpod (`..._provider.dart`).
  * `screens/`: Các trang màn hình chính (`..._screen.dart`).
  * `widgets/`: Các Widget con phụ trợ cho màn hình (`..._widget.dart` hoặc `..._card.dart`).

---

## HỆ THỐNG THIẾT KẾ & RÀNG BUỘC PHÁT TRIỂN

Để đảm bảo tính nhất quán của sản phẩm, các lập trình viên bắt buộc phải tuân thủ các quy tắc trong [docs/02-nghiep-vu/quy-tac-nghiep-vu.md](file:///d:/AISC26/docs/02-nghiep-vu/quy-tac-nghiep-vu.md) và [docs/04-giao-dien/he-thong-thiet-ke.md](file:///d:/AISC26/docs/04-giao-dien/he-thong-thiet-ke.md):

### 🎨 1. Bảng màu & Layout Hệ thống (Design Tokens)
* **Primary:** Xanh dương hiện đại `#5B8DEF` (Không sử dụng gradient cho nút bấm và thẻ card).
* **Secondary / Accent:** `#99C2FF` / `#E6F0FF` (Sử dụng cho các trạng thái kích hoạt, tô sáng nhẹ).
* **Scaffold Background:** Slate 50 `#F8FAFC`.
* **Surface (Card/Dialog/BottomSheet):** `#FFFFFF`
* **Padding chuẩn:** `24dp`
* **Bán kính bo góc (Border Radius):** Card & Dialog (`28.0`), Button (`100.0` dạng Stadium), Bottom Sheet (`36.0` cho 2 góc trên).
* **Độ nổi (Elevation):** Loại bỏ hoàn toàn bóng đổ mặc định (`elevation: 0.0`), sử dụng viền mỏng `1dp` màu `#E2E8F0` để phân biệt.

### 📝 2. Quy tắc đặt tên Suffix (Hậu tố bắt buộc)
* Lớp màn hình chính: `...Screen` (Ví dụ: `MedicineListScreen` trong tệp `medicine_list_screen.dart`).
* Lớp Widget/Card tái sử dụng: `...Widget` hoặc `...Card` (Ví dụ: `DoctorCard` trong tệp `doctor_card.dart`).
* Quản lý trạng thái: `...Provider` trong tệp `..._provider.dart`.
* Giao diện dữ liệu: `...Repository` trong tệp `..._repository.dart`.
* Model thực thể: `...Model` trong tệp `..._model.dart`.
* Lớp Bottom Sheet: `...BottomSheet` trong tệp `..._bottom_sheet.dart`.

### 🛡️ 3. Tự động kiểm tra các ràng buộc phát triển
Dự án đã tích hợp kịch bản kiểm tra tự động các ràng buộc thiết kế (gradient trên Button/Card), cấu trúc đặt tên (`snake_case` và hậu tố Clean Architecture), đồng thời bắt buộc tự động kiểm tra việc dọn dẹp tệp tạm (`.tmp`, `.temp`, `.log`, `.bak` và các tệp báo cáo nháp) và duy trì trạng thái Git Worktree sạch sẽ (không có các tệp chưa cam kết hoặc tệp untracked).

Trước khi thực hiện commit mã nguồn, bạn hãy chạy lệnh sau:
```bash
dart run scripts/check_constraints.dart
```
Nếu phát hiện vi phạm, kịch bản sẽ in chi tiết lỗi và chặn quy trình chạy nếu có lỗi nghiêm trọng (`[ERROR]`).

### 📱 4. Ràng buộc Cứng về Bố cục Co Giãn & Chống Tràn (Responsive & Zero-Overflow Policy)
Mọi màn hình và widget trong dự án phải tuân thủ nghiêm ngặt các quy tắc sau:
* **Không tràn màn hình (Zero Overflow)**: Tuyệt đối không để phát sinh lỗi `RenderFlex overflow` (ngang/dọc) trên bất kỳ thiết bị nào (từ máy nhỏ **320dp** đến máy tính bảng **1024dp+**).
* **Bọc văn bản trong Row**: Mọi widget text động trong `Row` bắt buộc phải bọc trong `Expanded` hoặc `Flexible` và có `overflow: TextOverflow.ellipsis`.
* **Cấm hardcode kích thước**: Không dùng `width`/`height` cố định cho các khối chứa nội dung biến thiên.
* **Cuộn cho Form & Modal**: Mọi Dialog/BottomSheet có nhập liệu (`TextField`) phải bọc trong `SingleChildScrollView` và bù trừ `MediaQuery.viewInsetsOf(context).bottom` khi bàn phím ảo xuất hiện.
* **Tôn trọng SafeArea**: Giữ toàn bộ nút bấm và tiêu đề bên trong vùng an toàn, không bị che bởi tai thỏ hay thanh điều hướng cử chỉ.



---


</details>
