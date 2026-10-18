import asyncio

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.chatbot.logger import log_interaction
from app.modules.chatbot.schemas import ChatRequest, ChatResponse
from app.modules.chatbot.service import answer_chat


router = APIRouter(tags=["AI Assistant"])


@router.get("/health")
def health_check():
    return {"status": "ok", "service": "meditwin-backend"}


@router.post("/api/chat", response_model=ChatResponse)
async def chat(request: ChatRequest, db: Session = Depends(get_db)):
    message = request.message.strip()
    if not message and request.image_data:
        message = "Phân tích hình ảnh thuốc, đơn thuốc hoặc triệu chứng này."
    elif not message:
        raise HTTPException(status_code=400, detail="Tin nhắn không được để trống.")

    try:
        async with asyncio.timeout(60):
            response = await answer_chat(request.model_copy(update={"message": message}), db)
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
