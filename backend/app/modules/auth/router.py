from fastapi import APIRouter, Depends

from app.core.schemas import api_success
from app.modules.auth import service
from app.modules.auth.dependencies import get_auth_db, get_current_user
from app.modules.auth.schemas import LoginInput, RefreshInput, RegisterInput

router = APIRouter(prefix="/auth", tags=["Authentication"])


@router.post("/register", status_code=201)
def register(payload: RegisterInput, db=Depends(get_auth_db)):
    return api_success(service.register(db, payload))


@router.post("/login")
def login(payload: LoginInput, db=Depends(get_auth_db)):
    return api_success(service.login(db, payload))


@router.post("/refresh")
def refresh(payload: RefreshInput, db=Depends(get_auth_db)):
    return api_success(service.refresh(db, payload.refresh_token))


@router.post("/logout")
def logout(payload: RefreshInput, db=Depends(get_auth_db)):
    service.logout(db, payload.refresh_token)
    return api_success({"logged_out": True})


@router.get("/me")
def me(user=Depends(get_current_user), db=Depends(get_auth_db)):
    return api_success(service.user_data(db, user))
