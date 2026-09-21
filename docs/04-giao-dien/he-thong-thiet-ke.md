# HỆ THỐNG THIẾT KẾ GIAO DIỆN (DESIGN SYSTEM - MEDITWIN)

> [!IMPORTANT]
> Tài liệu này quy chuẩn toàn bộ bảng màu (Color Palette), kiểu chữ (Typography), khoảng cách (Spacing Grid), bo góc (Border Radius) và các nguyên tắc thiết kế co giãn Responsive, Tiếp cận (Accessibility) của hệ sinh thái **MediTwin**.
> Mọi thành phần giao diện trên `MediTwinUI`, `AdminDoctorUI` (Mobile) và `admin_web` bắt buộc phải tuân thủ nghiêm ngặt theo tài liệu này.

---

## 1. Bảng Màu Hệ Thống (Color Palette)

Hệ thống sử dụng bảng màu y tế hiện đại với tông xanh dương chủ đạo kết hợp nền xám sáng (Slate), mang lại cảm giác an tâm, tin cậy và sạch sẽ.

### 1.1. Bảng màu Ứng dụng Di động (MediTwinUI & Doctor Mobile)

| Token | Tên Màu | Mã Hex | Ý nghĩa & Vị trí Sử dụng |
| :--- | :--- | :--- | :--- |
| **Primary** | Modern Blue | `#5B8DEF` | Màu thương hiệu chủ đạo, nút bấm chính, FAB, tab đang chọn. |
| **Secondary** | Pastel Blue | `#99C2FF` | Màu phụ, điểm nhấn các khối thẻ và chỉ báo lựa chọn. |
| **Accent** | Light Blue | `#E6F0FF` | Nền các chip phân loại đang kích hoạt, vùng chứa trạng thái nổi bật. |
| **Background** | Slate 50 | `#F8FAFC` | Nền toàn bộ ứng dụng (sắc thái xám sáng mát dịu). |
| **Surface** | Pure White | `#FFFFFF` | Nền thẻ thuốc, hộp thoại Bottom Sheet, Dialog, Card. |
| **Text Primary** | Slate 800 | `#1E293B` | Tiêu đề màn hình, tên thuốc, văn bản chính có độ tương phản cao. |
| **Text Secondary** | Slate 500 | `#64748B` | Mô tả phụ, ngày giờ, nhãn hướng dẫn, văn bản thứ cấp. |
| **Success** | Soft Green | `#81C784` | Trạng thái đã uống trong ngày, thông báo lưu thành công. |
| **Warning** | Soft Orange | `#FFB74D` | Cảnh báo nhắc lại cữ chưa uống, cảnh báo sắp hết thuốc, hàng đợi chờ đồng bộ. |
| **Danger / Error** | Soft Red | `#EF8B8B` | Cảnh báo bỏ lỡ cữ thuốc, thuốc hết hạn sử dụng, nhãn dị ứng, nút xóa. |
| **Offline Banner** | Slate 400 | `#94A3B8` | Thanh thông báo trạng thái hoạt động ngoại tuyến. |
| **Border** | Slate 200 | `#E2E8F0` | Đường viền mảnh ngăn cách thẻ và phân vùng bố cục. |

---

### 1.2. Bảng màu Trang Quản trị Web (Admin Web Portal)
* **Primary Admin Blue**: `#00418f` (hoặc `#0058bc` cho mục menu đang chọn).
* **Secondary Admin Blue**: `#0070eb` (nút hành động phụ, liên kết thao tác).
* **Tertiary Cyan**: `#00c4df` (nhãn trạng thái nổi bật, badge kiểm duyệt).
* **Surface Containers**: Thang độ sâu từ `#eff4ff` (thấp nhất) đến `#d3e4fe` (cao nhất) tạo phân cấp khối thông tin quản trị.

---

## 2. Quy Chuẩn Kiểu Chữ (Typography)

Sử dụng bộ font không chân hiện đại (**Inter / Roboto** cho Ứng dụng Di động, **Manrope** cho Trang Quản trị Web) đảm bảo độ tương phản cao, dễ đọc đối với người lớn tuổi.

* **Tiêu đề lớn (Display Large)**: Size `24sp` - `32sp`, Bold, màu Slate 800 (Line Height: 32dp - 40dp). Dùng cho tiêu đề màn hình chính.
* **Tiêu đề phân mục (Headline Medium)**: Size `20sp` - `22sp`, Semi-bold, màu Slate 800 (Line Height: 28dp). Dùng cho tên các khối chức năng.
* **Tiêu đề thẻ (Headline Small)**: Size `18sp`, Bold, màu Slate 800 (Line Height: 24dp). Dùng cho tên thuốc trên thẻ.
* **Văn bản chính (Body Large)**: Size `16sp`, Regular, màu Slate 800 (Line Height: 24dp). Dùng cho nội dung hướng dẫn, đoạn văn.
* **Văn bản phụ (Body Medium)**: Size `14sp` - `15sp`, Medium, màu Slate 500 (Line Height: 20dp). Dùng cho mô tả liều lượng, trạng thái.
* **Nhãn ghi chú (Label Small)**: Size `11sp` - `13sp`, Medium, màu Slate 500 (Line Height: 16dp). Dùng cho nhãn ngày cữ, giờ hẹn.
* **Chữ nút bấm (Label Large)**: Size `16sp`, Semi-bold, màu Trắng hoặc Slate 800.

---

## 3. Khoảng Cách, Bo Góc & Vùng Chạm (Spacing, Radii & Touch Targets)

### 3.1. Quy chuẩn Khoảng cách (Spacing Grid)
* **Khoảng cách lề màn hình**: `16dp` đến `24dp` (tối thiểu 16dp trên màn hình nhỏ 320dp).
* **Khoảng cách giữa các thẻ (Card Spacing)**: `12dp` đến `16dp`.
* **Khoảng cách đệm bên trong thẻ (Padding)**: `16dp`.

### 3.2. Quy chuẩn Bo góc (Border Radius)
* **Thẻ và Hộp thoại (Cards & Bottom Sheets)**: `16dp` đến `20dp`.
* **Nút bấm hành động (Buttons)**: `12dp` đến `16dp`.
* **Chip và Tag trạng thái**: `8dp` đến `12dp`.

### 3.3. Vùng chạm Tương tác Tiếp cận (Accessibility Touch Target)
* Toàn bộ các phần tử tương tác (nút bấm, bộ đếm stepper `[-] [+]`, checkbox, nút radio, FAB) bắt buộc phải duy trì vùng chạm tối thiểu **48dp x 48dp** nhằm tuân thủ tiêu chuẩn **WCAG 2.1 AAA**, giúp người cao tuổi dễ dàng bấm chính xác.

---

## 4. Quy Tắc Bố Cục Co Giãn (Responsive Design Rules - Ràng Buộc Cứng Bắt Buộc)

> [!CAUTION]
> **RÀNG BUỘC CỨNG (NON-NEGOTIABLE CONSTRAINT)**:
> Mọi màn hình và thành phần giao diện trong hệ thống MediTwin bắt buộc phải có tính chất **Co giãn Linh hoạt (Responsive)**, hoạt động trơn tru và thẩm mỹ trên mọi kích cỡ màn hình, độ phân giải và tỷ lệ khung hình của các dòng điện thoại thông minh hiện nay.
> Tuyệt đối không chấp nhận bất kỳ màn hình nào bị cố định kích thước cứng nhắc gây tràn viền, đè chữ, vỡ layout hoặc che khuất nút bấm thao tác.

### 4.1. Tiêu chuẩn Thích ứng Đa Kích thước & Tỷ lệ Thiết bị (Multi-Device Adaptability)
* **Dải kích thước hỗ trợ tối thiểu**: Ứng dụng phải hiển thị đầy đủ, tự nhiên, không phát sinh lỗi từ màn hình có chiều rộng siêu nhỏ **320dp** (iPhone SE 1st Gen, Unihertz, smartphone giá rẻ), dải smartphone hiện đại phổ biến **360dp - 430dp** (iPhone 11/12/13/14/15/16 Pro Max, Samsung Galaxy S/A Series, Google Pixel, Xiaomi, Oppo), các thiết bị màn hình gập (Foldables dạng mở rộng), cho đến máy tính bảng cỡ nhỏ và lớn **600dp - 1024dp+**.
* **Đa dạng tỷ lệ khung hình**: Tương thích hoàn toàn từ màn hình tỉ lệ truyền thống `16:9`, màn hình chuẩn hiện đại `18:9`, `19.5:9`, `20:9`, `21:9` (Sony Xperia) cũng như tỷ lệ vuông/gần vuông `4:3`, `1:1` trên màn hình ngoài của điện thoại gập.
* **Hỗ trợ chế độ Chữ Lớn (Text Scale Factor)**: Bố cục phải duy trì tính toàn vẹn khi người dùng bật chế độ phóng to chữ hệ thống từ **1.0x**, **1.4x**, **1.8x** lên tới **2.0x** dành cho người cao tuổi hoặc người suy giảm thị lực.

### 4.2. Chính Sách Không Tràn Giao Diện Tuyệt Đối (Zero-Overflow Policy)
* **Quy chuẩn 0 Overflow**: Cấm tuyệt đối phát sinh lỗi tràn pixel (`RenderFlex overflowed by ... pixels`) ở cả chiều ngang (Horizontal) lẫn chiều dọc (Vertical).
* **Console sạch sẽ**: Khi chạy ứng dụng ở chế độ Debug trên bất kỳ thiết bị nào, terminal và Flutter DevTools phải đảm bảo đạt **0 cảnh báo layout overflow** và **0 ngoại lệ `BoxConstraints`**.

### 4.3. Bọc Chữ Trong Hàng Ngang (Horizontal Text Wrapping & Flex Layout)
* **Quy tắc vàng cho `Row`**: Mọi widget hiển thị văn bản mang tính động (tên thuốc, hàm lượng, hướng dẫn uống, tên người thân, chỉ số y tế, nhãn trạng thái...) nằm bên trong `Row` **bắt buộc phải được bọc trong `Expanded` hoặc `Flexible`**.
* **Cắt chữ an toàn**: Phải luôn thiết lập thuộc tính `overflow: TextOverflow.ellipsis` kèm theo `maxLines` thích hợp (thường là 1-2 dòng cho tiêu đề thẻ, 2-3 dòng cho mô tả) để tránh việc chữ dài đẩy các icon hoặc nút bấm hành động ra ngoài khung viền màn hình.
* **Cấm Row cứng**: Tuyệt đối không đặt liên tiếp nhiều widget có kích thước co giãn tự do trong cùng một `Row` mà không định nghĩa tỷ lệ phân bổ (`flex`).

### 4.4. Cấm Kích Thước Cố Định Cho Khối Động (No Hardcoded Fixed Sizing)
* **Kích thước thích ứng (Constraint-Based Sizing)**: Cấm hardcode chiều rộng (`width: 380`) hoặc chiều cao (`height: ...`) cố định trên các thẻ, banner hoặc khối chứa nội dung có dung lượng biến thiên.
* **Bộ điều phối thích ứng**: Ưu tiên sử dụng các layout adapter linh hoạt của Flutter:
  - `Expanded`, `Flexible`, `Spacer` để phân bổ không gian theo tỷ lệ.
  - `LayoutBuilder` để quyết định cấu trúc hiển thị theo độ rộng thực tế (`constraints.maxWidth`).
  - `MediaQuery.sizeOf(context)` hoặc `MediaQuery.orientationOf(context)` để tính toán tỷ lệ tương đối thay vì dùng số tuyệt đối.
  - `Wrap` thay cho `Row` khi danh sách các chip phân loại hoặc nút bấm có khả năng rớt dòng khi gặp màn hình nhỏ hoặc font chữ lớn.

### 4.5. Xử Lý Bàn Phím Ảo & Hộp Thoại Cuộn (Keyboard Insets & Scrollable Modals)
* **Hộp thoại và Form cuộn được**: Mọi Dialog, Bottom Sheet (`showModalBottomSheet`), Modal popup hoặc màn hình có form nhập liệu (`TextField`) **bắt buộc phải bọc trong widget cuộn** (`SingleChildScrollView` hoặc `ListView`) với `physics: const ClampingScrollPhysics()`.
* **Cấu hình BottomSheet chuẩn**: Luôn đặt `isScrollControlled: true` khi gọi `showModalBottomSheet` để modal có thể mở rộng chiều cao tự nhiên theo nội dung.
* **Tránh che khuất khi mở bàn phím**: Phải cấu hình lề đáy theo độ cao bàn phím ảo:
  ```dart
  padding: EdgeInsets.only(
    bottom: MediaQuery.of(context).viewInsets.bottom + 16,
    left: 16,
    right: 16,
    top: 16,
  )
  ```
  giúp người dùng vừa gõ phím vừa nhìn rõ ô đang nhập mà không bị che khuất hay phát sinh tràn đáy màn hình.

### 4.6. Tuân Thủ Vùng An Toàn Hệ Thống (SafeArea & System Insets)
* **Tránh tai thỏ và thanh cử chỉ**: Mọi màn hình chính phải được bọc trong `SafeArea` (hoặc tính toán phần bù `MediaQuery.of(context).padding.top` và `bottom`) để nội dung không bị chạm đỉnh loa thoại, tai thỏ (notch), camera đục lỗ (punch hole), Dynamic Island hoặc thanh vuốt cử chỉ cạnh dưới của Android/iOS.
* **Nút bấm hành động nổi (FAB / Bottom Action Bar)**: Phải duy trì khoảng cách đệm an toàn với thanh điều hướng cử chỉ tối thiểu `16dp` - `24dp` sau khi đã cộng `padding.bottom` của hệ thống.

### 4.7. Chuẩn Mực Cấu Trúc Material Widget Cho Thành Phần Lồng Nhau
* Mọi thành phần tương tác dạng danh sách (`ListTile`, `SwitchListTile`, `CheckboxListTile`) khi được đặt bên trong các thẻ trang trí tùy biến (`Container`, `DecoratedBox`) bắt buộc phải được bọc bên trong widget `Material` với `color: Colors.transparent` để duy trì hiệu ứng gợn sóng (InkWell ripple) chuẩn Material 3 và ngăn ngừa lỗi kiểm tra kiểu nội bộ của Flutter.

