from __future__ import annotations

import uuid
from contextlib import contextmanager
from typing import Generator, Optional
from uuid import UUID

from fastapi import Request
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import SessionLocal


def set_transaction_context(
    session: Session,
    user_id: Optional[str | UUID] = None,
    device_id: Optional[str | UUID] = None,
    request_id: Optional[str] = None,
    role: str = "app",
) -> None:
    """Thiết lập Session/Transaction Context (RLS + Audit context).
    
    Trên PostgreSQL:
    - Nếu role='worker': chuyển role sang meditwin_system_worker.
    - Thiết lập app.user_id, app.device_id, app.request_id qua set_config (local scope).
    Trên SQLite:
    - Bỏ qua an toàn mà không sinh lỗi.
    """
    is_sqlite = "sqlite" in settings.DATABASE_URL.lower()
    if is_sqlite:
        return

    req_id = request_id or str(uuid.uuid4())
    
    if role == "worker":
        # Role dành riêng cho tác vụ ngầm hệ thống (chốt missed, outbox dispatcher)
        session.execute(text("SET LOCAL ROLE meditwin_system_worker;"))
        if user_id:
            session.execute(
                text("SELECT set_config('app.user_id', :uid, true);"),
                {"uid": str(user_id)},
            )
        if device_id:
            session.execute(
                text("SELECT set_config('app.device_id', :did, true);"),
                {"did": str(device_id)},
            )
        session.execute(
            text("SELECT set_config('app.request_id', :req_id, true);"),
            {"req_id": f"worker-{req_id}"},
        )
    else:
        session.execute(text('SET LOCAL ROLE meditwin_system_app;'))
        if user_id:
            session.execute(
                text("SELECT set_config('app.user_id', :uid, true);"),
                {"uid": str(user_id)},
            )
        if device_id:
            session.execute(
                text("SELECT set_config('app.device_id', :did, true);"),
                {"did": str(device_id)},
            )
        session.execute(
            text("SELECT set_config('app.request_id', :req_id, true);"),
            {"req_id": req_id},
        )


@contextmanager
def system_session_scope(
    actor_user_id: Optional[str | UUID] = None,
    device_id: Optional[str | UUID] = None,
    request_id: Optional[str] = None,
    role: str = "app",
) -> Generator[Session, None, None]:
    """Context Manager cho background workers, scripts hoặc CLI tasks."""
    session: Session = SessionLocal()
    try:
        set_transaction_context(
            session=session,
            user_id=actor_user_id,
            device_id=device_id,
            request_id=request_id,
            role=role,
        )
        yield session
        session.commit()
    except Exception:
        session.rollback()
        raise
    finally:
        session.close()


def get_db_with_context(request: Request) -> Generator[Session, None, None]:
    """FastAPI Dependency cung cấp Session kèm ngữ cảnh trích xuất từ HTTP Request."""
    session: Session = SessionLocal()
    
    # Trích xuất user_id từ request.state (auth middleware) hoặc header
    user_id = getattr(request.state, "user_id", None) or request.headers.get("X-User-Id")
    device_id = getattr(request.state, "device_id", None) or request.headers.get("X-Device-Id")
    request_id = getattr(request.state, "request_id", None) or request.headers.get("X-Request-Id") or str(uuid.uuid4())

    try:
        set_transaction_context(
            session=session,
            user_id=user_id,
            device_id=device_id,
            request_id=request_id,
            role="app",
        )
        yield session
    finally:
        session.close()
