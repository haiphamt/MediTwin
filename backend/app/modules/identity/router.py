from uuid import uuid5, NAMESPACE_URL

from fastapi import APIRouter, Depends, Request
from sqlalchemy.exc import IntegrityError
from app.core.database import get_db
from app.core.schemas import api_success
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.identity.models import User

router = APIRouter(prefix='/auth', tags=['Authentication'])


def self_profile(db, user, *, lock=False):
    query = db.query(Profile).filter(Profile.owner_user_id == user.id,
        Profile.profile_type == 'self', Profile.deleted_at.is_(None))
    if lock:
        query = query.with_for_update()
    profile = query.first()
    if not profile:
        profile = Profile(id=str(uuid5(NAMESPACE_URL, f'meditwin:profile:{user.id}')),
                          owner_user_id=user.id, profile_type='self', display_name=user.display_name)
        try:
            with db.begin_nested():
                db.add(profile)
                db.flush()
        except IntegrityError:
            profile = query.first()
            if profile is None:
                raise
    return profile


def _mobile_profile(db, user):
    profile = self_profile(db, user)
    data = {'userID': user.id, 'profileID': profile.id,
                        'fullName': user.display_name, 'email': user.email,
                        'role': user.role, 'status': user.status}
    return data


@router.post('/mobile-profile')
def mobile_profile(user=Depends(authenticated_user), db=Depends(get_db)):
    data = _mobile_profile(db, user)
    db.commit()
    return api_success(data)
