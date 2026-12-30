# MediTwin Backend

API FastAPI dùng chung cho ứng dụng bệnh nhân, ứng dụng bác sĩ và trang quản trị. Phần còn thiếu của từng phân hệ nằm trong [PROJECT_STATUS.md](../PROJECT_STATUS.md).

## Chạy local

Tạo database, khóa đăng nhập và tài khoản admin theo [hướng dẫn chạy cộng đồng](../docs/06-quy-trinh/chay-thu-cong-dong.md). Sau đó, từ thư mục gốc repo:

```powershell
./backend/.venv/Scripts/python -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 8000
```

Swagger ở `http://127.0.0.1:8000/docs`. Để chạy kèm ứng dụng bệnh nhân, dùng `python run_meditwin.py -d chrome`.

Nhắc thuốc và thông báo đẩy cần một tiến trình worker riêng, chạy từ `backend`:

```powershell
./.venv/Scripts/python -m app.workers.run_notifications
```

Thêm `--once` để chạy một vòng rồi thoát. Cấu hình Firebase nằm trong [hướng dẫn push](../docs/08-trien-khai-push-team.md), phân quyền database cho worker nằm trong [database/OPERATIONS.md](../database/OPERATIONS.md).

## Các nhóm API

Danh sách đầy đủ và cấu trúc dữ liệu xem trong Swagger.

| Nhóm | Đường dẫn | Chức năng |
|---|---|---|
| Tài khoản | `/api/v1/auth` | Đăng ký, đăng nhập, làm mới và thu hồi phiên, mở hồ sơ cá nhân |
| Đồng bộ | `/api/v1/sync` | Đẩy/kéo dữ liệu thuốc cá nhân |
| Uống thuốc | `/api/v1/medications` | Cữ hôm nay, streak và tuân thủ |
| Sức khỏe | `/api/v1/health` | Hồ sơ cá nhân, tiêm chủng, xét nghiệm |
| Gia đình | `/api/v1/family` | Nhóm, lời mời, thành viên, tủ thuốc chung |
| Thông báo | `/api/v1/devices`, `/api/v1/notifications` | Đăng ký thiết bị nhận push, gửi thử, tùy chọn nhắc |
| Cộng đồng | `/api/v1/forum`, `/api/v1/community`, `/api/v1/chat` | Diễn đàn, xác minh bác sĩ, tư vấn 1–1 qua WebSocket |
| Quản trị | `/api/v1/admin` | Chuyên mục, kiểm duyệt, duyệt bác sĩ |
| Trợ lý AI | `/api/chat`, `/api/v1/assistant/prescription-ocr` | Hỏi đáp và đọc ảnh đơn thuốc |

Các API đều yêu cầu token MediTwin, trừ đăng ký, đăng nhập, làm mới/thu hồi phiên và kiểm tra trạng thái (`/`, `/health`). Firebase chỉ dùng để gửi thông báo đẩy. Chi tiết ở [auth README](app/modules/auth/README.md).

Các API thử nghiệm cũ (`/api/v1/cabinets`, `/api/v1/schedules`...) tin ID người dùng do client gửi lên nên mặc định bị tắt. Giữ `ENABLE_LEGACY_API=false` và `COMMUNITY_ALLOW_DEV_IDENTITY=false` khi dùng thật.

WebSocket hiện chỉ hoạt động đúng với một tiến trình API; muốn chạy nhiều tiến trình cần thêm pub/sub chung.

## Trợ lý AI

| Biến trong `.env` | Ý nghĩa |
|---|---|
| `GEMINI_API_KEY` | Khóa Gemini, chỉ đặt ở backend |
| `GEMINI_MODEL` | Mặc định `gemini-3.1-flash-lite`; không tự đổi model khi lỗi |
| `DRUGDB_URL` | Kho DrugDB, nguồn tra cứu đầu tiên |
| `DRUG_DATABASE_URL` | Drug DB của MediTwin; dùng tài khoản chỉ đọc kế thừa `meditwin_drug_reader` |
| `DRUG_RELEASE_ID` | Ghim một bản phát hành của Drug DB; để trống thì lấy bản mới nhất đã duyệt |
| `GEMINI_WEB_SEARCH_ENABLED` | Cho phép tìm trên web khi database thiếu thông tin |
| `GEMINI_AI_FALLBACK_ENABLED` | Cho phép Gemini tự trả lời khi các nguồn trên đều thiếu |

Câu hỏi về thuốc được tra theo thứ tự:

1. DrugDB.
2. Bản phát hành đã duyệt trong Drug DB, rồi tới ghi chú nội bộ của phòng khám.
3. Trang `moh.gov.vn` và `dav.gov.vn`, chỉ lấy đoạn khớp với tài liệu gốc.
4. Gemini tự trả lời, có ghi rõ là chưa được kiểm chứng.

Các giới hạn cần biết:

- Truy vấn web chỉ gồm tên thuốc và chủ đề, không gửi ảnh, câu hỏi gốc hay đơn thuốc.
- Ảnh JPEG, PNG hoặc WebP, tối đa 10 MB. Gemini đọc ảnh trực tiếp, không đối chiếu với database.
- Đơn thuốc chỉ được dùng khi người dùng chủ động chia sẻ và chưa thu hồi. Tồn kho và hạn dùng lấy từ tủ thuốc của chính tài khoản đang đăng nhập.
- Câu trả lời kèm `sources` và `retrieval_status` để giao diện hiển thị nguồn và mức độ đầy đủ.

Tham khảo: [thuốc và câu hỏi được hỗ trợ](../docs/chatbot-drugdb-thuoc-va-cau-hoi.md), [kết quả kiểm chứng](../docs/chatbot-upgrade-validation.md), [quét đơn thuốc](../docs/06-quy-trinh/quet-don-thuoc-ocr.md), [nhập dữ liệu thuốc](../database/README.md).

## Cấu trúc mã nguồn

```text
backend/
├── app/
│   ├── core/        # Cấu hình, kết nối database, quyền theo phiên, FCM
│   ├── modules/     # auth, cabinet, chatbot, community, health, identity,
│   │                # inventory, medication, notification, sharing, sync
│   ├── workers/     # Sinh lịch, nhắc thuốc, gửi thông báo
│   └── main.py      # Khai báo các router
├── scripts/         # Tạo khóa mã hóa cho push
└── tests/
```

Schema PostgreSQL do `database/` quản lý, xem [database README](../database/README.md).

## Kiểm thử

Từ thư mục `backend`:

```powershell
./.venv/Scripts/python -m pytest tests -q
```

Test dùng SQLite tạm và không gửi thông báo thật. Bài kiểm tra worker trên PostgreSQL chạy riêng theo [database/OPERATIONS.md](../database/OPERATIONS.md).
