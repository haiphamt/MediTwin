from datetime import datetime, timezone, timedelta
from uuid import UUID, uuid4

from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import BaseModel, Field

from app.core.database import get_db
from app.core.schemas import api_success
from app.core.fcm import fcm_client
from app.core.session_context import set_transaction_context
from app.modules.identity.models import Device, User
from app.modules.notification.policy import caregiver_recipients
from app.modules.health.models import Profile
from app.modules.notification.runtime_store import runtime_store

router = APIRouter(tags=["Notifications"])


from app.modules.identity.firebase_auth import authenticated_user


class ConnectionTest(BaseModel):
    delaySeconds: int = Field(default=15, ge=0, le=30)


@router.post('/notifications/test')
def test_connection(body: ConnectionTest, user=Depends(authenticated_user), db=Depends(get_db)):
    from app.workers.outbox_consumer import enqueue_notification
    profile = db.query(Profile).filter(Profile.owner_user_id == user.id, Profile.profile_type == 'self', Profile.deleted_at.is_(None)).first()
    if not profile:
        raise HTTPException(404, 'Personal profile not found')
    profile_id = profile.id
    set_transaction_context(db, user_id=user.id, role='worker')
    item = enqueue_notification(db, user.id, 'connection_test', f'connection_test:{uuid4()}',
        {'title': 'MediTwin — kiểm tra kết nối', 'body': 'Thông báo thử từ máy chủ qua Firebase đã đến thiết bị của bạn.'}, profile_id=profile_id)
    item.available_at = datetime.now(timezone.utc) + timedelta(seconds=body.delaySeconds)
    data = {'notificationId': item.id, 'queued': True}
    db.commit()
    return api_success(data)


class RegisterDevice(BaseModel):
    deviceId: UUID
    token: str = Field(min_length=20, max_length=4096)
    platform: str = Field(pattern="^(android|ios)$")


@router.post("/devices/push-token")
def register_device(body: RegisterDevice, request: Request, user=Depends(authenticated_user), db=Depends(get_db)):
    # The session's server-created device is also the push registration identity.
    # Never create/reassign/revive a caller-selected device (JWT sid uses this row).
    if str(body.deviceId) != request.state.device_id:
        raise HTTPException(403, "Current MediTwin session device required")
    device = db.query(Device).filter(Device.id == str(body.deviceId), Device.user_id == user.id,
                                    Device.revoked_at.is_(None)).first()
    if not device:
        raise HTTPException(403, "Active session device required")
    try:
        digest = runtime_store.save_token(body.token)
    except Exception:
        raise HTTPException(503, "Encrypted push token store unavailable")
    device.push_token_hash = digest
    device.last_seen_at = datetime.now(timezone.utc)
    data = {"deviceId": device.id, "userId": user.id}
    db.commit()
    return api_success(data)


@router.delete("/devices/{device_id}/push-token")
def revoke_device(device_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    device = db.query(Device).filter(Device.id == str(device_id), Device.user_id == user.id).first()
    if not device:
        raise HTTPException(404, "Device not found")
    device.push_token_hash = None
    db.commit()
    return api_success()


class ReminderOptIn(BaseModel):
    enabled: bool


@router.get('/notifications/caregiver-profiles')
def caregiver_profiles(user=Depends(authenticated_user), db=Depends(get_db)):
    profiles = []
    for profile in db.query(Profile).filter(Profile.deleted_at.is_(None)).all():
        if user.id in caregiver_recipients(db, profile.id):
            profiles.append({'profileId': profile.id, 'displayName': profile.display_name,
                'enabled': runtime_store.reminders_enabled(user.id, profile.id)})
    return api_success(profiles)


@router.patch("/profiles/{profile_id}/notification-settings")
def update_opt_in(profile_id: UUID, body: ReminderOptIn, user=Depends(authenticated_user), db=Depends(get_db)):
    if user.id not in caregiver_recipients(db, str(profile_id)):
        raise HTTPException(403, "Active caregiver access required")
    try:
        runtime_store.set_reminders_enabled(user.id, str(profile_id), body.enabled)
    except Exception:
        raise HTTPException(503, "Notification preferences store unavailable")
    return api_success({"profileId": str(profile_id), "enabled": body.enabled})
