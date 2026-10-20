import asyncio

import httpx

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.chatbot.logger import log_interaction
from app.modules.chatbot.schemas import ChatRequest, ChatResponse
from app.modules.chatbot.service import answer_chat
from app.modules.auth.dependencies import get_current_user
from app.modules.chatbot.prescription_ocr import PrescriptionImage, PrescriptionReading, read_prescription


router = APIRouter(tags=["AI Assistant"])


@router.post('/api/v1/assistant/prescription-ocr', response_model=PrescriptionReading)
async def prescription_ocr(request: PrescriptionImage, user=Depends(get_current_user)):
    try:
        return await read_prescription(request)
    except httpx.TimeoutException:
        raise HTTPException(504, 'Đọc ảnh quá thời gian chờ. Vui lòng thử lại.') from None
    except httpx.HTTPStatusError as error:
        message = ('Dịch vụ nhận dạng đang hết hạn mức. Vui lòng thử lại sau.'
                   if error.response.status_code == 429 else
                   'Dịch vụ nhận dạng chưa khả dụng. Kiểm tra cấu hình Gemini và thử lại.')
        raise HTTPException(503, message) from None
    except httpx.RequestError:
        raise HTTPException(503, 'Không kết nối được dịch vụ nhận dạng. Vui lòng thử lại.') from None
    except (KeyError, IndexError):
        raise HTTPException(502, 'Dịch vụ nhận dạng chưa trả về nội dung. Vui lòng thử lại.') from None
    except ValueError as error:
        # Input validation messages are safe; model/config errors must not leak payloads.
        message = str(error)
        if message == 'AI is not configured':
            raise HTTPException(503, 'Chưa cấu hình khóa Gemini cho dịch vụ nhận dạng.') from None
        if message.startswith(('Dữ liệu ảnh', 'Định dạng ảnh', 'Chỉ hỗ trợ ảnh', 'Ảnh không', 'File ảnh')):
            raise HTTPException(400, message) from None
        raise HTTPException(502, 'Không đọc được kết quả nhận dạng. Hãy thử ảnh rõ hơn.') from None


@router.get("/health")
def health_check():
    return {"status": "ok", "service": "meditwin-backend"}


@router.post("/api/chat", response_model=ChatResponse)
async def chat(request: ChatRequest, user=Depends(authenticated_user), db: Session = Depends(get_db)):
    message = request.message.strip()
    if not message and request.image_data:
        message = "Phân tích hình ảnh thuốc, đơn thuốc hoặc triệu chứng này."
    elif not message:
        raise HTTPException(status_code=400, detail="Tin nhắn không được để trống.")

    try:
        async with asyncio.timeout(60):
            response = await answer_chat(request.model_copy(update={"message": message, "user_id": user.id}), db)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error
    except TimeoutError:
        response = ChatResponse(
            reply="Tra cứu mất nhiều thời gian hơn dự kiến. Vui lòng thử lại sau."
                if request.language == "vi" else "The lookup timed out. Please try again later.",
            intent="ai_consult", prescription_mode=False, retrieval_status="unavailable",
        )
    log_interaction(response.intent, response.matched_drug, len(response.reply))
    return response
