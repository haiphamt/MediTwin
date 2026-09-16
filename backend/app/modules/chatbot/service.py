import base64
import binascii

import httpx

from app.core.config import settings
from app.modules.chatbot.schemas import PrescriptionItem


DISCLAIMER = (
    "\n\n---\n"
    "*Lưu ý: Thông tin trên chỉ mang tính tham khảo, không thay thế việc khám "
    "và tư vấn trực tiếp từ bác sĩ hoặc dược sĩ.*"
)
EMERGENCY_RULE = (
    "Nếu có khó thở, đau ngực, mất ý thức, co giật, dị ứng nặng, nôn ra máu, "
    "ngất hoặc liệt đột ngột: yêu cầu gọi 115 hoặc đến cơ sở y tế gần nhất ngay, "
    "không tiếp tục tư vấn thêm."
)
MAX_IMAGE_BYTES = 10 * 1024 * 1024


def _prescription_block(items: list[PrescriptionItem]) -> str:
    lines = ["ĐƠN THUỐC NGƯỜI DÙNG ĐÃ CHO PHÉP TRUY CẬP:"]
    labels = (
        ("Liều lượng", "dosage"),
        ("Tần suất", "frequency"),
        ("Thời gian", "duration"),
        ("Chẩn đoán", "diagnosis"),
        ("Tái khám", "refill_date"),
        ("Ghi chú", "notes"),
    )
    for index, item in enumerate(items, 1):
        lines.append(f"\nThuốc {index}: {item.drug_name}")
        for label, field in labels:
            value = getattr(item, field)
            if value:
                lines.append(f"- {label}: {value}")
    return "\n".join(lines)


def _build_prompt(
    message: str,
    prescription_context: list[PrescriptionItem] | None,
    revoke_prescription_access: bool,
) -> tuple[str, str]:
    if prescription_context and not revoke_prescription_access:
        context = _prescription_block(prescription_context)
        return (
            f"""Bạn là trợ lý hỗ trợ tuân thủ điều trị của MediTwin.
{EMERGENCY_RULE}

Xác nhận ngắn gọn rằng câu trả lời dựa trên đơn thuốc người dùng đã chia sẻ.
Chỉ dùng dữ liệu dưới đây, không suy diễn thông tin còn thiếu:
{context}

Được phép giải thích công dụng phổ thông, nhắc lịch và lưu ý tác dụng phụ.
Không thay đổi liều, ngưng thuốc, kê thuốc mới, chẩn đoán thêm bệnh hay tiên lượng.
Câu hỏi: {message}
Trả lời bằng tiếng Việt:""",
            "",
        )

    prefix = (
        "✅ Đã ghi nhận — tôi sẽ không tham chiếu đơn thuốc của bạn nữa.\n\n"
        if revoke_prescription_access
        else ""
    )
    return (
        f"""Bạn là trợ lý cung cấp thông tin sức khỏe phổ thông của MediTwin.
{EMERGENCY_RULE}

Chỉ trả lời nội dung y tế, sức khỏe và dược phẩm. Từ chối lịch sự câu hỏi ngoài phạm vi.
Không chẩn đoán xác định, không kê thuốc hoặc đưa liều dùng cá nhân. Với triệu chứng,
hãy giải thích ngắn gọn và hướng dẫn gặp bác sĩ/dược sĩ phù hợp.
Câu hỏi: {message}
Trả lời đầy đủ bằng tiếng Việt:""",
        prefix,
    )


def _parse_image(image_data: str, mime_type: str | None) -> tuple[str, str]:
    data = image_data.strip()
    mime = (mime_type or "image/jpeg").lower()
    if data.startswith("data:") and ";base64," in data:
        header, data = data.split(";base64,", 1)
        mime = header.removeprefix("data:") or mime
    if not mime.startswith("image/"):
        raise ValueError("Định dạng ảnh không hợp lệ.")
    try:
        decoded = base64.b64decode(data, validate=True)
    except (binascii.Error, ValueError) as error:
        raise ValueError("Dữ liệu ảnh base64 không hợp lệ.") from error
    if len(decoded) > MAX_IMAGE_BYTES:
        raise ValueError("Ảnh không được vượt quá 10 MB.")
    return data, "image/jpeg" if mime in {"image/jpg", "image/pjpeg"} else mime


async def generate_response(
    message: str,
    prescription_context: list[PrescriptionItem] | None = None,
    revoke_prescription_access: bool = False,
    image_data: str | None = None,
    image_mime_type: str | None = None,
) -> str:
    if not settings.GEMINI_API_KEY:
        return (
            "⚠️ Trợ lý AI chưa được cấu hình. Hãy đặt GEMINI_API_KEY trong "
            "MediTwin/backend/.env rồi khởi động lại backend." + DISCLAIMER
        )

    prompt, prefix = _build_prompt(
        message, prescription_context, revoke_prescription_access
    )
    parts: list[dict] = [{"text": prompt}]
    if image_data:
        encoded, mime = _parse_image(image_data, image_mime_type)
        parts.append({"inline_data": {"mime_type": mime, "data": encoded}})

    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        f"{settings.GEMINI_MODEL}:generateContent?key={settings.GEMINI_API_KEY}"
    )
    try:
        async with httpx.AsyncClient(timeout=30) as client:
            response = await client.post(
                url,
                json={
                    "contents": [{"parts": parts}],
                    "generationConfig": {
                        "maxOutputTokens": 2048,
                        "temperature": 0.3,
                    },
                },
            )
        response.raise_for_status()
        answer = response.json()["candidates"][0]["content"]["parts"][0][
            "text"
        ].strip()
        return prefix + answer + DISCLAIMER
    except (httpx.HTTPError, KeyError, IndexError, TypeError, ValueError):
        return (
            "⚠️ Không thể kết nối dịch vụ AI lúc này. Vui lòng thử lại sau hoặc "
            "liên hệ bác sĩ/dược sĩ để được hỗ trợ." + DISCLAIMER
        )
