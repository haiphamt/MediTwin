# GLOBAL CONSTRAINTS (RÀNG BUỘC TOÀN CỤC - MEDITWINUI)

Các quy tắc dưới đây áp dụng cho **toàn bộ mã nguồn**, **mọi màn hình**, **mọi chức năng** và **mọi phản hồi** của dự án di động Frontend (MediTwinUI). Không được bỏ qua hoặc tự ý thay đổi.

---

# 1. Quy tắc chung

* Không tự ý thêm chức năng ngoài yêu cầu đặc tả.
* Không tự ý thay đổi nghiệp vụ (Business Rule).
* Không tự ý đổi tên chức năng hoặc màn hình trên giao diện.
* Không tự ý gộp hoặc tách màn hình nếu chưa có sự phê duyệt kỹ thuật.
* Nếu phát hiện yêu cầu thiếu, mâu thuẫn hoặc chưa rõ, phải dừng lại và làm rõ trước khi viết mã nguồn. Không được tự ý suy đoán.

---

# 2. Quy tắc ngôn ngữ

## Trong tài liệu kỹ thuật & code
* Toàn bộ nội dung mô tả kỹ thuật viết bằng **tiếng Việt**.
* Chỉ giữ nguyên tiếng Anh đối với: Domain, Feature, Screen, API, Class, Widget, Database Table/Field, và các thành phần Flutter Component.
* Ví dụ đặt tên: `MedicineDetailScreen`, `MedicineRepository`, `DoctorCard`.

## Trên giao diện người dùng (UI)
* **100% nội dung hiển thị cho người dùng phải bằng tiếng Việt.**
* Toàn bộ chuỗi giao diện hiển thị (Error Message, Empty State, Label, v.v.) phải được quản lý qua hệ thống Localization chuẩn (`AppLocalizations` thông qua tệp `app_vi.arb`).
* Tuyệt đối không viết cứng (hardcode) chuỗi giao diện trực tiếp trong các tệp Widget thuộc thư mục `presentation`.
* Tránh tuyệt đối lỗi hiển thị ký tự (Mojibake) bằng cách lưu trữ mọi tệp tài nguyên ngôn ngữ dưới dạng **UTF-8 không có BOM**.

---

# 3. Quy tắc đặt tên Suffix (Hậu tố lớp)

Để đảm bảo tính đồng bộ kiến trúc, các lớp đối tượng phải tuân thủ nghiêm ngặt hậu tố:
* Màn hình chính: `...Screen` (Ví dụ: `HomeScreen` trong tệp `home_screen.dart`).
* Widget/Card tái sử dụng: `...Widget` hoặc `...Card` (Ví dụ: `DoctorCard` trong tệp `doctor_card.dart`).
* Lớp quản lý trạng thái: `...Provider` trong tệp `..._provider.dart`.
* Giao diện dữ liệu: `...Repository` trong tệp `..._repository.dart`.
* Lớp triển khai Repository: `...RepositoryImpl` trong tệp `..._repository_impl.dart`.
* Lớp dữ liệu: `...Model` trong tệp `..._model.dart`.
* Lớp Bottom Sheet: `...BottomSheet` trong tệp `..._bottom_sheet.dart`.
* Lớp hộp thoại: `...Dialog` trong tệp `..._dialog.dart`.

---

# 4. Ràng buộc Thiết kế & UX (Tổng quát)

* Hệ thống tuân thủ Material Design 3 và phong cách thiết kế tối giản, sạch sẽ được mô tả chi tiết tại tài liệu [ui_ux_specification.md](file:///d:/AISC26/MediTwinUI/docs/ui_ux_specification.md).
* **Nghiêm cấm** sử dụng phong cách Glassmorphism hoặc Neumorphism dưới mọi hình thức (cấm cài đặt các thư viện liên quan trong `pubspec.yaml`).
* **Nghiêm cấm** sử dụng Gradient làm nền cho Button hoặc Card. Chỉ cho phép Gradient nhẹ tại vùng Header hoặc Hero Section.
* Khoảng cách bố cục (padding) mặc định toàn hệ thống là `24dp` (AppConstants.padding), vùng chạm tối thiểu là `48dp` (AppConstants.minTouchTarget) và bán kính bo góc card là `28dp` (AppConstants.radiusCard).
* **Ràng buộc Bố cục & Phản hồi (Layout & Responsive Design)** (BẮT BUỘC):
  * **Tuyệt đối không để xảy ra lỗi tràn bố cục (RenderFlex overflow, bottom/right/left/viewport overflow)** hoặc ngoại lệ `BoxConstraints` trên mọi màn hình, widget, dialog, bottom sheet, và card.
  * Hỗ trợ tối thiểu chiều rộng màn hình **320dp** mà không bị lỗi giao diện. Hoạt động tốt trên cả điện thoại nhỏ, vừa, lớn, máy tính bảng, và các hướng xoay màn hình (Portrait/Landscape).
  * Mọi văn bản động hoặc chuỗi địa phương hóa (Localization) nằm trong `Row` bắt buộc phải được bọc bằng `Expanded` hoặc `Flexible` để tự động xuống dòng hoặc hiển thị dấu ba chấm (`overflow: TextOverflow.ellipsis`), cấm để tràn ngang.
  * Tất cả Dialog, Bottom Sheet chứa các trường nhập liệu (`TextField`) hoặc danh sách động bắt buộc phải được bọc trong các widget cuộn (như `SingleChildScrollView`, `ListView`) để tránh tràn dọc khi bàn phím xuất hiện hoặc khi tỷ lệ chữ của hệ thống tăng cao (Accessibility).
  * Tránh sử dụng kích thước cứng (`width`, `height` cố định) cho các phần tử chứa text động. Ưu tiên sử dụng `Expanded`, `Flexible`, `BoxConstraints`, `AspectRatio`, `LayoutBuilder` hoặc `MediaQuery`.
  * Tôn trọng vùng an toàn (`SafeArea`) và khoảng đệm bàn phím để tránh các phần tử tương tác bị che khuất.

---

# 5. Quy tắc Offline First

* Ứng dụng hoạt động theo mô hình Offline First, dữ liệu luôn được Đọc/Ghi cục bộ vào SQLite trước tiên.
* Các chức năng bắt buộc phải chạy offline: Quản lý thuốc, Tủ thuốc cá nhân/gia đình, Lịch uống thuốc trong ngày, Hồ sơ sức khỏe.
* Cơ chế đồng bộ hóa ngầm và giải quyết xung đột được thực hiện dựa trên quy định tại tệp [flutter_frontend_architecture.md](file:///d:/AISC26/MediTwinUI/docs/flutter_frontend_architecture.md).

---

# 6. Quy tắc nghiệp vụ các Module

## Quản lý Gia đình (Family)
* Một người dùng được tham gia/quản lý nhiều gia đình.
* Tủ thuốc chung của gia đình được thiết kế và hiển thị dưới dạng màn hình/mô-đun riêng biệt để phục vụ tốt cho việc phân tách dữ liệu, không gộp chung vào tab tủ thuốc cá nhân.
* Hồ sơ sức khỏe của thành viên gia đình chỉ được hiển thị khi chủ sở hữu bật quyền chia sẻ tương ứng.
* Chia sẻ Tủ thuốc cá nhân: Thành viên có thể chia sẻ tủ thuốc cá nhân cho thành viên khác (chế độ chỉ xem VIEW_ONLY). Người nhận chia sẻ chỉ được xem danh sách thuốc/đơn thuốc và có thể bật/tắt nhận nhắc nhở uống thuốc của người chia sẻ.

## Trợ lý ảo AI (AI Assistant)
* AI không được tự ý truy cập dữ liệu. Mỗi lần AI sử dụng dữ liệu bệnh án phải hiển thị Bottom Sheet yêu cầu người dùng tích chọn cấp quyền cụ thể.
* Dữ liệu gửi lên AI chỉ bao gồm những phần đã được tích chọn.

## Kết nối Bác sĩ (Doctor & Community)
* Bác sĩ chỉ được quyền xem các tệp tin/đơn thuốc được bệnh nhân chủ động đính kèm gửi trong phòng trò chuyện 1-1. Không được tự động truy cập toàn bộ bệnh án.
* Người dùng chỉ được nhắn tin riêng với Bác sĩ khi Bác sĩ đồng ý yêu cầu trò chuyện.

## Số hóa OCR (OCR Scanning)
* OCR chỉ đóng vai trò là một phương thức nhập liệu nhanh cho **Đơn thuốc** và **Kết quả xét nghiệm**.
* Không tự động lưu dữ liệu quét thô. Bắt buộc hiển thị màn hình kiểm tra kết quả OCR để người dùng phê duyệt/hiệu chỉnh trước khi lưu chính thức.

---

# 7. Ràng buộc Quản lý tệp và Git Worktree

* **Xóa tệp tạm:** Phải xóa toàn bộ các tệp tạm (ví dụ: `*.tmp`, `*.temp`, `*.log`, các tệp báo cáo nháp `check_result*.txt`) ngay sau khi sử dụng xong để giữ sạch dự án.
* **Worktree sạch sẽ:** Luôn giữ cho Git Working Tree sạch sẽ. Tất cả các tệp mới tạo phải được khai báo trong `.gitignore` hoặc commit ngay, không để lại các tệp chưa theo dõi (untracked) hoặc các chỉnh sửa chưa cam kết gây bẩn workspace.

---

# 8. Ràng buộc Bảo mật dự án đóng (Proprietary Security Constraints)

Do ứng dụng là dự án đóng (không phải mã nguồn mở), lập trình viên phải thực hiện nghiêm ngặt các quy tắc bảo mật sau:
1. **Bảo mật sở hữu trí tuệ:** Không đưa mã nguồn lên các nền tảng public repository (GitHub public, GitLab public). Không chia sẻ tệp tài liệu hay cấu trúc cơ sở dữ liệu cho bất kỳ bên thứ ba nào.
2. **Lưu trữ Token an toàn:** Tuyệt đối không lưu trữ Access Token (JWT), mật khẩu người dùng hoặc các thông tin xác thực nhạy cảm vào SharedPreferences thông thường. Bắt buộc lưu trữ thông qua bộ nhớ phần cứng bảo mật bằng thư viện `flutter_secure_storage`.
3. **Mã hóa DB cục bộ:** Các bảng chứa thông tin nhạy cảm của người dùng (bệnh án, lịch sử dùng thuốc, kết quả xét nghiệm) lưu trên SQLite cục bộ phải được mã hóa ở mức cơ sở dữ liệu (sử dụng SQLCipher) hoặc mã hóa dữ liệu các trường nhạy cảm trước khi ghi xuống.
4. **Cô lập phiên AI:** Chỉ truyền tải dữ liệu đến API Gemini/AI Gateway khi có yêu cầu cụ thể của phiên và có sự đồng ý của người dùng. Không được lưu trữ cục bộ hay ghi nhật ký (log) lịch sử nội dung chat nhạy cảm vào tệp tin trên thiết bị.
5. **Không ghi cứng khóa bí mật (No Hardcoded Secrets):** Tuyệt đối cấm ghi cứng API key, OAuth Client ID hoặc URL server backend trong mã nguồn. Bắt buộc cấu hình qua tệp môi trường `.env` (đã được gitignore) hoặc truyền qua lệnh build `flutter run --dart-define=API_KEY=...`.
6. **Bảo mật kênh truyền:** Toàn bộ API và kết nối WebSocket trao đổi dữ liệu bệnh án bắt buộc phải chạy qua giao thức bảo mật mã hóa HTTPS và WSS.