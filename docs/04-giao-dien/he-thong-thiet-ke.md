# HỆ THỐNG THIẾT KẾ GIAO DIỆN (DESIGN SYSTEM - MEDITWIN)

Tài liệu này quy chuẩn toàn bộ bảng màu, kiểu chữ, khoảng cách và quy tắc thiết kế giao diện co giãn Responsive của hệ sinh thái **MediTwin**.

---

## 1. Bảng Màu Hệ Thống (Color Palette)

Hệ thống sử dụng bảng màu dịu mát, y khoa hiện đại với tông xanh dương chủ đạo kết hợp nền xám sáng, mang lại cảm giác an tâm và sạch sẽ.

### 1.1. Bảng màu Ứng dụng Di động (MediTwinUI & Doctor Mobile)

| Tên Màu | Mã Hex | Ý nghĩa & Vị trí Sử dụng |
| :--- | :--- | :--- |
| **Primary Blue** | `#5B8DEF` | Màu chủ đạo, nút bấm chính, thanh điều hướng, trạng thái kích hoạt. |
| **Secondary Blue** | `#99C2FF` | Màu phụ, điểm nhấn các thẻ đang chọn. |
| **Accent Blue** | `#E6F0FF` | Nền các chip phân loại, thẻ nổi bật nhẹ. |
| **Background Canvas** | `#F8FAFC` | Nền toàn bộ ứng dụng (Slate 50 mát dịu). |
| **Surface White** | `#FFFFFF` | Nền thẻ thuốc, hộp thoại Bottom Sheet, Dialog. |
| **Text Primary** | `#1E293B` | Tiêu đề màn hình, tên thuốc, văn bản chính (Slate 800). |
| **Text Secondary** | `#64748B` | Mô tả phụ, ngày giờ, nhãn hướng dẫn (Slate 500). |
| **Success Green** | `#81C784` | Trạng thái đã uống đúng giờ, thông báo thành công. |
| **Warning Orange** | `#FFB74D` | Cảnh báo uống trễ, cảnh báo sắp hết thuốc, hàng đợi đồng bộ. |
| **Danger Red** | `#EF8B8B` | Cảnh báo bỏ lỡ cữ thuốc, thuốc hết hạn sử dụng, nút xóa. |
| **Border Gray** | `#E2E8F0` | Đường viền ngăn cách thẻ và phân vùng (Slate 200). |

---

### 1.2. Bảng màu Trang Quản trị Web (Admin Web)
* **Primary Admin Blue**: `#00418f` (hoặc `#0058bc` cho mục đang chọn).
* **Secondary Blue**: `#0070eb` cho nút hành động phụ.
* **Surface Containers**: `#eff4ff` đến `#d3e4fe` tạo khối phân cấp thông tin trực quan.

---

## 2. Quy Chuẩn Kiểu Chữ (Typography)

Sử dụng bộ font không chân hiện đại (**Inter** / **Roboto** cho Mobile, **Manrope** cho Admin Web) đảm bảo độ tương phản cao và dễ đọc cho người lớn tuổi.

* **Tiêu đề lớn (Display Large)**: Size 24sp - 32sp, Bold, màu Slate 800 (Dùng cho tiêu đề màn hình chính).
* **Tiêu đề phân mục (Headline Medium)**: Size 20sp, Semi-bold, màu Slate 800 (Dùng cho tên khối nội dung).
* **Tiêu đề thẻ (Headline Small)**: Size 18sp, Bold, màu Slate 800 (Dùng cho tên thuốc trên thẻ).
* **Văn bản chính (Body Large)**: Size 16sp, Regular, màu Slate 800 (Dùng cho nội dung bài viết, hướng dẫn).
* **Văn bản phụ (Body Medium)**: Size 14sp, Regular, màu Slate 500 (Dùng cho mô tả, liều lượng).
* **Nhãn ghi chú (Label Small)**: Size 12sp - 13sp, Medium, màu Slate 500 (Dùng cho nhãn ngày tháng, giờ cữ).
* **Chữ nút bấm (Label Large)**: Size 16sp, Semi-bold, màu Trắng hoặc Slate 800.

---

## 3. Khoảng Cách, Bo Góc & Vùng Chạm

### 3.1. Quy chuẩn Khoảng cách (Spacing Grid)
* **Khoảng cách lề màn hình**: `16dp` đến `24dp`.
* **Khoảng cách giữa các thẻ**: `12dp` đến `16dp`.
* **Khoảng cách trong thẻ (Padding)**: `16dp`.

### 3.2. Quy chuẩn Bo góc (Border Radius)
* **Thẻ và Hộp thoại (Cards & Bottom Sheets)**: `16dp` đến `20dp`.
* **Nút bấm (Buttons)**: `12dp` đến `16dp`.
* **Chip và Tag trạng thái**: `8dp` đến `12dp`.

### 3.3. Quy chuẩn Vùng chạm (Touch Target)
* Mọi nút bấm tương tác (bộ tăng giảm số lượng tồn kho `[-] [+]`, nút xác nhận uống, nút gọi điện) có kích thước vùng chạm tối thiểu **48dp x 48dp** tuân thủ chuẩn WCAG 2.1 AAA.

---

## 4. Quy Tắc Thiết Kế Co Giãn Responsive

1. **Chính sách Không Tràn Màn Hình (Zero Overflow Policy)**:
   - 100% văn bản trong các hàng `Row` phải được bọc trong `Expanded` hoặc `Flexible` kèm thuộc tính `overflow: TextOverflow.ellipsis`.
   - Các màn hình chứa biểu mẫu hoặc danh sách động phải bọc trong `SingleChildScrollView` hoặc `ListView` để chống tràn khi bàn phím ảo xuất hiện.
2. **Khả năng co giãn kích thước thiết bị**:
   - Giao diện phải hiển thị cân đối từ màn hình nhỏ nhất **320dp** (điện thoại giá rẻ) đến **1440dp** (máy tính bảng và màn hình máy tính).
