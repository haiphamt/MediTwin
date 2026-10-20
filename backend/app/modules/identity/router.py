from uuid import uuid5, NAMESPACE_URL

from fastapi import APIRouter, Depends, Request
from app.core.database import get_db
from app.core.schemas import api_success
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import resolve_account, authenticated_user
from app.modules.identity.models import User
from app.modules.auth.dependencies import get_auth_db
from app.modules.auth.service import _start_session

router = APIRouter(prefix='/auth', tags=['Authentication'])


@router.post('/firebase-session')
def firebase_session(request: Request, db=Depends(get_db), auth_db=Depends(get_auth_db)):
    user = resolve_account(request, db, provision=True)
    data = _mobile_profile(db, user)
    db.commit()
    # Exchange the verified Firebase identity for a normal MediTwin session so
    # community, WebSockets, OCR and mobile sync share the same account.
    platform = request.headers.get('X-Client-Platform', 'android')
    if platform not in {'android', 'ios', 'web'}:
        platform = 'android'
    account = auth_db.get(User, user.id)
    tokens = _start_session(auth_db, account, platform)
    return api_success({**data, **tokens})


def _mobile_profile(db, user):
    profile = db.query(Profile).filter(Profile.owner_user_id == user.id,
        Profile.profile_type == 'self', Profile.deleted_at.is_(None)).first()
    if not profile:
        profile = Profile(id=str(uuid5(NAMESPACE_URL, f'meditwin:profile:{user.id}')),
                          owner_user_id=user.id, profile_type='self', display_name=user.display_name)
        db.add(profile)
    data = {'userID': user.id, 'profileID': profile.id,
                        'fullName': user.display_name, 'email': user.email,
                        'role': user.role, 'status': user.status}
    return data


@router.post('/mobile-profile')
def mobile_profile(user=Depends(authenticated_user), db=Depends(get_db)):
    data = _mobile_profile(db, user)
    db.commit()
    return api_success(data)
