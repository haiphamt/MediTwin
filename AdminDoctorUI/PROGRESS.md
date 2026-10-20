# PROGRESS.md — Nhật ký tiến độ MediTwin (Bác sĩ + Admin)

> **Đối soát 15/10/2026:** các mục hoàn thành dưới đây chủ yếu là UI/mock. Bác sĩ và admin vẫn useMockData=true, chưa nối đầy đủ backend. Xem [tiến độ hiện tại](../PROJECT_STATUS.md) và [audit](../reports/system-audit-2026-10-15.md).

## Quy tắc cho AI
- ĐỌC file này TRƯỚC khi bắt đầu bất kỳ task nào trong phiên mới.
- SAU khi hoàn thành 1 task, CẬP NHẬT file này ngay (không đợi tôi nhắc).
- Nếu phát hiện hoặc đề xuất thay đổi quyết định kỹ thuật đã chốt, PHẢI hỏi tôi
  trước, không tự ý đổi rồi mới ghi vào đây.

## Đã hoàn thành
- [x] Cấu trúc thư mục Clean Architecture 4 lớp
- [x] Feature verification/ — cấu trúc thư mục + logic redirect trong router.dart
- [x] Feature doctor_patients/ (đã đổi tên từ patient/)
- [x] Router.dart — logic chặn truy cập theo verification_status
- [x] admin_layout.dart — Đã giải quyết lỗi biên dịch ở router.dart
- [x] Chuyển đổi màn hình HTML sang Flutter (Login Screen, feature auth)
- [x] Chuyển đổi màn hình HTML sang Flutter (Forum Screen, feature forum)
- [x] Chuyển đổi màn hình HTML sang Flutter (Chat List Screen, feature chat)
- [x] Chuyển đổi màn hình HTML sang Flutter (Profile Screen, feature profile)
- [x] Logic đầy đủ cho auth + verification (mock data)
- [x] Feature home/ (Dashboard) — Mock Data, Animation, Layout Tiếng Việt

- [x] Feature forum/ (Danh sách, Chi tiết, Bình luận lồng nhau) — Mock Data
- [x] Feature chat/ (2 kênh khởi tạo, Lời mời trò chuyện) — Mock Data
- [x] Feature profile/ (Thông tin cá nhân, Chứng chỉ, Thông báo) — Mock Data

- [x] **Refactor & Nâng cấp Giao diện Web Admin (Web Admin UI/UX Modernization)** (2026-07-26)
  - **Chuẩn hóa Design Tokens (`AppColors`):** Mở rộng hệ thống màu Material Design 3 chuyên dụng cho Healthcare Dashboard (`info`, `warningContainer`, `infoContainer`, `cardBorder`, `hoverHighlight`).
  - **Tối ưu AdminSidebar & Navigation:** Nâng cấp hiệu ứng hover, thanh chỉ báo tab hoạt động (Active Indicator), hiệu ứng mở rộng/thu gọn `AnimatedContainer` 220ms, hiển thị `Tooltip` khi sidebar thu gọn.
  - **Tối ưu AdminTopBar:** Bổ sung chỉ báo vị trí (Breadcrumb), ô tìm kiếm nhanh, badge thông báo hệ thống, chip tài khoản Admin với chấm trạng thái Online và Dialog xác nhận đăng xuất.
  - **Tối ưu KPI Cards:** Thêm hiệu ứng hover nâng card (`BoxShadow` + `BorderColor`), animation đếm số (`IntTween`) và hiển thị con trỏ bàn tay (`SystemMouseCursors.click`).
  - **Nâng cấp Dashboard Main Screen:** Thêm Banner Hero đón chào Admin với hiệu ứng gradient y tế, phân bố Grid card responsive linh hoạt theo màn hình Desktop/Tablet.
  - **Chuẩn hóa Dialogs & Tables:** Refactor `VerificationDetailDialog` hiển thị khung preview tài liệu chứng chỉ hành nghề, badges trạng thái hồ sơ, nút Duyệt/Từ chối chuẩn Material 3. Thêm con trỏ bàn tay và pagination phân trang cho `DoctorListTable` & `UserListTable`.
  - **Sửa sạch lỗi Linter:** Giải quyết 100% linter warnings/errors (`flutter analyze` đạt `No issues found!`).

- [x] **Refactor & Nâng cấp Giao diện Bác sĩ (Mobile UI/UX Modernization)** (2026-07-26)
  - **Việt hóa Navigation:** Đổi toàn bộ tên các Tab navigation sang tiếng Việt (Trang chủ, Diễn đàn, Trò chuyện, Hồ sơ).
  - **Khôi phục Khung Xanh "Medical Blue":** Khôi phục Banner Hero xanh y tế đặc trưng ở đầu trang Home (`_buildMedicalBlueHeroHeader`), tạo cảm giác tin cậy và đồng bộ visual.
  - **Trải nghiệm Con trỏ Chuột (Web/Desktop):** Bổ sung con trỏ bàn tay `SystemMouseCursors.click` cho toàn bộ các phần tử tương tác (Bottom Navigation, IconButtons, Quick Actions, Cards...).
  - **Tương tác Phím Enter:** Hỗ trợ gửi tin nhắn trực tiếp trong màn hình Chat (`TextInputAction.send`) và bình luận trong Forum khi nhấn phím Enter.
  - **Module Chat & Đính kèm Tệp:** Thêm icon Camera và Tệp đính kèm ở góc dưới bên trái ô nhập tin nhắn, tích hợp `file_picker` cho phép gửi ảnh/tệp.
  - **Quản lý Cuộc trò chuyện dạng Messenger:** Xóa nút Gọi (Call), thay bằng nút Info `(i)` tròn hiển thị Bottom Sheet quản lý cuộc trò chuyện (Xem thông tin bệnh nhân, Xóa cuộc trò chuyện, Báo cáo vi phạm với lý do).
  - **Tùy chọn Ảnh đại diện Hồ sơ:** Cho phép Bác sĩ Đổi ảnh, Thêm ảnh mới từ Thư viện/Camera hoặc Xóa ảnh đại diện trực tiếp trong `PersonalInfoScreen`.
  - **Gộp & Tối ưu Menu Hồ sơ:** Gộp "Chứng chỉ & Trạng thái xác minh", xóa mục "Bảo mật & Quyền truy cập", tạo mới màn hình Hướng dẫn sử dụng cho Bác sĩ (`DoctorGuideScreen`).
  - **Cập nhật CSDL.md:** Đề xuất 4 bảng mới (`CONSULTATION_CONVERSATION`, `CONSULTATION_MESSAGE`, `CONVERSATION_REPORT`, `USER_GUIDE_LOG`) phục vụ tính năng chat, đính kèm, báo cáo & nhật ký hướng dẫn.

- [x] **Cải thiện UX — Transition mượt + Nút quay lại toàn app** (2026-07-20)
  - Đổi bottom navigation từ `context.go()` riêng lẻ → `StatefulShellRoute.indexedStack` (GoRouter) — giữ state từng tab, không rebuild khi chuyển tab
  - Tạo `core/widgets/main_shell.dart` — shell wrapper với fade animation 180ms khi chuyển tab, `AppBottomNav` dùng chung
  - Tạo `core/utils/page_transitions.dart` — helper `buildSlideTransitionPage()` dùng chung: slide-from-right + fade nhẹ 280ms cho mọi push route
  - Nâng cấp `AppBottomNav` — `AnimatedContainer` + `AnimatedScale` + `AnimatedDefaultTextStyle` cho icon/label mượt khi đổi tab
  - Áp dụng custom transition cho toàn bộ route push: forum_detail, chat_detail, chat_new, profile/personal, profile/certificates, profile/notifications, notifications, patients, patients/:id, verification, register
  - **Màn hình đã thêm nút back (AppBar leading):**
    - `personal_info_screen.dart` — có back button + `PopScope` dialog xác nhận khi có thay đổi chưa lưu
    - `certificate_screen.dart` — đã có (xác nhận)
    - `notification_settings_screen.dart` — đã có (xác nhận)
    - `forum_detail_screen.dart` — đã có (xác nhận)
    - `chat_detail_screen.dart` — đã có (xác nhận)
    - `chat_new_screen.dart` — đã có (xác nhận)
    - `notification_screen.dart` — thêm mới back button + UI placeholder chuẩn
    - `doctor_patients_list_screen.dart` — thêm mới back button + styling chuẩn
    - `doctor_patients_detail_screen.dart` — thêm mới back button + UI placeholder chuẩn
    - `verification_screen.dart` — thêm back button có điều kiện (ẩn khi redirect bắt buộc)

- [x] **Xây dựng màn hình Dashboard Admin (admin_web)** (2026-07-20)
  - Khởi tạo project `admin_web` (Flutter Web) với cấu trúc riêng.
  - Cấu hình theme/colors từ DESIGN.md, file constants (mock data = true).
  - Tạo Widget dùng chung `AdminSidebar` (hover expand effect) & `AdminTopBar`.
  - Refactor `AdminMainLayout` để thay thế `NavigationRail` bằng `AdminSidebar`.
  - Implement 4 thẻ KPI (Tổng Bác sĩ, Người dùng mới, Bài viết Forum, Chờ duyệt) với animated counter.
  - Vẽ biểu đồ "Người dùng mới đăng ký" bằng `fl_chart` có switch tuần/tháng.
  - Hiển thị danh sách "Bác sĩ mới đăng ký" (avatar, badge trạng thái, chuyên khoa).
  - Tích hợp Riverpod và Repository Pattern cho state management (giả lập data loading delay).
  - Kiểm tra và dọn dẹp phân tích tĩnh (`flutter analyze`).

- [x] **Xây dựng màn hình Quản lý bác sĩ (admin_web)** (2026-07-20)
  - Xóa ô search global khỏi `AdminTopBar` (áp dụng chung cho cả Dashboard).
  - Tái sử dụng `AdminSidebar` và `AdminTopBar`.
  - Tạo `AdminDoctorRepository` với Mock Data (35 bản ghi giả lập).
  - Khởi tạo 3 thẻ KPI: Tổng bác sĩ, Chờ duyệt, Hoạt động.
  - Vẽ Bảng dữ liệu có Tabs Lọc (Tất cả, Đã duyệt, Chờ duyệt, Từ chối), thanh search local và phân trang.
  - Implement flow Thêm bác sĩ mới (Trường hợp 1 - BV bảo lãnh tự động duyệt).
  - Implement flow Duyệt/Từ chối bác sĩ (có dialog yêu cầu nhập `RejectReason`).
  - Áp dụng các hiệu ứng chuyển đổi trạng thái hover, fade, animation mượt mà.

- [x] **Xây dựng màn hình Quản lý người dùng (admin_web)** (2026-07-20)
  - Layout bảng chia Toolbar có Filter/Search và nút "Thêm người dùng mới" được đặt cạnh nhau.
  - Xây dựng 3 KPI: Tổng người dùng, Đang hoạt động, Tài khoản mới (tuần). Bỏ logic tính %.
  - Xây dựng Tab lọc (Tất cả, Đang hoạt động, Vô hiệu hóa, Đã xác thực) logic Riverpod.
  - Code Dialog "Thêm người dùng mới" hỗ trợ đa Role (hiện thêm form chuyên môn nếu là Doctor).
  - Tích hợp logic "Khóa/Mở khóa" tài khoản (đổi Status thành disabled/active kèm Confirm Dialog).
  - Bổ sung các Color token còn thiếu vào `AppColors` (surfaceContainerLow, successContainer, secondaryContainer...).

- [x] **Redesign AppHeader Bác sĩ (Mobile)** (2026-07-20)
  - Đồng bộ màu sắc `AppBar` ở các màn hình con sang chuẩn xanh dương của Design.md.
  - Xây dựng lại `AppHeader` (top bar chính) hỗ trợ đa dạng layout: Home, Forum, Chat.
  - Tích hợp khung tìm kiếm (Search bar) trực tiếp vào nền Header (Forum, Chat) theo bản vẽ tham khảo.

- [x] **Xây dựng màn hình Cài đặt (admin_web)** (2026-07-20)
  - Tích hợp 3 Tab/Sub-page vào `admin_settings_screen.dart` qua `IndexedStack`.
  - Hỗ trợ menu con dạng Dropdown ngay trong `admin_sidebar.dart` để chuyển tab cài đặt.
  - Xây dựng 3 màn hình cài đặt: Topic (CRUD với ràng buộc postCount), Profile (Hiển thị & Edit Name/Password), Notifications (Toggle on/off).
  - Áp dụng Mock Data vào `AdminSettingsRepository`.

## Đang làm dở
- (Không còn tính năng nào của Bác sĩ bị sót trong giai đoạn này)

## Quyết định kỹ thuật đã chốt (không tự ý đổi)
- Màn hình "Đăng bài mới" cho Bác sĩ CHƯA làm trong phiên này, để dành làm sau khi có quyết định rõ về phạm vi.

## Refactor dùng chung (từ Home sang Core)
- Đã tách `AppHeader` từ `home_screen.dart` sang `lib/core/widgets/app_header.dart` để dùng chung cho cả màn hình Home và Forum, đảm bảo tính đồng bộ (chuông thông báo, avatar, trạng thái xác minh).
- State management: Riverpod
- Kiến trúc: Clean Architecture 4 lớp (data/domain/presentation)
- User tách 2 class: UserModel (data) và User (domain)
- Không tạo UI ai/ riêng cho app bác sĩ

## Việc cần làm tiếp theo (theo đúng thứ tự ưu tiên)
1. Tạo admin_layout.dart (đã hoàn thành)
2. Logic đầy đủ cho auth + verification (mock data) (đã hoàn thành)
3. Code admin_doctor/ (duyệt hồ sơ bác sĩ) — vì đây là điều kiện mở khóa bước 2
4. Code home/, forum/, chat/, profile/ cho app bác sĩ
5. Code admin_user/, admin_forum/, admin_dashboard/

## API cần backend implement
- **POST /api/auth/login**: Request `{ email, password }`. Response: `{ data: { UserID, Email, FullName, Role, Status, ... } }`.
- **POST /api/auth/register**: Request `{ FullName, Email, PhoneNumber, Password, Role }`. Response: `{ data: { UserID, Email, FullName, Role, Status, ... } }`.
- **POST /api/verification/submit**: Request `{ LicenseNumber, Specialty, Workplace, EvidenceFileURL }`. Response: `{ data: { VerificationID, UserID, Status, ... } }`.
- **GET /api/verification/status**: Request `(auth token)`. Response: `{ data: { VerificationID, Status, reason, ... } }`.
- **GET /api/forum/posts**: Request `?filter=all|unanswered|answered`. Response: `{ data: [ Post ] }`.
- **GET /api/forum/posts/:id**: Request `(post ID)`. Response: `{ data: Post }`.
- **GET /api/forum/posts/:id/comments**: Request `(post ID)`. Response: `{ data: [ Comment ] }`.
- **POST /api/forum/comments**: Request `{ PostID, Content, ParentCommentID (optional) }`. Response: `{ data: Comment }`.
- **GET /api/chat/conversations**: Request `(auth token)`. Response: `{ data: [ Conversation ] }`.
- **GET /api/chat/conversations/:id/messages**: Request `(conversation ID)`. Response: `{ data: [ Message ] }`.
- **POST /api/chat/patients/search**: Request `{ query }`. Response: `{ data: [ PatientSearchResult ] }`.
- **POST /api/chat/conversations/invite**: Request `{ recipientUserID, initialMessage }`. Response: `{ data: Conversation }`.
- **POST /api/chat/conversations/:id/respond**: Request `{ accept: true/false }`. Response: `{ data: Conversation }`.
- **WS /api/chat/ws**: WebSocket endpoint for real-time messaging.
- **GET /api/profile**: Request `(auth token)`. Response: `{ data: DoctorProfile }`.
- **PUT /api/profile/personal**: Request `{ fullName, email, phoneNumber, avatarURL }`. Response: `{ data: DoctorProfile }`.
- **PUT /api/profile/verification**: Request `{ licenseNumber, specialty, workplace, evidenceFileURL }`. Response: `{ data: DoctorProfile }`.
- **GET /api/profile/notifications**: Request `(auth token)`. Response: `{ data: NotificationSettings }`.
- **PUT /api/profile/notifications**: Request `NotificationSettings`. Response: `{ data: NotificationSettings }`.


## Rà soát file 15/10/2026

- Phát hiện 60 file lib bác sĩ và 10 file lib admin web chưa reachable từ
  main/test theo đồ thị import; đây là ứng viên rà soát, chưa xóa.
- Có 6 import admin web đang đi ra ngoài lib/core; cần sửa/compile lại.
- Chi tiết: [báo cáo file](../reports/workspace-files-2026-10-15.md).
