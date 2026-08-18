"""
response_builder.py — Module soạn câu trả lời tiếng Việt (tích hợp Gemini AI)

Xử lý các tình huống:
  1. Hỏi tư vấn y tế / triệu chứng / tác dụng -> gọi Gemini AI API sinh lời khuyên kèm lời cảnh báo.
  2. Hỏi hạn sử dụng & tồn kho -> truy vấn database kho phòng khám.
  3. Không nhận diện được ý định / thuốc -> thông báo hướng dẫn lại.

Nguyên tắc bảo mật y tế được áp dụng:
  - Nguyên tắc 1: Chỉ dùng dữ liệu đơn thuốc do hệ thống truyền vào, không bịa/suy diễn.
  - Nguyên tắc 2: Cá nhân hóa câu hỏi/tư vấn dựa trên đơn thuốc nếu có context.
  - Nguyên tắc 3: Không thay liều, không kê thuốc mới, cảnh báo khẩn cấp kịp thời.
  - Nguyên tắc 4: Dừng tham chiếu đơn thuốc ngay khi người dùng thu hồi quyền.
"""

import os
from datetime import datetime
from typing import TYPE_CHECKING
from sqlalchemy.orm import Session
from dotenv import load_dotenv

_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(os.path.join(_DIR, ".env"))
load_dotenv(os.path.join(_DIR, "..", ".env"))
load_dotenv()
from intent import IntentResult
from query import get_drug_expiry, get_drug_by_id

# Import kiểu PrescriptionItem chỉ khi type-checking để tránh circular import.
# Ở runtime, dữ liệu đến dưới dạng dict hoặc Pydantic model — đều có attribute access.
if TYPE_CHECKING:
    from main import PrescriptionItem


# ─── Hằng số dùng chung ──────────────────────────────────────────────────────

# Lời cảnh báo bắt buộc đính kèm mọi câu trả lời tư vấn y tế (Nguyên tắc 3).
# Nhắc người dùng rằng thông tin chỉ mang tính tham khảo, cần gặp bác sĩ thực tế.
DISCLAIMER = (
    "\n\n---\n"
    "*Lưu ý: Thông tin trên chỉ mang tính tham khảo phổ thông, "
    "KHÔNG thay thế cho việc khám và tư vấn trực tiếp từ bác sĩ hoặc dược sĩ. "
    "Vui lòng đến cơ sở y tế để được chẩn đoán và điều trị chính xác.*"
)

# Danh sách triệu chứng/tình huống khẩn cấp cần chuyển thẳng đến cơ sở y tế (Nguyên tắc 3).
# Được đưa vào prompt để AI luôn ưu tiên an toàn tính mạng trước khi tư vấn.
EMERGENCY_RULE = (
    "TÌNH HUỐNG KHẨN CẤP — ĐỀ CẬP TRƯỚC MỌI QUY TẮC KHÁC:\n"
    "Nếu người dùng mô tả BẤT KỲ triệu chứng nào sau đây:\n"
    "  khó thở, đau ngực, tim đập bất thường, mất ý thức, co giật, phản ứng dị ứng nặng "
    "(nổi mề đay toàn thân, sưng mặt/môi/lưỡi), nôn ra máu, ngất xỉu, liệt đột ngột...\n"
    "→ NGAY LẬP TỨC khuyên người dùng gọi cấp cứu 115 hoặc đến cơ sở y tế gần nhất.\n"
    "→ KHÔNG tiếp tục tư vấn thêm trong cùng câu trả lời đó."
)


# ─── Helpers ─────────────────────────────────────────────────────────────────

def _format_date(dt: datetime | None) -> str:
    """Định dạng ngày theo kiểu Việt Nam: DD/MM/YYYY."""
    if dt is None:
        return "không rõ"
    return dt.strftime("%d/%m/%Y")


def _format_prescription_block(prescription_context: list) -> str:
    """
    Chuyển danh sách PrescriptionItem thành đoạn văn bản mô tả đơn thuốc
    để đưa vào prompt AI.

    Chỉ hiển thị các field không None để tránh gây nhầm lẫn ("không có thông tin"
    tốt hơn "hiển thị giá trị trống").
    """
    lines = ["THÔNG TIN ĐƠN THUỐC HIỆN TẠI CỦA NGƯỜI DÙNG:"]
    for i, item in enumerate(prescription_context, start=1):
        # Lấy tên thuốc — luôn có (field bắt buộc trong PrescriptionItem)
        name = getattr(item, "drug_name", None) or item.get("drug_name", "?")
        lines.append(f"\n  Thuốc {i}: {name}")

        # Chỉ thêm từng dòng nếu field đó không None
        dosage    = getattr(item, "dosage",    None) or (item.get("dosage")    if isinstance(item, dict) else None)
        frequency = getattr(item, "frequency", None) or (item.get("frequency") if isinstance(item, dict) else None)
        duration  = getattr(item, "duration",  None) or (item.get("duration")  if isinstance(item, dict) else None)
        diagnosis = getattr(item, "diagnosis", None) or (item.get("diagnosis") if isinstance(item, dict) else None)
        refill    = getattr(item, "refill_date", None) or (item.get("refill_date") if isinstance(item, dict) else None)
        notes     = getattr(item, "notes",     None) or (item.get("notes")     if isinstance(item, dict) else None)

        if dosage:    lines.append(f"    - Liều lượng: {dosage}")
        if frequency: lines.append(f"    - Tần suất:   {frequency}")
        if duration:  lines.append(f"    - Thời gian:  {duration}")
        if diagnosis: lines.append(f"    - Chẩn đoán:  {diagnosis}")
        if refill:    lines.append(f"    - Tái khám:   {refill}")
        if notes:     lines.append(f"    - Ghi chú:    {notes}")

    return "\n".join(lines)


# ─── Prompt builders ─────────────────────────────────────────────────────────

def _build_prescription_prompt(user_message: str, prescription_block: str) -> str:
    """
    Xây dựng prompt cho chế độ ĐƠN THUỐC (Nguyên tắc 1 & 2).

    AI được cung cấp đơn thuốc cụ thể và được phép:
      - Hỏi về tuân thủ điều trị (đúng giờ, đúng liều, quên liều không)
      - Giải thích công dụng chung của từng thuốc trong đơn
      - Nhắc lịch uống / tái khám nếu có trong đơn
      - Hỏi về tác dụng phụ có thể liên quan đến thuốc trong đơn

    AI KHÔNG được:
      - Thay đổi liều lượng, ngưng thuốc, gợi ý thuốc thay thế
      - Chẩn đoán thêm bệnh mới ngoài phạm vi đơn thuốc
      - Đưa ra kết luận về hiệu quả điều trị hay tiên lượng bệnh
      - Suy diễn thêm thông tin không có trong đơn thuốc được cung cấp
    """
    return f"""Bạn là một trợ lý hỗ trợ tuân thủ điều trị cho phòng khám, đang hỗ trợ người dùng
theo dõi và hiểu rõ đơn thuốc bác sĩ đã kê.

{EMERGENCY_RULE}

--- XÁC NHẬN QUYỀN TRUY CẬP ---
Trước khi trả lời câu hỏi liên quan đến đơn thuốc, hãy xác nhận ngắn gọn với người dùng rằng
bạn đang dựa trên đơn thuốc họ đã cung cấp trong phiên làm việc này.
Ví dụ: "Dựa trên đơn thuốc bạn đã cung cấp, ..."

--- NGUYÊN TẮC TRUY CẬP DỮ LIỆU ---
- CHỈ dùng thông tin có trong đơn thuốc bên dưới. KHÔNG suy diễn hay bịa thêm.
- Nếu người dùng hỏi thông tin không có trong đơn (VD: liều lượng chính xác không được ghi),
  hãy trả lời: "Thông tin này không có trong đơn thuốc được cung cấp, vui lòng hỏi lại bác sĩ."

{prescription_block}

--- NHỮNG GÌ BẠN ĐƯỢC PHÉP LÀM ---
1. Hỏi thăm việc tuân thủ điều trị: đã uống đúng giờ/đúng liều chưa, có quên liều không.
2. Giải thích công dụng chung của từng thuốc trong đơn (ở mức phổ thông, không dược lý chuyên sâu).
3. Nhắc lịch uống thuốc hoặc ngày tái khám nếu được ghi trong đơn.
4. Hỏi về tác dụng phụ có thể liên quan đến thuốc trong đơn.

--- NHỮNG GÌ BẠN TUYỆT ĐỐI KHÔNG ĐƯỢC LÀM ---
- KHÔNG thay đổi liều lượng, ngưng thuốc, hoặc gợi ý thuốc thay thế.
- KHÔNG chẩn đoán thêm bệnh mới ngoài phạm vi đơn thuốc.
- KHÔNG đưa ra kết luận về hiệu quả điều trị hay tiên lượng bệnh.

Câu hỏi của người dùng: "{user_message}"
Trả lời:"""


def _build_general_prompt(user_message: str) -> str:
    """
    Xây dựng prompt cho chế độ TƯ VẤN CHUNG — không có context đơn thuốc.

    Đây là chế độ hoạt động mặc định khi:
      - Hệ thống không truyền prescription_context, HOẶC
      - Người dùng đã thu hồi quyền truy cập đơn thuốc.

    AI trả lời thông tin y tế phổ thông nhưng không kê tên thuốc cụ thể.
    """
    return f"""Bạn là một trợ lý hỗ trợ thông tin y tế phổ thông.

{EMERGENCY_RULE}

--- NGUYÊN TẮC QUAN TRỌNG NHẤT ---
- Bạn CHỈ trả lời các câu hỏi liên quan đến Y TẾ, SỨC KHỎE, BỆNH TẬT, TRIỆU CHỨNG, THUỐC VÀ DƯỢC PHẨM.
- Nếu câu hỏi KHÔNG LIÊN QUAN ĐẾN Y TẾ HOẶC THUỐC (ví dụ: thời tiết, thể thao, toán học, giải trí,
  thời trang, lập trình...): Hãy TỪ CHỐI lịch sự bằng duy nhất câu:
  "Xin lỗi, tôi là trợ lý tư vấn sức khỏe nên chỉ có thể hỗ trợ các câu hỏi liên quan đến
  y tế, bệnh lý và thuốc. Vui lòng đặt câu hỏi liên quan đến sức khỏe!"

--- QUY TẮC TRẢ LỜI CÂU HỎI Y TẾ ---
1. Nếu người dùng báo triệu chứng/bệnh cụ thể:
   - Giải thích ngắn gọn về triệu chứng/bệnh lý đó theo kiến thức y tế phổ thông.
   - KHÔNG đề xuất hoặc chỉ định tên thuốc cụ thể (kể cả thuốc OTC).
   - Thay vào đó, hướng dẫn người dùng gặp bác sĩ hoặc dược sĩ để được tư vấn phù hợp.
   - Có thể gợi ý loại chuyên khoa nên khám và các câu hỏi nên chuẩn bị khi đến gặp bác sĩ.

2. Đối với các câu hỏi khác về sức khỏe, y tế, dinh dưỡng, bệnh lý:
   Trả lời tư vấn ngắn gọn, chính xác và hữu ích bằng tiếng Việt.
   Không cắt ngắn câu trả lời, phải hoàn thành ý trước khi kết thúc.
   KHÔNG chẩn đoán bệnh xác định cho cá nhân, KHÔNG kê tên thuốc cụ thể theo liều lượng.

Câu hỏi của người dùng: "{user_message}"
Trả lời:"""


def _parse_image_data(image_data: str, image_mime_type: str | None = None) -> tuple[str, str]:
    """
    Tách base64 data và mime_type từ data URL hoặc raw base64 string.
    Ví dụ: 'data:image/png;base64,iVBOR...' -> ('iVBOR...', 'image/png')
    """
    mime = image_mime_type or "image/jpeg"
    data_str = image_data.strip()

    if data_str.startswith("data:") and ";base64," in data_str:
        header, base64_part = data_str.split(";base64,", 1)
        extracted_mime = header.replace("data:", "").strip()
        if extracted_mime:
            mime = extracted_mime
        data_str = base64_part.strip()

    mime = (mime or "image/jpeg").lower().strip()
    if mime in ("image/jpg", "image/pjpeg"):
        mime = "image/jpeg"
    elif not mime.startswith("image/"):
        mime = "image/jpeg"

    return data_str, mime


# ─── Core AI function ─────────────────────────────────────────────────────────

async def generate_ai_consultation(
    user_message: str,
    prescription_context: list | None = None,
    revoke_prescription_access: bool = False,
    image_data: str | None = None,
    image_mime_type: str | None = None,
) -> str:
    """
    Gọi Gemini API qua HTTP để tư vấn các câu hỏi về triệu chứng, sức khỏe, tác dụng thuốc...
    Hỗ trợ cả câu hỏi văn bản lẫn hình ảnh đính kèm (Multimodal Vision).
    Luôn đính kèm lời cảnh báo an toàn y tế ở cuối.
    """
    api_key = os.getenv("GEMINI_API_KEY", "").strip()
    if not api_key or api_key == "your_gemini_api_key_here":
        return (
            "⚠️ Hiện chưa kết nối được hệ thống AI tư vấn (chưa thiết lập GEMINI_API_KEY trong file .env).\n"
            "Vui lòng thiết lập API Key từ https://aistudio.google.com/app/apikey để sử dụng tính năng này."
            + DISCLAIMER
        )

    # --- Nguyên tắc 4: Xử lý thu hồi quyền truy cập đơn thuốc ---
    if revoke_prescription_access:
        revoke_notice = (
            "✅ Đã ghi nhận — tôi sẽ không tham chiếu đến đơn thuốc của bạn nữa trong các câu trả lời tiếp theo.\n\n"
        )
        prompt = _build_general_prompt(user_message)
        prefix = revoke_notice
    elif prescription_context:
        prescription_block = _format_prescription_block(prescription_context)
        prompt = _build_prescription_prompt(user_message, prescription_block)
        prefix = ""
    else:
        prompt = _build_general_prompt(user_message)
        prefix = ""

    models_to_try = [
        "gemini-3.1-flash-lite",
    ]
    import httpx

    # Xây dựng parts cho Gemini API (Text + Multimodal Image nếu có)
    parts = []
    if prompt:
        parts.append({"text": prompt})
        
    if image_data:
        b64_data, mime = _parse_image_data(image_data, image_mime_type)
        parts.append({
            "inline_data": {
                "mime_type": mime,
                "data": b64_data
            }
        })

    for model in models_to_try:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
        payload = {
            "contents": [{"parts": parts}],
            "generationConfig": {"maxOutputTokens": 2048, "temperature": 0.3}
        }
        try:
            async with httpx.AsyncClient(timeout=20.0) as client:
                response = await client.post(url, json=payload)
                if response.status_code == 200:
                    data = response.json()
                    answer = data["candidates"][0]["content"]["parts"][0]["text"].strip()
                    return prefix + answer + DISCLAIMER
                else:
                    print(f"[Gemini Consult] Model '{model}' trả về HTTP {response.status_code}: {response.text[:300]}")
        except Exception as e:
            print(f"[Gemini Consult] Lỗi kết nối model '{model}': {e}")

    return (
        "⚠️ Không thể kết nối đến dịch vụ AI tư vấn lúc này (Lỗi kết nối API).\n"
        "Vui lòng thử lại sau hoặc liên hệ trực tiếp phòng khám để được bác sĩ/dược sĩ hỗ trợ."
    )


# ─── Entry point ─────────────────────────────────────────────────────────────

async def build_response(
    intent_result: IntentResult,
    db: Session,
    user_message: str = "",
    prescription_context: list | None = None,
    revoke_prescription_access: bool = False,
    image_data: str | None = None,
    image_mime_type: str | None = None,
) -> str:
    """
    Entry point duy nhất để soạn câu trả lời — được gọi từ main.py.
    """
    return await generate_ai_consultation(
        user_message,
        prescription_context=prescription_context,
        revoke_prescription_access=revoke_prescription_access,
        image_data=image_data,
        image_mime_type=image_mime_type,
    )
