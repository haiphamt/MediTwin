from functools import lru_cache

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.core.database import SessionLocal

bearer = HTTPBearer(auto_error=False)


@lru_cache(maxsize=1)
def auth_session_factory():
    if not settings.AUTH_DATABASE_URL:
        return SessionLocal
    engine = create_engine(settings.AUTH_DATABASE_URL, pool_pre_ping=True,
                           connect_args={"check_same_thread": False}
                           if settings.AUTH_DATABASE_URL.startswith("sqlite") else {})
    return sessionmaker(bind=engine, autoflush=False, autocommit=False)


def get_auth_db():
    db = auth_session_factory()()
    try:
        yield db
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer),
                     db=Depends(get_auth_db)):
    from app.modules.auth.service import authenticate_access_token
    if not credentials or credentials.scheme.lower() != "bearer":
        raise HTTPException(401, "Vui lòng đăng nhập.", headers={"WWW-Authenticate": "Bearer"})
    return authenticate_access_token(credentials.credentials, db)
