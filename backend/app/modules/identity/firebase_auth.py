"""Compatibility import: MediTwin sessions only. Firebase is FCM only."""
from dataclasses import dataclass
from fastapi import Depends, Request
from app.core.database import get_db
from app.core.session_context import set_transaction_context
from app.modules.auth.dependencies import get_current_user
from app.modules.auth.service import decode_access_token

@dataclass(frozen=True)
class AuthenticatedAccount:
    id: str
    email: str
    display_name: str
    role: str
    status: str

def authenticated_user(request: Request, db=Depends(get_db), user=Depends(get_current_user)):
    claims = decode_access_token(request.headers['Authorization'][7:].strip())
    request.state.user_id = user.id
    request.state.device_id = claims['sid']
    set_transaction_context(db, user_id=user.id, device_id=claims['sid'])
    return AuthenticatedAccount(user.id, user.email, user.display_name, user.role, user.status)
