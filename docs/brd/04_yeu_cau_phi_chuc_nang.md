# 4. Yêu cầu phi chức năng

[← Mục lục](README.md)

Cột *Hiện trạng* ghi điều đọc được trong mã. *Mục tiêu* là yêu cầu chưa được đo hoặc chưa cài đặt.

## 4.1. Bảo mật và riêng tư

| Mã | Yêu cầu | Hiện trạng |
|---|---|---|
| NFR-01 | Mật khẩu không lưu rõ, chống dò mật khẩu | scrypt; khóa 15 phút sau 5 lần sai |
| NFR-02 | Phiên ngắn hạn, thu hồi được | JWT 15 phút, refresh xoay vòng, phát hiện dùng lại |
| NFR-03 | Người dùng chỉ đọc được dữ liệu của mình hoặc được chia sẻ | Kiểm tra quyền ở máy chủ và Row Level Security trong PostgreSQL |
| NFR-04 | Thông báo không lộ tên thuốc | Nội dung chung; token đẩy được mã hóa khi lưu |
| NFR-05 | Giới hạn tệp tải lên | Minh chứng 5 MB, ảnh chat AI 10 MB (JPEG, PNG, WebP) |
| NFR-06 | Chỉ nhận yêu cầu từ nguồn tin cậy | **Chưa đạt:** CORS đang là `*` |
| NFR-07 | API cũ (tin danh tính do client gửi) phải tắt | `ENABLE_LEGACY_API` mặc định tắt |
| NFR-08 | Người dùng đồng ý trước khi AI đọc dữ liệu sức khỏe | **Một phần:** có lựa chọn chia sẻ tủ thuốc; phiên 24 giờ chưa được thực thi |

## 4.2. Hiệu năng và sẵn sàng

| Mã | Yêu cầu | Hiện trạng |
|---|---|---|
| NFR-10 | Nhắc thuốc hoạt động khi mất mạng | Thông báo cục bộ, không cần máy chủ |
| NFR-11 | Thao tác thuốc dùng được khi mất mạng | SQLite và hàng đợi đồng bộ (bản điện thoại) |
| NFR-12 | API thường phản hồi dưới 1 giây (p95) | Mục tiêu, chưa đo |
| NFR-13 | Yêu cầu AI có giới hạn thời gian | Chat hết hạn sau 60 giây |
| NFR-14 | Thông báo đẩy không mất và không lặp | Outbox, khóa chống trùng, thử lại tối đa 5 lần |
| NFR-15 | Dữ liệu thuốc tra lại được nhanh | Cache Drug DB 24 giờ |

## 4.3. Mở rộng và bảo trì

- Backend chia module theo miền; API và worker tách tiến trình.
- Lược đồ CSDL quản lý bằng migration (Alembic cho PostgreSQL, file SQL đánh số cho SQLite; bản trong assets của app phải giống bản trong `database/`).
- Có kiểm thử trong `backend/tests`, `database/tests` và CI `.github/workflows/database.yml`.
- **Mục tiêu:** khóa advisory hiện chỉ cho một worker chạy; khi tải lớn cần chia hàng đợi.

## 4.4. Giao diện và trải nghiệm

- Đa ngôn ngữ Việt, Anh (`MediTwinUI/lib/l10n`).
- Chỉnh được cỡ chữ, phù hợp người lớn tuổi.
- Xác nhận uống ngay từ nút trên thông báo.
- Nhập câu hỏi cho trợ lý AI bằng giọng nói.
- **Mục tiêu:** chế độ tối; màn hình giải quyết xung đột đồng bộ; khôi phục mật khẩu.

## 4.5. Xử lý lỗi

| Tình huống | Cách xử lý |
|---|---|
| Sai thông tin đăng nhập / bị khóa | 401 / 429 kèm thông báo |
| Email đã tồn tại, cữ đã xác nhận | 409 |
| Không đủ tồn kho, dữ liệu không hợp lệ | 422, không ghi gì |
| Mất mạng | Ghi cục bộ, gửi lại sau |
| Xung đột phiên bản | Ghi `sync.conflicts`, không ghi đè |
| Gửi đẩy thất bại | Thử lại với giãn cách tăng dần, giữ lỗi cuối |
| Nội dung báo cáo đã bị sửa khi đang duyệt | Yêu cầu tải lại |
