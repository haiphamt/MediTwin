from __future__ import annotations

import logging
from datetime import date, datetime, timedelta
from typing import Optional
from zoneinfo import ZoneInfo
from sqlalchemy.orm import Session

from app.modules.medication.models import ScheduleRule
from app.modules.medication.schedule_service import expand_occurrences_for_rule, VIETNAM_TZ

logger = logging.getLogger(__name__)


def run_schedule_expander(
    db: Session,
    start_date: Optional[date] = None,
    days: int = 7
) -> int:
    """
    Background worker định kỳ quét toàn bộ schedule_rules đang hoạt động
    và sinh trước cữ thuốc (dose_occurrences) cho 7 ngày tới (BR-REM-001).
    Hoàn toàn Idempotent: chạy nhiều lần không làm trùng lặp cữ thuốc.
    """
    if start_date is None:
        start_date = datetime.now(VIETNAM_TZ).date()

    end_horizon = start_date + timedelta(days=days)

    # Tìm các rule đang active, chưa xóa, và có hiệu lực giao thoa với khoảng [start_date, end_horizon]
    active_rules = (
        db.query(ScheduleRule)
        .filter(
            ScheduleRule.status == "active",
            ScheduleRule.deleted_at.is_(None),
            ScheduleRule.start_date <= end_horizon,
        )
        .all()
    )

    # Lọc tiếp end_date nếu có
    valid_rules = [
        r for r in active_rules
        if r.end_date is None or r.end_date >= start_date
    ]

    total_created = 0
    for rule in valid_rules:
        created = expand_occurrences_for_rule(db, rule, start_from=start_date, days=days)
        total_created += len(created)

    if total_created > 0:
        db.commit()
        logger.info(f"[ScheduleExpander] Đã sinh {total_created} cữ thuốc mới cho {len(valid_rules)} quy tắc lịch.")
    else:
        logger.debug(f"[ScheduleExpander] Không có cữ thuốc mới cần sinh cho {len(valid_rules)} quy tắc.")

    return total_created
