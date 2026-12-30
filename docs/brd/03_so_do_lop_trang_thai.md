# 3.6–3.7. Sơ đồ lớp và trạng thái

[← Mục lục](README.md)

## 3.6. Sơ đồ lớp

Lớp được xếp theo ba loại phân tích: boundary (màn hình, router), control (dịch vụ, repository), entity (bảng dữ liệu).

### 3.6.1. Thuốc và lịch uống (phía app)

![Lớp thuốc và lịch](../hinh/brd/06_lop_thuoc_lich.png)

**Hình 6.1.** Trên điện thoại, mọi màn hình thuốc đi qua `LocalMedicineRepository`; thay đổi vào `MUTATION_QUEUE` để `MobileSyncService` đẩy đi.

### 3.6.2. Đồng bộ và thông báo (phía máy chủ)

![Lớp đồng bộ và thông báo](../hinh/brd/06_lop_dong_bo_thong_bao.png)

**Hình 6.2.** `sync.service` áp dụng từng thay đổi, ghi change feed hoặc xung đột. Các job của worker chỉ ghi vào outbox; `outbox_consumer` mới gửi FCM.

### 3.6.3. Cộng đồng và trợ lý AI

![Lớp cộng đồng và AI](../hinh/brd/06_lop_cong_dong_ai.png)

**Hình 6.3.** Trợ lý AI dùng Gemini để hiểu câu hỏi và soạn trả lời dựa trên dữ liệu thuốc tra được.

### 3.6.4. Lớp thực thể

![Lớp thực thể](../hinh/brd/06_lop_thuc_the.png)

**Hình 6.4.** Quan hệ và bội số giữa các thực thể chính. Chi tiết cột ở [chương 5](05_mo_hinh_du_lieu.md).

## 3.7. Sơ đồ trạng thái

### 3.7.1. Cữ uống

![Trạng thái cữ uống](../hinh/brd/07_tt_cu_uong.png)

**Hình 7.1.** `taken`, `taken_late`, `skipped`, `missed` là kết thúc. Cữ bị hủy do sửa lịch có thể được khôi phục khi lịch khớp lại. Quên xác nhận thì cữ giữ `missed`; người dùng chỉ chỉnh tồn kho.

### 3.7.2. Lịch uống

![Trạng thái lịch](../hinh/brd/07_tt_lich.png)

**Hình 7.2.** Không có nút tạm ngưng riêng: bỏ hết giờ nhắc thì lịch thành `paused`.

### 3.7.3. Thay đổi chờ đồng bộ

![Trạng thái đồng bộ](../hinh/brd/07_tt_dong_bo.png)

**Hình 7.3.** `conflict` được lưu trên máy chủ; app chưa có màn hình giải quyết.

### 3.7.4. Xác minh bác sĩ

![Trạng thái xác minh](../hinh/brd/07_tt_xac_minh_bac_si.png)

**Hình 7.4.** Máy chủ trả `verified`; app bác sĩ ánh xạ thành trạng thái `approved` của giao diện.

### 3.7.5. Hội thoại tư vấn

![Trạng thái hội thoại](../hinh/brd/07_tt_hoi_thoai.png)

**Hình 7.5.** Hội thoại do bác sĩ mở cần bệnh nhân chấp nhận.

### 3.7.6. Lời mời gia đình

![Trạng thái lời mời](../hinh/brd/07_tt_loi_moi.png)

**Hình 7.6.** Lời mời hết hạn sau 7 ngày.
