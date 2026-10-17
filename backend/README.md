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
│   │       ├── intent.py       # Nhận diện intent & tên thuốc trong tủ MediTwin
│   │       ├── service.py      # Gemini, ảnh và quy tắc an toàn y tế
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

## 📌 Danh sách các API đã triển khai (Summary of Endpoints)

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
