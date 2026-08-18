"""
chat_logger.py — Ghi log hội thoại chatbot

Ghi mỗi cặp câu hỏi/trả lời vào file JSON Lines (chat_log.jsonl).
Mỗi dòng là 1 JSON object hoàn chỉnh.

QUAN TRỌNG: Không ghi bất kỳ thông tin định danh cá nhân (PII) nào
(không IP, không tên bệnh nhân, không session ID).
"""

import json
import os
from datetime import datetime, timezone
from pathlib import Path


# Đường dẫn file log lấy từ biến môi trường, mặc định là ./chat_log.jsonl
LOG_PATH = Path(os.getenv("CHAT_LOG_PATH", "./chat_log.jsonl"))


def log_interaction(
    user_message: str,
    intent: str,
    matched_drug: str | None,
    reply: str,
) -> None:
    """
    Ghi một lượt hội thoại vào file log.
    
    Args:
        user_message: câu hỏi của người dùng (không chứa PII)
        intent: ý định nhận diện được ("expiry" | "usage" | "unknown" | "out_of_scope")
        matched_drug: tên thuốc đã khớp trong DB (None nếu không tìm thấy)
        reply: câu trả lời của chatbot
    """
    log_entry = {
        # Timestamp UTC để dễ xử lý sau này
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "user_message": user_message,
        "intent": intent,
        "matched_drug": matched_drug,
        # Không log toàn bộ reply để tiết kiệm dung lượng — chỉ log 200 ký tự đầu
        "reply_preview": reply[:200] if reply else "",
    }
    
    try:
        # append mode — tạo file mới nếu chưa tồn tại
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(json.dumps(log_entry, ensure_ascii=False) + "\n")
    except Exception as e:
        # Lỗi ghi log không nên làm crash chatbot
        print(f"[Logger] Không thể ghi log: {e}")
