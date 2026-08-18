"""
main.py — FastAPI Backend cho Chatbot Phòng Khám

Endpoints:
  POST /api/chat   — endpoint chính nhận câu hỏi, trả câu trả lời
  GET  /health     — health check (dùng để kiểm tra server còn sống)
  GET  /docs       — Swagger UI tự động (FastAPI tích hợp sẵn)

Chạy local:
  uvicorn main:app --reload --port 8000
"""

import sys
import os
from contextlib import asynccontextmanager

# Thêm thư mục backend vào sys.path để có thể import các module nội bộ khi chạy uvicorn từ thư mục gốc
_DIR = os.path.dirname(os.path.abspath(__file__))
if _DIR not in sys.path:
    sys.path.insert(0, _DIR)

from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sqlalchemy.orm import Session
from dotenv import load_dotenv

from database import init_db, get_db
from intent import recognize_intent
from response_builder import build_response
from chat_logger import log_interaction

_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(os.path.join(_DIR, ".env"))
load_dotenv(os.path.join(_DIR, "..", ".env"))
load_dotenv()


# ─── Khởi tạo ứng dụng ──────────────────────────────────────────────────────

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Khởi tạo database khi server start."""
    print("[Server] Đang khởi tạo database...")
    init_db()
    print("[Server] Chatbot phòng khám đã sẵn sàng.")
    yield
    # Cleanup khi server shutdown (nếu cần)


app = FastAPI(
    title="Chatbot Phòng Khám API",
    description=(
        "API tra cứu hạn sử dụng và công dụng thuốc cho phòng khám. "
        "Mọi thông tin thuốc đều lấy từ database, không do AI tự sinh."
    ),
    version="1.0.0",
    lifespan=lifespan,
)


# ─── CORS ────────────────────────────────────────────────────────────────────

# Đọc danh sách origin cho phép từ biến môi trường
# Khi development: ALLOWED_ORIGINS=* (cho phép tất cả)
# Khi production: ALLOWED_ORIGINS=https://phongkham.vn,https://www.phongkham.vn
_raw_origins = os.getenv("ALLOWED_ORIGINS", "*")
if _raw_origins == "*":
    allowed_origins = ["*"]
else:
    allowed_origins = [o.strip() for o in _raw_origins.split(",")]

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


# ─── Schemas (Pydantic) ───────────────────────────────────────────────────────

class PrescriptionItem(BaseModel):
    """
    Một dòng trong đơn thuốc được hệ thống truyền vào context phiên làm việc.

    Tất cả các field đều optional để linh hoạt với nhiều nguồn dữ liệu khác nhau
    (app mobile, HIS, toa giấy scan...).
    """
    drug_name: str                          # Tên thuốc (bắt buộc)
    dosage: str | None = None               # Liều lượng mỗi lần uống, VD: "500mg"
    frequency: str | None = None            # Tần suất, VD: "3 lần/ngày sau ăn"
    duration: str | None = None             # Thời gian điều trị, VD: "7 ngày"
    diagnosis: str | None = None            # Chẩn đoán liên quan (nếu có)
    refill_date: str | None = None          # Ngày tái khám / lấy thuốc tiếp theo
    notes: str | None = None                # Ghi chú của bác sĩ


class ChatRequest(BaseModel):
    """Request body cho POST /api/chat."""
    message: str

    # --- Nguyên tắc 1 & 2: Context đơn thuốc ---
    # Hệ thống (app, HIS...) truyền danh sách thuốc trong đơn vào đây.
    # Nếu None → chatbot hoạt động ở chế độ tư vấn chung, không cá nhân hóa.
    # Chatbot KHÔNG được tự bịa hoặc suy diễn nội dung đơn thuốc nếu field này None.
    prescription_context: list[PrescriptionItem] | None = None

    # --- Nguyên tắc 4: Thu hồi quyền truy cập ---
    # Khi người dùng yêu cầu không dùng đơn thuốc nữa, client gửi True.
    # Chatbot phải dừng tham chiếu đơn thuốc ngay từ lượt trả lời này.
    revoke_prescription_access: bool = False

    # --- Multimodal Image Input ---
    # Chuỗi base64 của hình ảnh (vỉ thuốc, đơn thuốc, triệu chứng...)
    image_data: str | None = None
    image_mime_type: str | None = None

    model_config = {
        "json_schema_extra": {
            "examples": [
                # Ví dụ 1: Không có đơn thuốc (chế độ tư vấn chung)
                {"message": "Thuốc Panadol còn hạn sử dụng đến ngày mấy?"},
                # Ví dụ 2: Có đơn thuốc từ hệ thống
                {
                    "message": "Tôi uống thuốc có đúng không?",
                    "prescription_context": [
                        {
                            "drug_name": "Amoxicillin 500mg",
                            "dosage": "500mg",
                            "frequency": "3 lần/ngày sau ăn",
                            "duration": "7 ngày",
                            "diagnosis": "Viêm họng cấp",
                            "refill_date": "15/08/2026"
                        }
                    ]
                },
                # Ví dụ 3: Thu hồi quyền truy cập đơn thuốc
                {"message": "Không dùng đơn thuốc của tôi nữa.", "revoke_prescription_access": True}
            ]
        }
    }


class ChatResponse(BaseModel):
    """Response body cho POST /api/chat."""
    reply: str
    matched_drug: str | None
    intent: str
    # Cho client biết chatbot đang dùng context đơn thuốc hay không
    prescription_mode: bool


# ─── Endpoints ───────────────────────────────────────────────────────────────

from fastapi.responses import HTMLResponse

@app.get("/", response_class=HTMLResponse, include_in_schema=False)
async def serve_widget():
    """Phục vụ trang demo Chatbot Widget tại http://localhost:8000."""
    widget_path = os.path.join(_DIR, "..", "frontend", "widget.html")
    if os.path.exists(widget_path):
        with open(widget_path, "r", encoding="utf-8") as f:
            return f.read()
    return "<h1>Widget file not found</h1>"


@app.get("/health", tags=["System"])
async def health_check():
    """
    Health check endpoint.
    Trả về status 200 nếu server đang chạy.
    Dùng để kiểm tra service khi deploy (Render, Railway...).
    """
    return {"status": "ok", "service": "clinic-chatbot"}


@app.post("/api/chat", response_model=ChatResponse, tags=["Chat"])
async def chat(
    request: ChatRequest,
    db: Session = Depends(get_db)
):
    """
    Endpoint chính của chatbot.
    
    Nhận câu hỏi tiếng Việt, tra cứu hạn dùng/tồn kho thuốc trong database
    hoặc trả lời các câu hỏi tư vấn y tế/triệu chứng thông qua Gemini AI API.
    """
    # Validate: nếu có hình ảnh nhưng không có chữ, tự bổ sung câu hỏi mặc định
    message = request.message.strip()
    if not message and request.image_data:
        message = "Phân tích hình ảnh thuốc/đơn thuốc/triệu chứng này và tư vấn chi tiết cho tôi."
    elif not message:
        raise HTTPException(status_code=400, detail="Tin nhắn không được để trống.")
    
    # Nếu có hình ảnh, ưu tiên intent = ai_consult để Gemini Vision AI xử lý
    if request.image_data:
        from intent import IntentResult
        intent_result = IntentResult(intent="ai_consult", drug_name=None, drug_id=None, matched_brand=None, confidence="image")
    else:
        # Bước 1: Nhận diện ý định + tìm tên thuốc
        intent_result = await recognize_intent(message, db)

    # Bước 2: Soạn câu trả lời
    reply = await build_response(
        intent_result,
        db,
        user_message=message,
        prescription_context=request.prescription_context,
        revoke_prescription_access=request.revoke_prescription_access,
        image_data=request.image_data,
        image_mime_type=request.image_mime_type,
    )

    # Xác định chatbot có đang dùng context đơn thuốc không
    # (để client hiển thị badge "Đang dùng đơn thuốc của bạn" nếu cần)
    is_prescription_mode = (
        bool(request.prescription_context)
        and not request.revoke_prescription_access
    )

    # Bước 3: Ghi log (không có PII — không log nội dung đơn thuốc)
    log_interaction(
        user_message=message,
        intent=intent_result.intent,
        matched_drug=intent_result.matched_brand,
        reply=reply,
    )

    return ChatResponse(
        reply=reply,
        matched_drug=intent_result.matched_brand,
        intent=intent_result.intent,
        prescription_mode=is_prescription_mode,
    )

