from uuid import UUID

from fastapi import HTTPException, Request
from sqlalchemy import event, text
from sqlalchemy.exc import IntegrityError

from app.core.config import settings
from app.core.database import SessionLocal


def identity_from_connection(connection):
    """Only an authentication middleware may supply state.user_id in production."""
    authorization = connection.headers.get("Authorization", "")
    token = authorization[7:].strip() if authorization.lower().startswith("bearer ") else None
    # Browser WebSocket APIs cannot set Authorization; the JWT is still fully verified.
    if connection.scope.get("type") == "websocket" and not token:
        protocols = connection.headers.get("Sec-WebSocket-Protocol", "").split(",")
        token = next((p.strip()[7:] for p in protocols if p.strip().startswith("bearer.")), None)
    if token:
        from app.modules.auth.dependencies import auth_session_factory
        from app.modules.auth.service import authenticate_access_token, decode_access_token
        with auth_session_factory()() as db:
            user = authenticate_access_token(token, db)
            connection.state.user_id = str(user.id)
            connection.state.access_token = token
            connection.state.token_exp = decode_access_token(token)["exp"]
            return str(user.id)
    user_id = getattr(connection.state, "user_id", None)
    if not user_id and settings.COMMUNITY_ALLOW_DEV_IDENTITY:
        user_id = connection.headers.get("X-User-Id") or connection.query_params.get("user_id")
    try:
        return str(UUID(str(user_id)))
    except (ValueError, TypeError, AttributeError):
        raise HTTPException(401, "Vui lòng đăng nhập để sử dụng cộng đồng.")


def open_session(user_id, request_id=None):
    session = SessionLocal()
    session.info["community_user_id"] = user_id

    # A commit starts a new transaction; restore RLS/audit context each time.
    def context_after_begin(session, transaction, connection):
        if connection.dialect.name == "postgresql":
            connection.execute(text("SELECT set_config('app.user_id', :uid, true), set_config('app.request_id', :rid, true)"),
                               {"uid": user_id, "rid": request_id or "community"})

    event.listen(session, "after_begin", context_after_begin)
    return session


def community_db(request: Request):
    session = open_session(identity_from_connection(request), request.headers.get("X-Request-Id"))
    try:
        yield session
    except IntegrityError:
        session.rollback()
        raise HTTPException(409, "Dữ liệu vừa được cập nhật. Vui lòng tải lại và thử lại.")
    except Exception:
        session.rollback()
        raise
    finally:
        session.close()
