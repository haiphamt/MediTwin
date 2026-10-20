"""Verified Firebase JWT -> canonical MediTwin identity; client role/id claims are ignored."""
from uuid import uuid4, uuid5, NAMESPACE_URL
from dataclasses import dataclass

from fastapi import Depends, HTTPException, Request
from sqlalchemy import func, text

from app.core.database import get_db
from app.core.fcm import fcm_client
from app.core.session_context import set_transaction_context
from app.modules.identity.models import User
from app.modules.health.models import Profile
from app.modules.auth.dependencies import get_auth_db


@dataclass(frozen=True)
class AuthenticatedAccount:
    id: str
    email: str
    display_name: str
    role: str
    status: str


def resolve_account(request, db, provision=False):
    header = request.headers.get('Authorization', '')
    if not header.startswith('Bearer '):
        raise HTTPException(401, 'Authenticated Firebase ID token required')
    if not fcm_client._initialized:
        raise HTTPException(503, 'Firebase is not configured')
    try:
        from firebase_admin import auth
        claims = auth.verify_id_token(header[7:], app=fcm_client._app, check_revoked=True, clock_skew_seconds=30)
        if not claims.get('email_verified') or not claims.get('email'):
            raise ValueError('Verified email required')
    except Exception:
        raise HTTPException(401, 'Invalid, revoked or unverified account')
    email = claims['email'].strip().lower()
    set_transaction_context(db, role='worker')
    user = db.query(User).filter(func.lower(User.email) == email, User.deleted_at.is_(None)).first()
    if user and user.status != 'active':
        raise HTTPException(403, 'Account is not active')
    if not user and provision:
        # Provision only the lowest privilege role; never accept role from a JWT custom claim or body.
        user = User(id=str(uuid4()), email=email, display_name=claims.get('name') or email.split('@')[0], role='patient')
        db.add(user)
        db.flush()
    if not user:
        raise HTTPException(401, 'Account not provisioned in MediTwin')
    account = AuthenticatedAccount(user.id, user.email, user.display_name, user.role, user.status)
    set_transaction_context(db, user_id=user.id)
    return account


def authenticated_user(request: Request, db=Depends(get_db), auth_db=Depends(get_auth_db)):
    """Accept verified MediTwin sessions and existing verified Firebase sessions."""
    import jwt
    from app.modules.auth.service import authenticate_access_token

    header = request.headers.get('Authorization', '')
    token = header[7:] if header.lower().startswith('bearer ') else ''
    try:
        algorithm = jwt.get_unverified_header(token).get('alg')
    except jwt.PyJWTError:
        raise HTTPException(401, 'Invalid or missing access token') from None
    if algorithm == 'HS256':
        user = authenticate_access_token(token, auth_db)
        set_transaction_context(db, user_id=user.id)
        return AuthenticatedAccount(user.id, user.email, user.display_name, user.role, user.status)
    return resolve_account(request, db)
