# 💊 MediTwin Backend - Dịch vụ Tủ Thuốc Gia Đình (Family Medicine Cabinet API)

Phân hệ cộng đồng dùng tài khoản thật, JWT, refresh luân chuyển và thu hồi phiên.
Forum, bình luận, báo cáo, kiểm duyệt, chuyên mục, hồ sơ chứng chỉ bác sĩ và tư vấn
1–1 đều lưu database. Trang quản trị đọc số liệu và báo cáo từ API. Không có dữ
liệu mẫu được tạo khi khởi động. Xem [hướng dẫn cộng đồng](../docs/06-quy-trinh/chay-thu-cong-dong.md)
để tạo database rỗng, cấp tài khoản admin và chạy ba giao diện bằng `run_forum.py`.

`COMMUNITY_ALLOW_DEV_IDENTITY` phải giữ **false** trong luồng sử dụng thật.
PostgreSQL dùng migration `system_0003` đến `system_0005`, có RLS, audit và role
auth riêng; xem [cấu hình xác thực](app/modules/auth/README.md). WebSocket hiện dùng
một API process; nhiều worker cần fan-out chung. Thẻ chia sẻ hiện hỗ trợ đơn thuốc
thật có kiểm tra quyền sở hữu; dữ liệu xét nghiệm chưa có nguồn server tương ứng.

Kiểm thử phân hệ từ `backend`:
`python -m pytest tests/test_auth.py tests/test_forum_product.py tests/test_community.py tests/test_community_realtime.py -q`.

Dịch vụ Backend được phát triển bằng **Python FastAPI**, đáp ứng đầy đủ và chính xác các nghiệp vụ cho phần **Tủ thuốc gia đình (MediTwinUI)** và chuẩn Cơ sở dữ liệu (`AdminDoctorUI/CSDL.md`).
> **Audit lịch sử 15/10/2026 (trước tích hợp):** bảng API cabinet bên dưới là thiết kế/prototype, mặc định
> không mount. API runtime chính là Firebase session, devices/notification và sync
> cá nhân; xem [contract hiện hành](../docs/05-kien-truc/dac-ta-api.md). Chatbot đã gọi
> được qua HTTP nhưng chưa có auth/scope user/consent 24h hoàn chỉnh.
> Hướng dẫn kiểm thử cũ `tests/run_tests.py` không đại diện cho suite hiện tại;
> dùng pytest với SQLite tách `.env` theo [audit](../reports/system-audit-2026-10-15.md).

> Luồng Android hiện dùng Firebase JWT và `/api/v1/sync/*` cho tủ cá nhân.
> Xem [hướng dẫn triển khai push cho team](../docs/08-trien-khai-push-team.md).
> Các REST cabinet prototype mô tả phía dưới mặc định bị tắt (`ENABLE_LEGACY_API=false`).

Dịch vụ Backend được phát triển bằng **Python FastAPI**, đang hoàn thiện luồng thuốc cá nhân và nền tảng cho các phân hệ khác. Bảng runtime phía trên xác định phần đã tích hợp; gia đình còn thiếu API/UI thật.

---

## 📁 Cấu trúc Thư mục Code Backend

```text
backend/
├── app/
│   ├── core/
│   │   ├── config.py           # Cấu hình dự án & Settings
│   │   └── database.py         # Kết nối CSDL SQLAlchemy
│   ├── modules/
│   │   ├── cabinet/            # MODULE TỦ THUỐC GIA ĐÌNH
│   │       ├── models.py       # SQLAlchemy Models (Cabinet, Item, Transaction)
│   │       ├── schemas.py      # Pydantic Schemas (Input/Output DTOs)
│   │       ├── repository.py   # Tầng truy xuất dữ liệu CSDL
│   │       ├── service.py      # Logic nghiệp vụ lõi (Auto Deduct, Stepper, OCR Import, Alerts)
│   │       └── router.py       # REST Endpoints Swagger
│   │   └── chatbot/            # TRỢ LÝ AI TÍCH HỢP
│   │       ├── repository.py   # Chỉ đọc Drug DB đã duyệt phát hành
│   │       ├── sources.py      # Chính sách nguồn và hồ sơ duyệt
│   │       ├── service.py      # Bóc tách yêu cầu/ảnh, database → web có bằng chứng
│   │       ├── schemas.py      # Contract POST /api/chat
│   │       └── router.py       # Chatbot endpoints
│   └── main.py                 # Entry point khởi chạy FastAPI
├── tests/
│   ├── test_cabinet.py         # Pytest suite
│   └── run_tests.py            # Script chạy unittest tự động
└── requirements.txt            # Thư viện phụ thuộc
```

---

## 🚀 Hướng dẫn Khởi chạy & Kiểm thử Swagger UI

### 1. Cài đặt thư viện phụ thuộc:
```bash
backend/.venv/Scripts/python.exe -m ensurepip --upgrade
backend/.venv/Scripts/python.exe -m pip install -r backend/requirements.txt
```

Hai lệnh trên được chạy từ thư mục gốc `MediTwin` trên Windows PowerShell.

### 2. Khởi chạy Server FastAPI từ thư mục gốc `MediTwin`:
```bash
python -m uvicorn app.main:app --app-dir backend --reload --port 8000
```

Hoặc khởi chạy đồng thời backend và Flutter UI:

```bash
python run_meditwin.py
```

### 3. Kiểm thử tương tác qua Swagger UI (Trực quan trên trình duyệt):
Sau khi chạy uvicorn, mở trình duyệt bất kỳ và truy cập:
👉 **`http://127.0.0.1:8000/docs`**

Tại đây, bạn có thể bấm vào từng API -> Bấm nút **"Try it out"** -> Nhập dữ liệu và bấm **"Execute"** để kiểm thử dữ liệu thực tế!

### 4. Chạy kiểm thử tự động (Unit Tests):
```bash
python tests/run_tests.py
```

---

## 📌 Danh sách API prototype (mặc định không mount)

| Method | Endpoint | Chức năng nghiệp vụ |
| :--- | :--- | :--- |
| **POST** | `/api/v1/cabinets` | Tạo Tủ thuốc mới (Cá nhân / Gia đình) |
| **GET** | `/api/v1/cabinets` | Lấy danh sách Tủ thuốc |
| **GET** | `/api/v1/cabinets/{cabinet_id}/items` | Danh sách thuốc trong tủ (Hỗ trợ filter `type`, `search`) |
| **POST** | `/api/v1/cabinets/{cabinet_id}/items` | Thêm thuốc mới vào tủ (Prescription, OTC, Custom) |
| **GET** | `/api/v1/cabinets/items/{item_id}` | Xem chi tiết thông tin thuốc |
| **PUT** | `/api/v1/cabinets/items/{item_id}` | Cập nhật chi tiết thuốc |
| **DELETE** | `/api/v1/cabinets/items/{item_id}` | Xóa thuốc khỏi tủ (Soft delete) |
| **PATCH** | `/api/v1/cabinets/items/{item_id}/quantity` | Tăng/giảm kho nhanh (**Stepper `[-] [+]` & Bottom Sheet `+5, +10, +20`**) |
| **POST** | `/api/v1/cabinets/items/{item_id}/auto-deduct` | **Tự động trừ tồn kho khi bấm "Đã uống thuốc"** |
| **POST** | `/api/v1/cabinets/import-prescription` | **Nạp tự động thuốc từ Đơn thuốc OCR** |
| **GET** | `/api/v1/cabinets/items/{item_id}/transactions` | Xem lịch sử tăng/giảm/trừ kho (Audit Log) |
| **GET** | `/api/v1/cabinets/{cabinet_id}/alerts` | **Cảnh báo Thuốc sắp hết hạn / Đã hết hạn / Sắp hết số lượng** |
| **POST** | `/api/chat` | Trợ lý AI sức khỏe, ảnh và ngữ cảnh đơn thuốc |
| **GET** | `/health` | Kiểm tra trạng thái backend MediTwin |

## Chatbot có bằng chứng

Giữ `GEMINI_MODEL=gemini-3.1-flash-lite`. Đổi model bằng cấu hình; ví dụ
`gemini-3.5-flash-lite` hoặc `gemini-3.8-flash` khi tài khoản có quyền sử dụng.
Không tự chuyển model khi lỗi. Cấu hình `GEMINI_API_KEY` ở backend; Flutter
không giữ khóa. `GEMINI_WEB_SEARCH_ENABLED=true` cho phép Google Search sau khi
Drug DB thiếu bằng chứng, cần dự án Google có billing/quota phù hợp.
Đặt `false` để chỉ phục vụ database và các thao tác không cần web.
Tài liệu: [model](https://ai.google.dev/gemini-api/docs/models/gemini-3.1-flash-lite),
[grounding](https://ai.google.dev/gemini-api/docs/google-search),
[giá và điều kiện](https://ai.google.dev/gemini-api/docs/pricing).

`DRUG_DATABASE_URL` phải dùng tài khoản kế thừa `meditwin_drug_reader`, khác
tài khoản migration/ETL. Áp dụng migration Drug DB `drug_0002` trước khi chạy.
`DRUG_RELEASE_ID` có thể ghim UUID một release; để trống sẽ chọn release đã xuất
bản mới nhất có hồ sơ nguồn hợp lệ. Không đọc tủ thuốc chung của người dùng.

Luồng tra cứu tìm theo tên, hoạt chất, tên gần đúng hoặc số đăng ký trong
`release.release_items`. Nhiều sản phẩm phù hợp yêu cầu xác nhận trước khi
trả lời. Release phải `published`, có checksum và manifest nguồn được duyệt
nhập/phát hành, người duyệt, thời điểm snapshot, checksum snapshot và quyền sử
dụng đã hoàn tất. Dữ liệu demo/internal chưa duyệt không được phục vụ.
Thông tin lâm sàng chỉ lấy claim đã xác minh với đoạn bằng chứng nguyên văn và
checksum tương ứng. Có tên thuốc trong database không chứng minh công dụng.

Chỉ phần thiếu được gửi Google Search qua chủ đề/tên thuốc đã bóc tách. Không
gửi ảnh, câu hỏi nguyên bản, ngữ cảnh đơn thuốc hay định danh vào truy vấn web.
Chỉ nhận HTTPS của `moh.gov.vn`, `dav.gov.vn` và tên miền con sau khi kiểm tra
đích chuyển hướng, hỗ trợ trích dẫn của Google và nội dung tài liệu gốc.
Chỉ hiển thị đoạn nguyên văn khớp tài liệu HTML hoặc PDF có lớp chữ; PDF scan,
tài liệu quá 5 MB/100 trang, nguồn không truy cập được hoặc không khớp bị bỏ qua.
Không có bằng chứng thì báo chưa đủ căn cứ. Không suy đoán tồn kho, hạn dùng
từng lô hoặc nhầm với hạn đăng ký lưu hành.

`POST /api/chat` giữ các trường cũ. Request thêm `language` (`vi`/`en`, mặc định
`vi`); response thêm `sources`, `retrieval_status`, `database_status`,
`drug_choices`, `image_reading`, `search_suggestions_html`. Các trạng thái tra
cứu là `answered`, `partial`, `insufficient_evidence`, `needs_confirmation`,
`unavailable`. Nguồn gồm `database`, `web`, `prescription`; mỗi đoạn trả lời có
chỉ số nguồn `[n]`. Bản chép ảnh hiển thị riêng để đối chiếu, không tự tạo đơn.
Ảnh tối đa 10 MB, JPEG/PNG/WebP, backend kiểm tra nội dung file thực tế.
Đơn thuốc chỉ được đọc khi người dùng chủ động chia sẻ và chưa thu hồi.

Kiểm thử từ thư mục backend:

```powershell
.\.venv\Scripts\python -m pytest -q
```

Hướng dẫn nhập DAV và điều kiện dữ liệu ở [database/README.md](../database/README.md).
Kết quả triển khai và các bước nghiệm thu còn cần môi trường thật ở
[báo cáo chatbot](../docs/chatbot-upgrade-validation.md).

## Phiên dùng chung sau tích hợp 20/10/2026

- Tài khoản MediTwin dùng JWT cho cộng đồng, OCR, sync và notification. `POST /api/v1/auth/mobile-profile` mở hồ sơ cá nhân, idempotent theo tài khoản.
- Tài khoản Firebase đã xác minh vẫn dùng được: `/api/v1/auth/firebase-session` trả thông tin hồ sơ cùng JWT/refresh token để truy cập cộng đồng và OCR. Cần cấu hình JWT_SECRET/AUTH_DATABASE_URL như luồng JWT; token không được lưu vào preferences của client.
- Chatbot lấy chủ tài khoản từ token đã xác minh; trường user_id trong request không cấp quyền truy cập tủ của người khác. Tồn kho/hạn dùng lấy từ profile/cabinet/stock_lots và ledger chuẩn.
- Các kiểm thử không được gửi FCM thật mặc định. Test PostgreSQL/FCM cần môi trường QA riêng.
