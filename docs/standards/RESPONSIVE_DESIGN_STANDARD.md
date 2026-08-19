# Chuẩn Thiết kế Responsive & Layout Standard (MediTwin)

Tài liệu này quy định các chuẩn mực giao diện và tính tương thích (Responsive) bắt buộc áp dụng cho toàn bộ dự án di động **MediTwinUI**. Mọi màn hình mới hoặc chỉnh sửa đều phải tuân thủ nghiêm ngặt các quy định này.

---

## 1. Các Ràng buộc Thiết kế Bắt buộc (Mandatory Layout Rules)

### 1.1. Nguyên tắc Zero Overflow (Chặn Tràn viền)
* **Quy định**: Tuyệt đối không để xảy ra bất kỳ lỗi tràn giao diện nào (`RenderFlex` overflow theo chiều dọc hoặc ngang, lỗi tràn viền thiết bị, lỗi tràn viewport, hoặc các ngoại lệ `BoxConstraints`).
* **Console Warnings**: Khi chạy ứng dụng trong chế độ Debug, console phải đảm bảo **0 cảnh báo** hoặc ngoại lệ liên quan đến layout.
* **Hình thức che giấu**: Không được phép sử dụng các widget che mắt như `ClipRect`, `OverflowBox`... để bỏ qua hoặc che giấu lỗi tràn giao diện khi chưa tìm hiểu và xử lý đúng nguyên nhân gốc rễ.

### 1.2. Co giãn Dòng ngang (Horizontal Wrapping in Rows)
* **Quy định**: Mọi widget văn bản (`Text`) chứa dữ liệu động, do người dùng nhập hoặc chuỗi đa ngôn ngữ (có thể thay đổi chiều dài) nằm bên trong một `Row` **bắt buộc** phải được bọc trong `Expanded` hoặc `Flexible`.
* **Xử lý tràn chữ**: Đặt thuộc tính `maxLines` và `overflow: TextOverflow.ellipsis` đúng ngữ cảnh để tránh đẩy các nút bấm hoặc biểu tượng tương tác ra ngoài khung hiển thị của màn hình.

### 1.3. Vùng Cuộn cho Hộp thoại & Modal (Scrollable Modal Containers)
* **Quy định**: Mọi hộp thoại (`Dialog`), bảng điều khiển phía dưới (`Bottom Sheet`), hoặc lớp phủ (`Modal Overlay`) có chứa các ô nhập liệu (`TextField`) hoặc danh sách động **bắt buộc** phải bọc nội dung bằng một widget hỗ trợ cuộn (như `SingleChildScrollView`, `ListView` hoặc `DraggableScrollableSheet` kết hợp cuộn).
* **Tránh che khuất bàn phím**: Sử dụng thuộc tính `MediaQuery.of(context).viewInsets.bottom` làm đệm lót dưới hoặc bọc trong vùng cuộn để tránh bàn phím ảo (soft keyboard) che mất các nút lưu, xác nhận.

### 1.4. Thiết kế dựa trên Constraints (Constraint-based Sizing)
* **Quy định**: Tránh việc chỉ định kích thước width/height cứng (hardcoded) cho các widget chứa nội dung có dung lượng co giãn.
* **Bộ điều phối co giãn**: Ưu tiên sử dụng `Expanded`, `Flexible`, `BoxConstraints`, `AspectRatio`, `LayoutBuilder`, hoặc `MediaQuery` để màn hình tự động co giãn từ kích thước tối thiểu **320dp** cho tới kích thước máy tính bảng hay máy tính.

### 1.5. Vùng an toàn (Safe Area & Insets)
* **Quy định**: Giữ các nút tương tác, thanh công cụ, tiêu đề nằm trong vùng an toàn hiển thị của thiết bị thông qua widget `SafeArea` (tránh camera tai thỏ, tai dơi, thanh điều hướng hệ thống).
* **Vùng chạm tối thiểu**: Các nút bấm, icon button tương tác phải đảm bảo kích thước chạm tối thiểu là **48dp** (theo tiêu chuẩn tiếp cận Accessibility) để người cao tuổi dễ dàng thao tác.

---

## 2. Các Breakpoint Responsive Bắt buộc

Ứng dụng phải được thiết kế và kiểm thử hoạt động trơn tru trên các kích thước chiều rộng màn hình sau:

| Nhóm Thiết bị | Breakpoint (Width) | Tỉ lệ điển hình (WxH) | Ví dụ Thiết bị tiêu biểu |
| :--- | :---: | :---: | :--- |
| **Mobile Nhỏ** | **320** | 320x568 | iPhone SE đời đầu, đồng hồ thông minh, thiết bị siêu nhỏ |
| **Mobile Trung bình** | **360** | 360x640 | Thiết bị Android phổ thông cỡ nhỏ |
| **Mobile Chuẩn** | **375** | 375x812 | iPhone X / 11 / 12 / 13 / 14 mini |
| **Mobile Lớn** | **390** | 390x844 | iPhone 12 / 13 / 14 / 15 dòng Pro |
| **Mobile Max** | **412** | 412x892 | Samsung Galaxy dòng Plus, Pixel dòng Pro |
| **Tablet Nhỏ / Fold** | **600** | 600x960 | Thiết bị màn hình gập (Foldable), Máy tính bảng 7-inch |
| **Tablet Chuẩn** | **768** | 768x1024 | iPad mini, iPad Portrait |
| **Tablet Lớn / PC** | **1024** | 1024x768 | iPad Pro, iPad Landscape, Laptop nhỏ |
| **Laptop HD** | **1366** | 1366x768 | Laptop văn phòng tiêu chuẩn |
| **Laptop Pro** | **1440** | 1440x900 | MacBook Air/Pro, Màn hình độ phân giải trung bình |
| **Desktop Full HD** | **1920** | 1920x1080 | Màn hình máy tính bàn tiêu chuẩn |

---

## 3. Quy chuẩn Đa ngôn ngữ (Localization) & Chữ (Typography)
* Không viết cứng (hardcode) bất kỳ chuỗi hiển thị nào lên UI. Tất cả phải được định nghĩa trong file `lib/l10n/app_vi.arb` (tiếng Việt) và `lib/l10n/app_en.arb` (tiếng Anh).
* Cung cấp khóa mô tả rõ ràng cho mỗi khóa dịch.
* Không được quy định chiều cao chữ (`height`) quá chặt chẽ khiến chữ bị cắt nửa (clip) khi người dùng bật tính năng phóng to chữ của hệ thống (Text Scale từ `1.0` đến `2.0`).

---

## 4. Quy tắc Lập trình UI Layout Testing

Để ngăn chặn lỗi giao diện lọt vào sản xuất, mỗi khi tạo mới một màn hình, nhà phát triển bắt buộc phải:
1. Viết Responsive Test cho màn hình đó bằng công cụ `ResponsiveTestHelper`.
2. Kiểm tra giao diện chạy qua 11 breakpoint và 4 mức Text Scale.
3. Không thực hiện gộp (merge) code nếu có bất kỳ lỗi tràn viền nào được thông báo bởi bộ test tự động.
4. Chạy phân tích tĩnh `flutter analyze` để đảm bảo không có cảnh báo nào từ trình phân tích của Flutter.
