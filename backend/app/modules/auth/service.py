import base64
import hashlib
import hmac
import secrets
import uuid
from datetime import datetime, timedelta, timezone
from pathlib import Path

import jwt
from fastapi import HTTPException
from sqlalchemy import func, select, update
from sqlalchemy.exc import IntegrityError

from app.core.config import settings
from app.modules.auth.models import AuthCredential
from app.modules.identity.models import Device, RefreshToken, User


def now():
    return datetime.now(timezone.utc)


def aware(value):
    return value.replace(tzinfo=timezone.utc) if value.tzinfo is None else value


def password_hash(password):
    salt = secrets.token_bytes(16)
    digest = hashlib.scrypt(password.encode("utf-8"), salt=salt, n=32768, r=8, p=3, dklen=32, maxmem=64 * 1024 * 1024)
    return "scrypt$32768$8$3$" + base64.b64encode(salt).decode() + "$" + base64.b64encode(digest).decode()


def verify_password(password, encoded):
    try:
        method, n, r, p, salt, expected = encoded.split("$")
        # Parameters are fixed; corrupted database values cannot demand unbounded work.
        if (method, n, r, p) != ("scrypt", "32768", "8", "3"):
            return False
        digest = hashlib.scrypt(password.encode("utf-8"), salt=base64.b64decode(salt, validate=True),
                                n=32768, r=8, p=3, dklen=32, maxmem=64 * 1024 * 1024)
        return hmac.compare_digest(digest, base64.b64decode(expected, validate=True))
    except (ValueError, TypeError):
        return False


# Equal work for unknown email and incorrect password, without storing any account.
_DUMMY_HASH = password_hash(secrets.token_urlsafe(32))


def signing_key():
    key = settings.JWT_SECRET
    if not key:
        try:
            key = Path(settings.JWT_SECRET_FILE).read_text(encoding="utf-8").strip()
        except OSError:
            raise HTTPException(503, "Chưa cấu hình khóa đăng nhập. Quản trị viên cần khởi tạo JWT_SECRET.")
    if len(key.encode("utf-8")) < 32:
        raise HTTPException(503, "Khóa đăng nhập phải có ít nhất 32 byte.")
    return key


def unauthorized(message="Phiên đăng nhập không hợp lệ hoặc đã hết hạn."):
    return HTTPException(401, message, headers={"WWW-Authenticate": "Bearer"})


def decode_access_token(token):
    try:
        claims = jwt.decode(token, signing_key(), algorithms=["HS256"], issuer=settings.JWT_ISSUER,
                            options={"require": ["sub", "sid", "iat", "exp", "iss", "jti", "type"]})
        if claims["type"] != "access":
            raise ValueError("Wrong token type")
        uuid.UUID(claims["sub"])
        uuid.UUID(claims["sid"])
        return claims
    except (jwt.PyJWTError, ValueError, TypeError, AttributeError):
        raise unauthorized()


def active_user(user):
    if not user or user.status != "active" or user.deleted_at is not None:
        raise unauthorized("Tài khoản không hoạt động hoặc đã bị khóa.")
    if user.role == 'admin' and not getattr(settings, 'ADMIN_API_ENABLED', True):
        raise HTTPException(403, 'Administrator access is disabled pending MFA review.')
    return user


def authenticate_access_token(token, db):
    claims = decode_access_token(token)
    user = active_user(db.get(User, claims["sub"], populate_existing=True))
    device = db.get(Device, claims["sid"], populate_existing=True)
    if not device or device.user_id != user.id or device.revoked_at is not None:
        raise unauthorized()
    return user


def user_data(db, user):
    verification_status = None
    if user.role == "doctor":
        from app.modules.community.models import DoctorVerification
        verification_status = db.scalar(select(DoctorVerification.status).where(
            DoctorVerification.doctor_user_id == user.id)) or "pending"
    return {"id": user.id, "email": user.email, "display_name": user.display_name,
            "role": user.role, "status": user.status, "verification_status": verification_status}


def _tokens(db, user, device):
    issued = now()
    expires = issued + timedelta(minutes=settings.JWT_ACCESS_MINUTES)
    access = jwt.encode({"sub": user.id, "sid": device.id, "iat": issued, "exp": expires,
                         "iss": settings.JWT_ISSUER, "type": "access", "jti": str(uuid.uuid4())},
                        signing_key(), algorithm="HS256")
    refresh = secrets.token_urlsafe(48)
    db.add(RefreshToken(user_id=user.id, device_id=device.id,
                        token_hash=hashlib.sha256(refresh.encode()).hexdigest(),
                        expires_at=issued + timedelta(days=settings.AUTH_REFRESH_DAYS)))
    return {"access_token": access, "refresh_token": refresh, "token_type": "bearer",
            "expires_in": settings.JWT_ACCESS_MINUTES * 60, "user": user_data(db, user)}


def _start_session(db, user, platform):
    device = Device(user_id=user.id, platform=platform, last_seen_at=now())
    db.add(device)
    db.flush()
    result = _tokens(db, user, device)
    db.commit()
    return result


def register(db, payload):
    if db.scalar(select(User.id).where(func.lower(User.email) == payload.email)):
        raise HTTPException(409, "Email đã được đăng ký.")
    user = User(email=payload.email, display_name=payload.display_name, role=payload.role, status="active")
    db.add(user)
    try:
        db.flush()
        db.add(AuthCredential(user_id=user.id, password_hash=password_hash(payload.password)))
        return _start_session(db, user, payload.platform)
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Email đã được đăng ký.")


def login(db, payload):
    user = db.scalar(select(User).where(func.lower(User.email) == payload.email))
    credential = db.scalar(select(AuthCredential).where(AuthCredential.user_id == user.id).with_for_update()) if user else None
    matches = verify_password(payload.password, credential.password_hash if credential else _DUMMY_HASH)
    if credential and credential.locked_until and aware(credential.locked_until) > now():
        raise HTTPException(429, "Đăng nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.")
    if not user or not credential or not matches:
        if credential:
            if credential.locked_until and aware(credential.locked_until) <= now():
                credential.failed_attempts = 0
            credential.failed_attempts += 1
            if credential.failed_attempts >= 5:
                credential.locked_until = now() + timedelta(minutes=15)
            db.commit()
        raise unauthorized("Email hoặc mật khẩu không đúng.")
    active_user(user)
    credential.failed_attempts = 0
    credential.locked_until = None
    return _start_session(db, user, payload.platform)


def _refresh_record(db, raw):
    digest = hashlib.sha256(raw.encode()).hexdigest()
    return db.scalar(select(RefreshToken).where(RefreshToken.token_hash == digest).with_for_update())


def _revoke_device(db, device_id):
    revoked = now()
    db.execute(update(Device).where(Device.id == device_id).values(revoked_at=revoked, push_token_hash=None))
    db.execute(update(RefreshToken).where(RefreshToken.device_id == device_id,
                                         RefreshToken.revoked_at.is_(None)).values(revoked_at=revoked))
    db.commit()


def refresh(db, raw):
    record = _refresh_record(db, raw)
    if not record:
        raise unauthorized()
    # A used refresh token indicates replay: invalidate its entire device session.
    if record.revoked_at is not None:
        _revoke_device(db, record.device_id)
        raise unauthorized("Phiên đăng nhập đã bị thu hồi. Vui lòng đăng nhập lại.")
    if aware(record.expires_at) <= now():
        _revoke_device(db, record.device_id)
        raise unauthorized()
    user = active_user(db.get(User, record.user_id, populate_existing=True))
    device = db.get(Device, record.device_id, populate_existing=True)
    if not device or device.revoked_at is not None:
        raise unauthorized()
    claimed = db.execute(update(RefreshToken).where(RefreshToken.id == record.id,
                            RefreshToken.revoked_at.is_(None)).values(revoked_at=now()))
    if claimed.rowcount != 1:
        _revoke_device(db, record.device_id)
        raise unauthorized()
    device.last_seen_at = now()
    result = _tokens(db, user, device)
    db.commit()
    return result


def logout(db, raw):
    record = _refresh_record(db, raw)
    if record:
        _revoke_device(db, record.device_id)
