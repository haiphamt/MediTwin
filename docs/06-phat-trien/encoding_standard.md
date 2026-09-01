# Tiêu chuẩn Encoding & Line Ending của Dự án (Encoding Standard)

> [!NOTE]
> Tài liệu này quy định các tiêu chuẩn về mã hóa ký tự (encoding) và ký tự xuống dòng (line endings) áp dụng cho toàn bộ dự án MediTwin. Tất cả thành viên trong nhóm phát triển bắt buộc phải tuân thủ các quy định này.

---

## 1. Nguyên tắc cốt lõi

1. **100% UTF-8**: Toàn bộ các tệp văn bản trong dự án (bao gồm `.dart`, `.json`, `.arb`, `.yaml`, `.md`, `.txt`, `.html`, `.js`, `.ts`, `.css`, v.v.) phải được lưu trữ dưới định dạng mã hóa **UTF-8 (không có BOM)**.
2. **Ký tự xuống dòng LF**: Tất cả các tệp văn bản phải sử dụng ký tự xuống dòng **LF (`\n`)** thay vì CRLF (`\r\n`).
3. **Không commit lỗi encoding**: Nghiêm cấm commit các đoạn mã hoặc tài nguyên chứa chuỗi ký tự bị hỏng mã hóa (Mojibake).

---

## 2. Ví dụ về Encoding (Đúng vs Sai)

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

## 3. Các công cụ tự động hóa bảo vệ dự án

Dự án đã tích hợp các công cụ tự động để phát hiện và ngăn chặn lỗi encoding:

1. **Cấu hình Editor**:
   * Tệp `.editorconfig` cấu hình mặc định UTF-8 và LF cho mọi Editor/IDE hỗ trợ.
   * Tệp `.vscode/settings.json` đảm bảo VS Code luôn tự động lưu dưới dạng UTF-8 và LF.
   * Tệp `.gitattributes` cấu hình Git tự động chuyển đổi và giữ nguyên dòng LF khi checkout/commit.

2. **Git Pre-commit Hook**:
   * Khi bạn thực hiện lệnh `git commit`, hệ thống sẽ tự động chạy script `dart run scripts/check_encoding.dart`.
   * Nếu phát hiện lỗi encoding hoặc Mojibake, commit sẽ bị **chặn**.

3. **CI/CD Pipeline**:
   * Mỗi khi có Push hoặc Pull Request lên các nhánh chính (`main`, `master`, `develop`), quy trình GitHub Actions sẽ tự động chạy kiểm tra để đảm bảo không có lỗi encoding nào lọt vào nhánh chung.

---

## 4. Hướng dẫn sửa lỗi encoding

Nếu bạn vô tình gặp lỗi encoding hoặc bị chặn commit do phát hiện Mojibake:

1. **Tự động sửa toàn bộ dự án**:
   Chạy lệnh sau tại thư mục gốc của dự án:
   ```bash
   dart run scripts/fix_encoding.dart
   ```
   Script này sẽ tự động tìm kiếm, khôi phục các chuỗi Mojibake về đúng tiếng Việt UTF-8 và chuẩn hóa dòng về LF.

2. **Kiểm tra trạng thái**:
   Sau khi sửa, bạn có thể kiểm tra lại thủ công bằng lệnh:
   ```bash
   dart run scripts/check_encoding.dart
   ```

---

## 5. Checklist trước khi Commit (Pre-commit Checklist)

Trước khi thực hiện commit, lập trình viên cần tự kiểm tra:
- [ ] Trình chỉnh sửa (VS Code, Android Studio) đã bật chế độ lưu tệp dưới dạng UTF-8 và LF.
- [ ] Không có chuỗi hiển thị nào bị lỗi font hoặc Mojibake dạng `BÃ¡c sÄ©` trên UI.
- [ ] Đã chạy thử lệnh `dart run scripts/check_encoding.dart` và nhận được kết quả thành công (`[SUCCESS]`).
