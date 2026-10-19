# Quét ảnh đơn thuốc và kiểm tra kết quả

Nút **Quét tài liệu / OCR** trong **Thêm đơn thuốc mới** chọn ảnh thật và gọi Gemini qua backend, thay cho kết quả cố định. Hỗ trợ PNG, JPEG và WebP, tối đa 10 MB.

## Chuẩn bị

1. Cài dependency backend trong `backend/requirements.txt`, chuẩn bị tài khoản đăng nhập theo `backend/app/modules/auth/README.md`.
2. Điền khóa hợp lệ vào `GEMINI_API_KEY` trong `backend/.env`. Không đưa khóa vào Flutter, Git hoặc ảnh chụp màn hình. Backend dùng `GEMINI_MODEL` theo cấu hình chung.
3. Chạy backend và giao diện bệnh nhân. Khi dùng `run_forum.py`, backend ở cổng `8011`, bệnh nhân ở `8091`; nếu thay cấu hình phải build Flutter với `--dart-define=MEDITWIN_API_URL=<địa-chỉ-backend>` tương ứng.
4. Sau khi cập nhật mã Flutter cần chạy lại/build bản web để thấy nút mới. Nếu đã dùng bản web tĩnh cũ, chỉ refresh trình duyệt sẽ không cập nhật mã nguồn.

## Sử dụng

- Nếu giao diện đã có mục **Sức khỏe / Gia đình**, vào đó và chọn **Thêm đơn thuốc**.
- Với bản đang chỉ mở cổng cộng đồng, đăng nhập bệnh nhân trước, sau đó mở `http://localhost:8091/#/add-prescription`. Commit này đăng ký cả `/add-prescription` và `/add-medicine`; không thay toàn bộ điều hướng ứng dụng.
- Chọn **Quét tài liệu / OCR** rồi chọn ảnh toa thuốc. Chờ màn hình **Kiểm tra kết quả OCR**.
- Đối chiếu tên thuốc, hàm lượng, hướng dẫn dùng, ngày và bác sĩ với ảnh gốc. Bấm **Hủy** để giữ nguyên biểu mẫu đang nhập hoặc **Xác nhận và điền** để thay biểu mẫu bằng kết quả nhận dạng.
- Bấm biểu tượng bút chì cạnh thuốc đã nhận dạng để chỉnh tên, hướng dẫn, số lượng và đơn vị.
- Thông tin không có hoặc không đọc rõ được để trống; không suy ra số viên từ hàm lượng/tần suất và không tự tạo lịch uống. Không đọc được tên thuốc thì không cho xác nhận điền.

Ảnh được gửi tới Gemini để nhận dạng. Endpoint yêu cầu Bearer token, không tự lưu ảnh, không ghi lịch sử hỏi đáp và không ghi đơn thuốc. Bước điền chưa lưu đơn; màn hình hiện vẫn dùng repository tủ thuốc trong bộ nhớ. Việc lưu bền vững và đồng bộ tài khoản là phần riêng.

Ảnh toa tổng hợp có thể dùng để thử nhận dạng; nội dung nhận dạng không phải chỉ định điều trị. Không dùng kết quả OCR làm hướng dẫn uống thuốc khi chưa đối chiếu với đơn gốc và người phụ trách điều trị.

## API và lỗi

`POST /api/v1/assistant/prescription-ocr`, dùng Bearer token của phiên đăng nhập.

```json
{
  "image_data": "<base64 của ảnh>",
  "image_mime_type": "image/png"
}
```

Kết quả gồm `prescription_name`, `doctor_name`, `diagnosis`, `prescribed_on`, `medications` và `warnings`. Trường thiếu là `null`; từng thuốc có `name`, `strength`, `directions`, `quantity`, `unit`.

- `401`: cần đăng nhập lại.
- `400`/`422`: kiểm tra định dạng, nội dung hoặc kích thước ảnh.
- `503`: chưa có khóa, hết hạn mức hoặc dịch vụ Gemini chưa khả dụng.
- `502`/`504`: kết quả chưa hợp lệ hoặc đọc ảnh quá thời gian chờ; thử ảnh rõ hơn hoặc thử lại.

Hủy chọn ảnh, hủy xác nhận hoặc gặp lỗi nhận dạng đều giữ nguyên nội dung đang nhập.

## Kiểm tra tự động

Từ thư mục `backend`, chạy:

```powershell
python -m pytest tests/test_prescription_ocr.py tests/test_chatbot_evidence.py -q
```

Từ `MediTwinUI`, chạy:

```powershell
flutter test test/medicine/prescription_ocr_test.dart
flutter analyze lib/features/medicine/data/prescription_ocr_repository.dart lib/features/medicine/presentation/screens/add_prescription_screen.dart
```
