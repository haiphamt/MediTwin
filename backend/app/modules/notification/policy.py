"""Recipient selection shared by enqueue and delivery. Never trust client role flags."""
from datetime import datetime, timezone

from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.sharing.models import CaregiverGrant, Family, FamilyMember, ProfileShare


def utc(value):
    return value.replace(tzinfo=timezone.utc) if value.tzinfo is None else value.astimezone(timezone.utc)


def caregiver_recipients(db, profile_id, now=None):
    now = utc(now or datetime.now(timezone.utc))
    profile = db.query(Profile).filter(Profile.id == profile_id, Profile.deleted_at.is_(None)).first()
    if not profile:
        return set()
    recipients = {
        g.caregiver_user_id for g in db.query(CaregiverGrant).filter(
            CaregiverGrant.profile_id == profile_id, CaregiverGrant.revoked_at.is_(None)
        ).all()
    }
    family_ids = {profile.family_id} if profile.family_id else set()
    for share in db.query(ProfileShare).filter(
        ProfileShare.profile_id == profile_id, ProfileShare.can_view.is_(True),
        ProfileShare.can_manage.is_(True), ProfileShare.revoked_at.is_(None)
    ).all():
        if share.expires_at and utc(share.expires_at) <= now:
            continue
        if share.grantee_user_id:
            recipients.add(share.grantee_user_id)
        if share.grantee_family_id:
            family_ids.add(share.grantee_family_id)
    if family_ids:
        recipients.update(m.user_id for m in db.query(FamilyMember).join(
            Family, Family.id == FamilyMember.family_id
        ).filter(
            FamilyMember.family_id.in_(family_ids), FamilyMember.left_at.is_(None),
            FamilyMember.member_role.in_(["manager", "caregiver"]), Family.deleted_at.is_(None)
        ).all())
    return {u.id for u in db.query(User).filter(
        User.id.in_(recipients), User.status == "active", User.deleted_at.is_(None)
    ).all()}


def is_authorized(db, item, now=None):
    user = db.query(User).filter(
        User.id == item.recipient_user_id, User.status == "active", User.deleted_at.is_(None)
    ).first()
    if not user:
        return False
    if not item.profile_id:
        return True
    profile = db.query(Profile).filter(Profile.id == item.profile_id, Profile.deleted_at.is_(None)).first()
    if not profile:
        return False
    if item.notification_type == "caregiver_alert":
        return item.recipient_user_id in caregiver_recipients(db, item.profile_id, now)
    if profile.owner_user_id == item.recipient_user_id and profile.profile_type == "self":
        return True
    if item.notification_type in {"dose_reminder", "secondary_reminder", "dependent_reminder"}:
        from app.modules.notification.runtime_store import runtime_store
        return (item.recipient_user_id in caregiver_recipients(db, item.profile_id, now)
                and runtime_store.reminders_enabled(item.recipient_user_id, item.profile_id))
    return False
