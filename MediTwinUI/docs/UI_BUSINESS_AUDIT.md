# MediTwin UI & Business Flow Audit (UI_BUSINESS_AUDIT.md)

Tài liệu này chứa kết quả rà soát chi tiết giao diện (UX/UI), luồng nghiệp vụ (Business Flow), khả năng đáp ứng giao diện (Responsive), khả năng tiếp cận (Accessibility), và đa ngôn ngữ (Localization) của dự án di động di động Client **MediTwinUI**.

---

## 1. TỔNG QUAN HỆ THỐNG HIỆN TẠI (Current State)

MediTwinUI là giao diện di động chăm sóc sức khỏe cá nhân và gia đình. Hiện tại, ứng dụng đã xây dựng cấu trúc thư mục rõ ràng theo các Feature chính (AI Assistant, Auth, Community, Family, Health Profile, Home, Medicine, Profile) sử dụng mô hình quản lý trạng thái Riverpod và định tuyến GoRouter.

Tuy nhiên, giao diện tổng thể còn mang phong cách thô sơ của Material Design 3 mặc định, thiếu các tinh chỉnh cao cấp về khoảng cách, cấu trúc bo góc, và có sự không đồng nhất về mặt đồ họa (nhiều nút bấm và thẻ tự định nghĩa các thuộc tính thô mà không thông qua hệ thống token).

---

## 2. RÀ SOÁT CÁC ĐIỂM SAI BIỆT NGHIỆP VỤ (Business Mismatches)

Đối chiếu trực tiếp mã nguồn với Specs, phát hiện các điểm sai lệch và thiếu sót nghiệp vụ cốt lõi sau:

| Module / Luồng | Trạng thái Đặc tả (Expected) | Trạng thái Hiện tại (Current) | Mức độ | Phương án khắc phục (Required Fix) |
| :--- | :--- | :--- | :---: | :--- |
| **Trợ lý ảo AI** | - AI không được tự ý truy cập dữ liệu.<br>- Mỗi lần AI sử dụng dữ liệu bệnh án phải hiển thị Bottom Sheet yêu cầu người dùng tích chọn cấp quyền cụ thể.<br>- Quyền mặc định phải là tắt (Privacy by Default). | - Biến `_shareMeds` mặc định là `true` (dòng 22 trong `ai_assistant_screen.dart`).<br>- Hộp thoại cấp quyền riêng tư chỉ hiển thị khi người dùng tự nhấn nút cài đặt (tune) trên AppBar. Không tự động nhắc nhở trước khi trò chuyện. | **Cao** | Đặt mặc định `_shareMeds = false` và `_shareLabs = false`. Tự động gọi hiển thị Bottom Sheet cấp quyền khi người dùng bắt đầu phiên chat hoặc trước tin nhắn đầu tiên gửi dữ liệu sức khỏe. |
| **Quản lý Gia đình** | - **Quy tắc đính chính:** Tủ thuốc Gia đình là một mô-đun/màn hình tách biệt hoàn toàn so với Tủ thuốc Cá nhân.<br>- Tránh gộp chung tủ thuốc cá nhân và gia đình thành Tab trên màn hình Health. | - Hiện tại tủ thuốc cá nhân và gia đình đang hoạt động độc lập (đúng nghiệp vụ sửa đổi).<br>- Tuy nhiên, luồng điều hướng giữa các màn hình này còn rườm rà. | **Trung bình** | Giữ nguyên kiến trúc màn hình độc lập của Tủ thuốc Gia đình (Family Cabinet) và Tủ thuốc Cá nhân (Medicine Cabinet). Cải thiện tính rõ ràng của ngữ cảnh (Context) gia đình thông qua nhãn (Label) và thông báo quyền của thành viên. |
| **Chia sẻ Tủ thuốc** | - Cho phép chia sẻ tủ thuốc cá nhân trong Family (VIEW_ONLY).<br>- Người nhận chia sẻ có quyền xem thuốc/đơn thuốc và bật/tắt nhắc nhở uống thuốc của người chia sẻ. | - Chưa hỗ trợ tính năng chia sẻ tủ thuốc cá nhân giữa các thành viên. | **Cao** | Đã thiết kế và tích hợp hoàn chỉnh màn hình `SharedMedicineCabinetScreen`, nút "Xem tủ thuốc" trên danh sách thành viên, và logic toggle nhắc nhở uống thuốc. |
| **Số hóa OCR** | - OCR chỉ dùng để nhập nhanh **Đơn thuốc (Prescription)** và **Kết quả xét nghiệm (Lab Result)**.<br>- Tuyệt đối không dùng OCR để nhập trực tiếp tủ thuốc.<br>- Bắt buộc phải có bước kiểm tra kết quả OCR (không tự động lưu thô). | - Màn hình thêm thuốc trực tiếp (`add_medicine_screen.dart` dòng 183) hiển thị nút quét OCR khi chọn loại thuốc kê đơn.<br>- Màn hình thêm đơn thuốc (`add_prescription_screen.dart`) lại thiếu tính năng quét OCR đơn thuốc.<br>- `add_lab_result_screen.dart` tự động điền giá trị trực tiếp mà không có thông báo xác nhận dữ liệu OCR rõ ràng. | **Cao** | - Xoá nút quét OCR khỏi màn hình thêm thuốc trực tiếp.<br>- Thêm nút quét OCR vào màn hình thêm đơn thuốc chính.<br>- Bổ sung card/dialog thông báo kết quả AI trích xuất để người dùng xác nhận và chỉnh sửa trước khi lưu chính thức. |
| **Kết nối Bác sĩ** | - Trong phòng chat 1-1 riêng tư, người dùng có nút `+` để chia sẻ hồ sơ y tế (Đơn thuốc, Kết quả xét nghiệm, Tủ thuốc, Lịch tiêm chủng).<br>- Các hồ sơ được chia sẻ hiển thị dưới dạng thẻ (Card) cấu trúc trực quan trong chat.<br>- Bác sĩ chỉ xem được hồ sơ được gửi cụ thể này. | - Bong bóng chat trong `chat_screen.dart` chỉ hỗ trợ gửi tin nhắn văn bản thường.<br>- Nút `+` hoàn toàn không có.<br>- Tệp `share_record_bottom_sheet.dart` đã được định nghĩa nhưng chưa được tích hợp sử dụng ở bất kỳ đâu. | **Cao** | Tích hợp nút `+` bên cạnh TextField của phòng chat để mở `ShareRecordBottomSheet`. Khi chọn hồ sơ, tạo tin nhắn đặc biệt biểu diễn hồ sơ dưới dạng Card cấu trúc trong danh sách bong bóng chat. |

---

## 3. RÀ SOÁT SỰ KHÔNG ĐỒNG NHẤT VỀ THIẾT KẾ (UI Inconsistencies)

1. **Sử dụng màu sắc ngoài hệ thống (Off-Brand Colors):**
   - Trong `add_lab_result_screen.dart` và `add_medicine_screen.dart`, màu tím Tailwind (`Color(0xFF8B5CF6)`) được sử dụng cho phần quét tài liệu OCR. Màu này hoàn toàn không nằm trong bảng màu brand Blue/Slate quy định trong `app_colors.dart`.
   - Trong `medicine_card.dart`, container chứa icon của thuốc sử dụng màu xanh cyan (`const Color(0xFF0EA5E9)`) thay vì màu primary hoặc secondary của brand.
2. **Bo góc không đồng nhất (Corner Radius Inconsistency):**
   - Nhiều thẻ card (`medicine_card.dart`, `lab_result_card.dart`, `add_medicine_screen.dart`) đang tự sử dụng bo góc cứng `12` hoặc `16` thay vì lấy từ token `AppConstants.radiusCard = 28.0`.
   - Các nút bấm sử dụng bo góc tự do thay vì stadium border hoặc `AppConstants.radiusButton = 100`.
3. **Lạm dụng bóng đổ (Shadow & Elevation Issues):**
   - Tệp `add_medicine_screen.dart` tự định nghĩa các card chứa `boxShadow` lớn để tạo chiều sâu nổi. Điều này vi phạm quy tắc thiết kế Material 3 dạng phẳng / border mỏng trong đặc tả gốc (quy định thẻ card có độ nổi `0dp` và dùng border `1dp` màu `#E2E8F0` để phân tách thông tin).
   - Menu dropdown và các sheet chưa có bóng đổ nhẹ chuẩn để thể hiện tính chất nổi (floating).

---

## 4. RÀ SOÁT KHẢ NĂNG ĐÁP ỨNG & TIẾP CẬN (Responsive & Accessibility)

1. **Vấn đề tràn viền / Layout Overflow:**
   - Một số phần tử chữ dài nằm trong `Row` tại màn hình `doctor_center_view.dart` và `family_detail_screen.dart` chưa được bọc cẩn thận bằng `Flexible` hoặc `Expanded`, dễ gây lỗi tràn ngang (horizontal overflow) khi kích thước chữ của hệ thống tăng cao (Elderly-Friendly text scaling).
2. **Vùng tương tác cảm ứng (Touch Targets):**
   - Một số icon button nhỏ (ví dụ nút thêm thuốc nhanh, các lựa chọn vai trò hoặc nút hủy trên timeline) chưa đảm bảo vùng chạm tối thiểu `48dp` (AppConstants.minTouchTarget), gây khó khăn cho người cao tuổi hoặc người run tay.
3. **Bàn phím che khuất (Keyboard Occlusion):**
   - Tại màn hình thêm thuốc và trò chuyện, vùng nhập liệu hoặc các nút lưu ở phía dưới cần được đảm bảo tránh che khuất bởi bàn phím ảo bằng cách sử dụng `SingleChildScrollView` kết hợp điều chỉnh đệm dưới (`MediaQuery.of(context).viewInsets.bottom`).

---

## 5. ĐA NGÔN NGỮ (Localization Issues)

- **Vi phạm nghiêm trọng nhất:** Không hề có cấu hình localization thực tế cho các chuỗi hiển thị.
- Dự án có sử dụng `flutter_localizations` trong `main.dart` nhưng không tạo file `app_vi.arb`.
- Tất cả các nhãn điều hướng chính trong `main_shell_screen.dart` đều được viết cứng (hardcode) bằng tiếng Anh (`'Home'`, `'Health'`, `'Family'`, `'Community'`, `'AI'`).
- Rất nhiều thông báo lỗi và gợi ý trong các màn hình presentation được viết cứng tiếng Việt trực tiếp thay vì thông qua `AppLocalizations`.

---

## 6. PHÂN LOẠI ƯU TIÊN SỬA ĐỔI (Priority Classification)

### ƯU TIÊN 1: NGAI LẬP TỨC (Critical & Business Core)
- [ ] Bổ sung cơ chế Localization: Tạo file `app_vi.arb` tiếng Việt toàn diện và chuyển toàn bộ chuỗi hiển thị sang localization. Sửa đổi nhãn điều hướng dưới Bottom Nav sang tiếng Việt.
- [ ] Chỉnh sửa luồng bảo mật AI: Đặt mặc định permissions là OFF. Bắt buộc hiển thị Privacy Selection Bottom Sheet trước khi AI bắt đầu phiên chat truy cập hồ sơ.
- [ ] Tích hợp tính năng chia sẻ hồ sơ trong Chat bác sĩ: Thêm nút `+` vào phòng chat 1-1, kích hoạt `ShareRecordBottomSheet` và vẽ bong bóng chat dạng Card khi hồ sơ được chia sẻ.
- [ ] Đồng bộ hóa thiết kế màu sắc: Loại bỏ triệt để màu tím `#8B5CF6` và xanh cyan `#0EA5E9`, chuyển về hệ màu brand Blue/Slate.
- [ ] Sửa lỗi thiết kế bo góc và shadow: Áp dụng bo góc `28dp` cho tất cả các thẻ và dialog, loại bỏ bóng đổ card mặc định và thay thế bằng viền mỏng `1dp` màu `#E2E8F0` phẳng trên nền trắng.

### ƯU TIÊN 2: TRUNG BÌNH (Flow & UX Polish)
- [ ] Chỉnh sửa luồng OCR: Xóa OCR khỏi nhập thuốc thủ công, bổ sung OCR vào luồng thêm đơn thuốc mới. Bổ sung lớp kiểm tra kết quả OCR (ngăn tự động lưu thô).
- [ ] Thiết kế lại Inventory Stepper: Đưa bộ điều chỉnh số lượng `[-] 12 [+]` về dạng tối giản, đồng bộ trực quan hơn trên medicine card.
- [ ] Cải thiện vùng chạm tối thiểu và lỗi tràn text: Bọc tất cả chữ động trong `Row` bằng `Expanded` / `Flexible` và đảm bảo vùng touch target của các nút bấm `>= 48dp`.

### ƯU TIÊN 3: THẤP (Refinement & Motion)
- [ ] Thêm các micro-interactions tinh tế cho các nút bấm và khi thay đổi số lượng thuốc.
- [ ] Bổ sung các test layout tự động cơ bản để phát hiện lỗi RenderFlex overflow.
