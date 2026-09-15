# QUY CHUẨN MÃ HÓA & KÝ TỰ XUỐNG DÒNG (ENCODING STANDARD - MEDITWIN)

> [!NOTE]
> Tài liệu này quy định các tiêu chuẩn bắt buộc về mã hóa ký tự (encoding) và ký tự xuống dòng (line endings) áp dụng cho toàn bộ dự án MediTwin. Tất cả thành viên trong nhóm phát triển bắt buộc phải tuân thủ nghiêm ngặt các quy định này.

---

## 1. Nguyên Tắc Cốt Lõi

1. **100% UTF-8 Không BOM**: Toàn bộ các tệp văn bản trong dự án (bao gồm `.dart`, `.json`, `.arb`, `.yaml`, `.md`, `.txt`, `.html`, `.js`, `.ts`, `.css`, `.py`, `.sql`) bắt buộc phải được lưu trữ dưới định dạng mã hóa **UTF-8 tiêu chuẩn không có BOM** (UTF-8 without BOM).
2. **Ký tự xuống dòng LF**: Tất cả các tệp văn bản phải sử dụng ký tự xuống dòng **LF (`\n`)** thay vì CRLF (`\r\n`).
3. **Không Commit Lỗi Encoding**: Nghiêm cấm commit các đoạn mã hoặc tài nguyên chứa chuỗi ký tự bị hỏng mã hóa (Mojibake).

---

## 2. Ví Dụ Về Encoding (Đúng vs Sai)

### Tiếng Việt hiển thị
* **ĐÚNG (UTF-8)**: 
  * `Bảng tin`
  * `Bác sĩ`
  * `Tin nhắn`
  * `Bài viết của tôi`
* **SAI (Mojibake)**: 
  * `Báº£ng tin`
  * `BÃ¡c sÄ©`
  * `Tin nháº¯n`
  * `BÃ i viáº¿t cá»§a tÃ´i`

---

## 3. Các Công Cụ Tự Động Hóa Bảo Vệ Dự Án

Dự án đã tích hợp các công cụ tự động để phát hiện và ngăn chặn lỗi encoding:

1. **Cấu hình Editor**:
   * Tệp `.editorconfig` cấu hình mặc định UTF-8 và LF cho mọi Editor / IDE.
   * Tệp `.vscode/settings.json` đảm bảo VS Code luôn tự động lưu dưới dạng UTF-8 và LF.
   * Tệp `.gitattributes` cấu hình Git tự động chuẩn hóa và giữ nguyên dòng LF khi checkout/commit.
2. **Git Pre-commit Hook**:
   * Khi thực hiện lệnh `git commit`, hệ thống tự động chạy script `dart run scripts/check_encoding.dart`.
   * Nếu phát hiện lỗi encoding hoặc chuỗi Mojibake, commit sẽ bị **chặn ngay lập tức**.
3. **CI/CD Pipeline (GitHub Actions)**:
   * Mỗi khi có Push hoặc Pull Request lên các nhánh chính (`main`, `user-ui`, `admin-doctor-ui`, `backend`), quy trình CI tự động quét kiểm tra toàn bộ tệp tin để đảm bảo không có lỗi encoding lọt vào repository chung.

---

## 4. Hướng Dẫn Tự Động Sửa Lỗi Encoding

Nếu bạn vô tình gặp lỗi encoding hoặc bị chặn commit do phát hiện Mojibake:

1. **Tự động sửa toàn bộ dự án**:
   Chạy lệnh sau tại thư mục gốc của dự án:
   ```bash
   dart run scripts/fix_encoding.dart
   ```
   Script này sẽ tự động tìm kiếm, khôi phục các chuỗi Mojibake về đúng tiếng Việt UTF-8 và chuẩn hóa dòng về LF.
2. **Kiểm tra lại trạng thái**:
   Sau khi sửa, kiểm tra lại bằng lệnh:
   ```bash
   dart run scripts/check_encoding.dart
   ```

---

## 5. Danh Sách Kiểm Tra Trước Khi Commit (Pre-Commit Checklist)

Trước khi thực hiện commit, lập trình viên cần tự đối soát:
- [ ] Trình soạn thảo (VS Code, Android Studio) đã bật chế độ lưu tệp UTF-8 và LF.
- [ ] Không có chuỗi giao diện nào bị lỗi font hoặc Mojibake dạng `BÃ¡c sÄ©`.
- [ ] Đã chạy lệnh `dart run scripts/check_encoding.dart` và nhận kết quả thành công (`[SUCCESS]`).
