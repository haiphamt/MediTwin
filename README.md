# 🏥 Clinic AI Assistant — Chatbot Phòng Khám & Tra cứu Dược Phẩm

<p align="center">
  <img src="https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python Version" />
  <img src="https://img.shields.io/badge/FastAPI-0.115+-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI" />
  <img src="https://img.shields.io/badge/Gemini_AI-3.1_Flash-4285F4?style=for-the-badge&logo=google&logoColor=white" alt="Gemini AI" />
  <img src="https://img.shields.io/badge/SQLite_%7C_PostgreSQL-ORM-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="Database" />
  <img src="https://img.shields.io/badge/Pytest-Async-0A9EDC?style=for-the-badge&logo=pytest&logoColor=white" alt="Pytest" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License" />
</p>

---

## 📖 Giới thiệu (Overview)

**Clinic AI Assistant** là giải pháp trợ lý ảo y tế và tra cứu dược phẩm thông minh dành cho phòng khám và người bệnh. Hệ thống kết hợp giữa **dữ liệu kho dược phẩm nội bộ (Ground Truth Database)** và **trí tuệ nhân tạo thế hệ mới (Google Gemini Multimodal AI)**, mang lại khả năng tư vấn y tế chuẩn mực, an toàn và cá nhân hóa.

### 🌟 Điểm nổi bật
- 🎯 **Chính xác & Minh bạch**: Tra cứu hạn sử dụng, số lô, tồn kho thực tế từ cơ sở dữ liệu phòng khám — **không để AI bịa thông tin thuốc**.
- 🩺 **Tư vấn Đa phương thức (Multimodal)**: Nhận diện và phân tích câu hỏi qua văn bản, giọng nói (Voice-to-Text), hình ảnh toa thuốc / vỉ thuốc (Gemini Vision AI).
- 📋 **Quản lý Context Đơn thuốc**: Cá nhân hóa theo đơn thuốc của bệnh nhân, hỗ trợ kiểm tra tuân thủ điều trị và thu hồi quyền dữ liệu ngay lập tức.
- 🛡️ **An toàn Y tế Chuẩn mực**: Tích hợp bộ lọc phân luồng cấp cứu 115, tuyên bố miễn trừ trách nhiệm y khoa và kiểm soát nghiêm ngặt ranh giới tư vấn.

---

## 🏗️ Kiến trúc Hệ thống (System Architecture)

```mermaid
flowchart TD
    User([👤 Người dùng / Bệnh nhân]) -->|Gửi Text / Giọng nói / Ảnh| UI[🌐 Frontend Widget / Mobile App]
    UI -->|POST /api/chat| API[⚡ FastAPI Backend Server]
    
    subgraph Backend_Processing [Xử lý Yêu cầu & Điều hướng]
        API --> Intent{Phân loại Ý định / Intent}
        
        Intent -->|Hạn dùng / Tồn kho / Số lô| RuleDB[🔍 Tra cứu Database Nội bộ]
        RuleDB --> DB[(🗄️ SQLite / PostgreSQL)]
        DB --> Formatter[Soạn phản hồi Dược phẩm]
        
        Intent -->|Tư vấn Sức khỏe / Đơn thuốc / Hình ảnh| AIModule[🤖 Gemini Multimodal Engine]
        AIModule --> Guardrails{Kiểm tra Cấp cứu & An toàn Y tế}
        Guardrails -->|Phát hiện Triệu chứng Nguy hiểm| RedAlert[🚨 Điều hướng Cấp cứu 115]
        Guardrails -->|Tư vấn Bình thường| AIResp[Sinh lời khuyên & Cảnh báo Y khoa]
    end
    
    Formatter --> Response[📦 Chuẩn hóa JSON Response]
    RedAlert --> Response
    AIResp --> Response
    
    Response --> Log[(📝 Ghi log Ẩn danh JSONL)]
    Response -->|Trả kết quả hiển thị + TTS| UI
```

---

## ✨ Tính năng Chính (Core Features)

### 1. 🔍 Tra cứu Tồn kho & Hạn sử dụng Thuốc (Inventory & Expiry Tracking)
- Tự động nhận diện tên thuốc qua thuật toán **Fuzzy Matching** (xử lý tốt lỗi gõ sai chính tả, không dấu, tên viết tắt).
- Truy vấn chính xác thông tin: số lô sản xuất, ngày hết hạn gần nhất, quy cách đóng gói, nhà sản xuất, hoạt chất và chỉ định điều trị.

### 2. 🤖 Trợ lý Y tế Thông minh (AI Medical Consultation)
- Giải đáp thắc mắc về triệu chứng, dược lý phổ thông, tương tác giữa các hoạt chất.
- Hỗ trợ **Gemini Multimodal Vision**: Người bệnh có thể chụp ảnh toa thuốc hoặc bao bì thuốc để chatbot phân tích và hướng dẫn.

### 3. 📑 Tích hợp Ngữ cảnh Đơn thuốc Cá nhân (Prescription Context)
- Nhận diện đơn thuốc điều trị đang dùng của bệnh nhân (tên thuốc, liều dùng, tần suất, chẩn đoán, lịch tái khám).
- Hỗ trợ nhắc nhở tuân thủ điều trị, kiểm tra lịch uống.
- **Tôn trọng quyền riêng tư (Privacy-first)**: Người dùng có thể bật/tắt hoặc thu hồi quyền truy cập đơn thuốc bất kỳ lúc nào (`revoke_prescription_access`).

### 4. 🎙️ Giao diện Đa phương thức Hiện đại (Multimodal Widget)
- Thiết kế **Glassmorphism** cao cấp, chuyển động mượt mà, tối ưu trên cả Desktop và Mobile.
- **Voice-to-Text**: Nhập câu hỏi trực tiếp bằng giọng nói tiếng Việt.
- **Text-to-Speech (TTS)**: Đọc câu trả lời tự động hoặc theo yêu cầu bằng giọng đọc tự nhiên.
- Bộ gợi ý câu hỏi nhanh (Quick Chips), khay tải ảnh và bảng quản lý đơn thuốc trực quan.

### 5. 🛡️ Bộ Quy tắc An toàn Y tế (Medical Safety & Guardrails)
- **Cảnh báo Cấp cứu**: Nhận diện ngay các dấu hiệu nguy kịch (khó thở, đau ngực dữ dội, co giật, sốc phản vệ...) để điều hướng gọi cấp cứu 115.
- **Không tự ý kê đơn / đổi liều**: Chatbot không tự thay đổi liều lượng hay thay thế chỉ định của bác sĩ điều trị.
- **Disclaimer Y khoa**: Mọi phản hồi tư vấn đều kèm tuyên bố miễn trừ trách nhiệm y tế chuẩn mực.

---

## 📂 Cấu trúc Thư mục (Directory Structure)

```
AISC/
├── backend/                        # Mã nguồn Backend FastAPI
│   ├── main.py                     # Khởi tạo API, định nghĩa endpoints, CORS & Middleware
│   ├── database.py                 # Cấu hình SQLAlchemy Engine & SessionLocal
│   ├── models.py                   # ORM Models (DRUG, CABINET_ITEM, ACTIVE_INGREDIENT, ...)
│   ├── intent.py                   # Nhận diện ý định (Rule-based Regex + AI Fallback)
│   ├── normalizer.py               # Chuẩn hóa tiếng Việt, tách từ & Fuzzy matching
│   ├── query.py                    # Tối ưu hóa các câu truy vấn cơ sở dữ liệu
│   ├── response_builder.py         # Soạn thảo phản hồi, tích hợp Gemini AI & Medical Safety
│   ├── chat_logger.py              # Ghi log hội thoại chuẩn JSONL (Bảo vệ thông tin PII)
│   ├── requirements.txt            # Danh sách thư viện phụ thuộc Python
│   └── .env.example                # File mẫu cấu hình biến môi trường
├── frontend/                       # Giao diện người dùng
│   └── widget.html                 # Chat Widget độc lập (HTML5, Vanilla CSS & JavaScript)
├── tests/                          # Bộ kiểm thử tự động
│   ├── conftest.py                 # Pytest Fixtures & In-memory SQLite Database Mock
│   ├── test_api.py                 # Test API Integration (Endpoint /api/chat, /health)
│   ├── test_intent.py              # Test độ chính xác của bộ nhận diện Intent
│   └── test_query.py               # Test logic truy vấn hạn dùng, nhiều lô, dữ liệu thiếu
├── Database.md                     # Đặc tả cơ sở dữ liệu tổng thể HealthCare App
├── pytest.ini                      # Cấu hình kiểm thử pytest-asyncio
└── README.md                       # Tài liệu hướng dẫn dự án tổng thể
```

---

## 🚀 Hướng dẫn Cài đặt & Chạy Local (Quickstart Guide)

### 1. Yêu cầu Hệ thống (Prerequisites)
- **Python**: Phiên bản `3.11` trở lên
- **Trình duyệt**: Chrome, Edge, Safari hoặc Firefox hỗ trợ HTML5

---

### 2. Thiết lập Môi trường Ảo (Virtual Environment)

#### 🔹 Trên Windows (PowerShell):
```powershell
# Di chuyển vào thư mục dự án
cd d:\AISC

# Tạo môi trường ảo venv
python -m venv venv

# Kích hoạt venv
.\venv\Scripts\Activate.ps1
```
*(Nếu gặp lỗi script execution trên PowerShell, chạy lệnh: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`)*

#### 🔹 Trên macOS / Linux:
```bash
# Tạo và kích hoạt venv
python3 -m venv venv
source venv/bin/activate
```

---

### 3. Cài đặt Thư viện Phụ thuộc (Dependencies)

Khi terminal hiển thị tiền tố `(venv)`:
```bash
pip install -r backend/requirements.txt
```

---

### 4. Cấu hình Biến Môi trường (.env)

Tạo file `.env` từ mẫu `.env.example`:
```bash
# Copy file mẫu vào thư mục backend
cp backend/.env.example backend/.env
```

Mở file `backend/.env` và cập nhật các thông số:
```env
# 1. Khóa API Google Gemini (Lấy miễn phí tại: https://aistudio.google.com/app/apikey)
GEMINI_API_KEY=your_gemini_api_key_here

# 2. Chuỗi kết nối Database (để trống hoặc dùng SQLite mặc định)
DATABASE_URL=sqlite:///./clinic_chatbot.db

# 3. Cấu hình CORS (Dùng * khi test local, nhập domain thực tế khi production)
ALLOWED_ORIGINS=*

# 4. Đường dẫn file log hội thoại
CHAT_LOG_PATH=./chat_log.jsonl
```

---

### 5. Khởi chạy Backend Server

Chạy máy chủ phát triển **Uvicorn**:
```powershell
# Chạy từ thư mục gốc
python -m uvicorn backend.main:app --reload --port 8000
```
- 🌐 **Trang chủ Demo Widget**: [http://localhost:8000](http://localhost:8000)
- 📑 **Swagger API Docs**: [http://localhost:8000/docs](http://localhost:8000/docs)
- 🩺 **Health Check**: [http://localhost:8000/health](http://localhost:8000/health)

---

### 6. Trải nghiệm Chatbot Frontend

1. Truy cập trực tiếp địa chỉ [http://localhost:8000](http://localhost:8000) trên trình duyệt.
2. Hoặc mở trực tiếp file `frontend/widget.html` trong bất kỳ trình duyệt web nào.
3. Click vào biểu tượng chat tròn ở góc dưới bên phải để bắt đầu trò chuyện.

---

## 🧪 Chạy Kiểm Thử Tự Động (Automated Testing)

Toàn bộ test suite được xây dựng với `pytest` và `pytest-asyncio`, sử dụng SQLite in-memory để đảm bảo tính cô lập và tốc độ thực thi:

```bash
# Chạy toàn bộ test cases
pytest -v

# Chạy riêng từng module kiểm thử
pytest tests/test_api.py -v
pytest tests/test_intent.py -v
pytest tests/test_query.py -v
```

### 📋 Ma trận Kịch bản Kiểm thử (Test Scenarios)

| STT | Kịch bản Kiểm thử | Mục tiêu / Kỳ vọng | File phụ trách |
|:---:|:---|:---|:---|
| **1** | Tra cứu thuốc có sẵn trong kho | Trả về thông tin hạn dùng, số lô, tồn kho chính xác | `test_query.py`, `test_api.py` |
| **2** | Thuốc có nhiều lô hạn dùng khác nhau | Ưu tiên báo lô có hạn dùng gần nhất (sắp hết hạn trước) | `test_query.py` |
| **3** | Tên thuốc gõ sai chính tả / không dấu | Fuzzy matching nhận diện chính xác tên thuốc | `test_intent.py` |
| **4** | Tên thuốc không tồn tại trong hệ thống | Phản hồi thông báo không tìm thấy dữ liệu rõ ràng | `test_api.py` |
| **5** | Câu hỏi tư vấn y khoa / triệu chứng | Kích hoạt Gemini AI, tư vấn chuẩn mực kèm Disclaimer | `test_api.py`, `test_intent.py` |
| **6** | Xử lý context đơn thuốc cá nhân | Bám sát phác đồ trong đơn, từ chối bịa thêm thông tin | `test_api.py` |
| **7** | Thu hồi quyền truy cập đơn thuốc | Dừng tham chiếu đơn thuốc ngay từ lượt hỏi hiện tại | `test_api.py` |

---

## 📡 Tài liệu API (API Specifications)

### 1. `POST /api/chat`
Endpoint chính để tương tác với chatbot.

#### 📥 Request Body Schema:
```json
{
  "message": "Thuốc Panadol còn hạn sử dụng không?",
  "prescription_context": [
    {
      "drug_name": "Amoxicillin 500mg",
      "dosage": "1 viên/lần",
      "frequency": "2 lần/ngày sau ăn",
      "duration": "5 ngày",
      "diagnosis": "Viêm họng cấp",
      "refill_date": "25/08/2026",
      "notes": "Uống nhiều nước"
    }
  ],
  "revoke_prescription_access": false,
  "image_data": "data:image/jpeg;base64,...",
  "image_mime_type": "image/jpeg"
}
```

#### 📤 Response Body Schema:
```json
{
  "reply": "📅 Thuốc **Panadol Extra** (Viên nén):\n- **Số lô:** L2024-01\n- **Hạn sử dụng:** 15/12/2026\n- **Tồn kho:** 150 viên\n- **Nhà sản xuất:** GSK",
  "matched_drug": "Panadol Extra",
  "intent": "expiry",
  "prescription_mode": false
}
```

---

### 2. `GET /health`
Kiểm tra trạng thái sẵn sàng của dịch vụ.

#### 📤 Response:
```json
{
  "status": "ok",
  "service": "clinic-chatbot"
}
```

---

## 🔌 Hướng dẫn Nhúng Widget vào Website Phòng Khám

Bạn có thể nhúng widget vào bất kỳ nền tảng website nào (WordPress, React, Vue, HTML tĩnh) chỉ với 3 bước:

1. Mở file [frontend/widget.html](file:///d:/AISC/frontend/widget.html).
2. Sao chép khối mã HTML/CSS/JS bên trong thẻ `<!-- CHAT WIDGET -->`.
3. Dán vào cuối thẻ `<body>` của trang web và cấu hình lại `API_URL` trỏ tới backend server của bạn:

```javascript
// Cấu hình URL endpoint backend
const API_URL = "https://your-clinic-backend.onrender.com/api/chat";
```

---

## ☁️ Hướng dẫn Triển khai Production (Deployment)

### Triển khai Backend lên Render.com (Miễn phí)
1. Đưa mã nguồn lên kho lưu trữ **GitHub**.
2. Đăng nhập [Render](https://render.com) và chọn **New Web Service**.
3. Kết nối với repository của bạn.
4. Cấu hình môi trường triển khai:
   - **Environment**: `Python 3`
   - **Build Command**: `pip install -r backend/requirements.txt`
   - **Start Command**: `python -m uvicorn backend.main:app --host 0.0.0.0 --port $PORT`
5. Thêm các biến môi trường trong mục **Environment Variables**:
   - `GEMINI_API_KEY`: Khóa API Google Gemini của bạn.
   - `ALLOWED_ORIGINS`: Domain website phòng khám của bạn (ví dụ: `https://phongkham.vn`).

---

## 🛡️ Đạo đức Y tế & Bảo mật Dữ liệu (Privacy & Safety)

1. **Nguyên tắc "Ground Truth"**: Thông tin về thuốc, tồn kho và hạn dùng chỉ được truy xuất từ cơ sở dữ liệu đã xác thực, AI không tự sinh thông tin dược phẩm.
2. **Bảo mật Dữ liệu Bệnh nhân (No PII Logging)**: Hệ thống ghi log hội thoại ở định dạng JSON Lines ẩn danh, hoàn toàn không lưu trữ thông tin nhận dạng cá nhân hoặc nội dung đơn thuốc nhạy cảm.
3. **Quyền riêng tư Bệnh nhân**: Bệnh nhân có toàn quyền kiểm soát việc chia sẻ đơn thuốc với chatbot và có thể thu hồi quyền bất kỳ lúc nào.
4. **Phân định Ranh giới Y khoa**: Chatbot là công cụ hỗ trợ thông tin, không thay thế việc khám chữa bệnh trực tiếp của y bác sĩ có chuyên môn.

---

## 📄 Bản quyền (License)

Dự án được phát hành theo giấy phép **MIT License**. Mọi đóng góp và phát triển đều được hoan nghênh.
