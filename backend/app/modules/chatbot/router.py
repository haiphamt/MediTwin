from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.chatbot.intent import IntentResult, recognize_intent
from app.modules.chatbot.logger import log_interaction
from app.modules.chatbot.schemas import ChatRequest, ChatResponse
from app.modules.chatbot.service import generate_response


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

    intent = (
        IntentResult(intent="ai_consult", confidence="image")
        if request.image_data
        else await recognize_intent(message, db)
    )
    try:
        reply = await generate_response(
            message=message,
            prescription_context=request.prescription_context,
            revoke_prescription_access=request.revoke_prescription_access,
            image_data=request.image_data,
            image_mime_type=request.image_mime_type,
        )
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error

    prescription_mode = bool(
        request.prescription_context and not request.revoke_prescription_access
    )
    log_interaction(intent.intent, intent.matched_drug, len(reply))
    return ChatResponse(
        reply=reply,
        matched_drug=intent.matched_drug,
        intent=intent.intent,
        prescription_mode=prescription_mode,
    )
