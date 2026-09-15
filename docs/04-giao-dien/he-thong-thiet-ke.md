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

## 4. Quy Tắc Bố Cục Co Giãn (Responsive Design Rules)

Tuân thủ nghiêm ngặt **Chính sách Không tràn Giao diện (Zero Overflow Policy)** của dự án:

1. **Không Tràn Màn Hình**: Không bất kỳ màn hình, widget, dialog hay bottom sheet nào được phép phát sinh lỗi tràn `RenderFlex overflow` (theo cả chiều ngang lẫn chiều dọc).
2. **Bọc Chữ Trong Hàng Ngang (Rows)**: Mọi widget hiển thị văn bản động bên trong `Row` bắt buộc phải được bọc trong `Expanded` hoặc `Flexible`, xử lý cắt chuỗi bằng `maxLines` và `overflow: TextOverflow.ellipsis`.
3. **Cuộn Cho Mọi Hộp Thoại Chứa Input**: Tất cả Dialog, Bottom Sheet và Modal chứa form nhập liệu (`TextField`) phải được bọc trong `SingleChildScrollView` để xử lý mượt mà khi bàn phím ảo xuất hiện.
4. **Hỗ Trợ Co Giãn Chữ (Text Scaling)**: Mọi giao diện phải hiển thị hoàn hảo dưới các tỷ lệ chữ `1.0x`, `1.4x`, `1.8x` và **`2.0x`** (chế độ chữ lớn cho người cao tuổi) trên mọi kích thước màn hình từ **320dp** đến máy tính bảng.
5. **Vùng An Toàn (SafeArea)**: Tôn trọng vùng `SafeArea` (notch, tai thỏ, thanh điều hướng cử chỉ) trên toàn bộ các màn hình.
