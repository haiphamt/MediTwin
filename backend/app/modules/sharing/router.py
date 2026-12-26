import hashlib
import secrets
from datetime import datetime, timedelta, timezone
from decimal import Decimal
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import Field, StringConstraints
from sqlalchemy import func, or_, text
from sqlalchemy.exc import IntegrityError, ProgrammingError

from app.core.database import get_db
from app.core.schemas import CoreApiSchema, api_success
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.identity.models import User
from app.modules.identity.router import self_profile
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.notification.policy import utc
from app.modules.sharing.models import (CaregiverGrant, Family, FamilyInvitation, FamilyMember,
                                        ProfileShare)

router = APIRouter(prefix='/family', tags=['Family and shared cabinet'])
FamilyName = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]
ItemName = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=160)]
ItemUnit = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=50)]
STOCK_LIMIT = 999999999
InviteAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'


class CreateFamily(CoreApiSchema):
    family_name: FamilyName


class InviteInput(CoreApiSchema):
    invitee_email: Annotated[str, StringConstraints(strip_whitespace=True, to_lower=True, max_length=254,
                                                   pattern=r'^[^\s@]+@[^\s@]+\.[^\s@]+$')]


class AcceptInput(CoreApiSchema):
    invitation_code: Annotated[str, StringConstraints(strip_whitespace=True, to_upper=True, min_length=6, max_length=6,
                                                      pattern=r'^[A-Za-z2-9]{6}$')]


class ItemInput(CoreApiSchema):
    name: ItemName
    unit: ItemUnit


class NewItem(ItemInput):
    quantity: Decimal = Field(default=Decimal(0), ge=0, le=STOCK_LIMIT, decimal_places=3)


class StockChange(CoreApiSchema):
    delta: Decimal = Field(ge=-STOCK_LIMIT, le=STOCK_LIMIT, decimal_places=3)


def is_postgres(db):
    return db.get_bind().dialect.name == 'postgresql'


def membership(db, family_id, user_id, *, lock=False, manage=False):
    query = db.query(Family, FamilyMember).join(FamilyMember, FamilyMember.family_id == Family.id).filter(
        Family.id == str(family_id), Family.deleted_at.is_(None),
        FamilyMember.user_id == user_id, FamilyMember.left_at.is_(None),
    )
    row = query.first()
    if not row:
        raise HTTPException(404, 'Không tìm thấy nhóm gia đình.')
    family, member = row
    if manage and member.member_role != 'manager':
        raise HTTPException(403, 'Chỉ quản lý gia đình được thực hiện thao tác này.')
    if lock:
        row = query.with_for_update(of=Family).populate_existing().first()
        if row is None:
            raise HTTPException(404, 'Không tìm thấy nhóm gia đình.')
        family, member = row
        if manage and member.member_role != 'manager':
            raise HTTPException(403, 'Chỉ quản lý gia đình được thực hiện thao tác này.')
    return family, member


def active_members(db, family_id):
    return db.query(FamilyMember).filter_by(family_id=family_id, left_at=None)


def member_names(db, family_id):
    if is_postgres(db):
        rows = db.execute(text('SELECT * FROM sharing.family_member_names(CAST(:family AS uuid))'),
                          {'family': family_id}).tuples().all()
        return {str(key): name for key, name in rows}
    return dict(db.query(FamilyMember.id, User.display_name).join(User, User.id == FamilyMember.user_id)
                .filter(FamilyMember.family_id == family_id, User.status == 'active').all())


def my_caregivers(db, user_id):
    rows = db.query(CaregiverGrant.caregiver_user_id).join(Profile, Profile.id == CaregiverGrant.profile_id).filter(
        Profile.owner_user_id == user_id, Profile.profile_type == 'self', Profile.deleted_at.is_(None),
        CaregiverGrant.revoked_at.is_(None))
    return {row.caregiver_user_id for row in rows}


def revoke_orphaned_care(db, user_ids):
    """SQLite counterpart of the system_0008 trigger."""
    db.flush()
    rows = db.query(CaregiverGrant, Profile.owner_user_id).join(Profile, Profile.id == CaregiverGrant.profile_id).filter(
        CaregiverGrant.revoked_at.is_(None),
        or_(CaregiverGrant.caregiver_user_id.in_(user_ids), Profile.owner_user_id.in_(user_ids))).all()
    for grant, owner_id in rows:
        owner_families = db.query(FamilyMember.family_id).filter_by(user_id=owner_id, left_at=None)
        if not db.query(FamilyMember.id).filter(FamilyMember.user_id == grant.caregiver_user_id,
                FamilyMember.left_at.is_(None), FamilyMember.family_id.in_(owner_families)).first():
            grant.revoked_at = datetime.now(timezone.utc)


def family_data(family, member, total):
    return {'id': family.id, 'name': family.name, 'memberCount': total,
            'role': member.member_role, 'canDisband': family.created_by_user_id == member.user_id}


@router.get('')
def list_families(user=Depends(authenticated_user), db=Depends(get_db)):
    my_rows = db.query(Family, FamilyMember).join(FamilyMember, FamilyMember.family_id == Family.id).filter(
        Family.deleted_at.is_(None), FamilyMember.user_id == user.id, FamilyMember.left_at.is_(None),
    ).order_by(Family.name, Family.id).all()
    if not my_rows:
        return api_success([])
    counts = dict(db.query(FamilyMember.family_id, func.count(FamilyMember.id)).filter(
        FamilyMember.family_id.in_([f.id for f, _ in my_rows]), FamilyMember.left_at.is_(None),
    ).group_by(FamilyMember.family_id).all())
    return api_success([family_data(f, m, counts.get(f.id, 0)) for f, m in my_rows])


@router.post('', status_code=201)
def create_family(body: CreateFamily, user=Depends(authenticated_user), db=Depends(get_db)):
    family = Family(name=body.family_name, created_by_user_id=user.id)
    db.add(family)
    db.flush()
    member = FamilyMember(family_id=family.id, user_id=user.id, member_role='manager')
    db.add(member)
    # Cabinet RLS evaluates active membership at insertion time.
    db.flush()
    cabinet = Cabinet(name='Tủ thuốc chung', cabinet_type='family', family_id=family.id)
    db.add(cabinet)
    db.flush()
    data = dict(family_data(family, member, 1), familyID=family.id, sharedCabinetID=cabinet.id)
    db.commit()
    return api_success(data)


@router.get('/{family_id}/members')
def list_members(family_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    family, _ = membership(db, family_id, user.id)
    names = member_names(db, family.id)
    members = active_members(db, family.id).order_by(FamilyMember.joined_at, FamilyMember.id).all()
    caregivers = my_caregivers(db, user.id)
    return api_success([{'id': m.id, 'name': names.get(m.id, 'Thành viên'),
                         'role': m.member_role, 'isMe': m.user_id == user.id,
                         'isCreator': m.user_id == family.created_by_user_id,
                         'isMyCaregiver': m.user_id in caregivers} for m in members])


def set_caregiver(db, family_id, member_id, user, enabled):
    """Only the person being cared for decides, and only about their own profile."""
    family, _ = membership(db, family_id, user.id)
    member = active_members(db, family.id).filter_by(id=str(member_id)).first()
    if member is None:
        raise HTTPException(404, 'Không tìm thấy thành viên.')
    if member.user_id == user.id:
        raise HTTPException(422, 'Hãy chọn một người thân khác trong gia đình.')
    profile = self_profile(db, user)
    if is_postgres(db):
        changed = db.execute(
            text('SELECT sharing.set_family_caregiver(CAST(:family AS uuid), CAST(:member AS uuid), :enabled)'),
            {'family': family.id, 'member': member.id, 'enabled': enabled}).scalar()
        if not changed:
            raise HTTPException(404, 'Không tìm thấy thành viên.')
    else:
        grant = db.query(CaregiverGrant).filter_by(
            profile_id=profile.id, caregiver_user_id=member.user_id, revoked_at=None).first()
        if enabled and grant is None:
            db.add(CaregiverGrant(profile_id=profile.id, caregiver_user_id=member.user_id,
                                  can_manage=False, granted_by_user_id=user.id))
        elif not enabled and grant is not None:
            grant.revoked_at = datetime.now(timezone.utc)
    db.commit()
    return api_success()


@router.put('/{family_id}/members/{member_id}/caregiver')
def grant_caregiver(family_id: UUID, member_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return set_caregiver(db, family_id, member_id, user, True)


@router.delete('/{family_id}/members/{member_id}/caregiver')
def revoke_caregiver(family_id: UUID, member_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return set_caregiver(db, family_id, member_id, user, False)


@router.post('/{family_id}/invitations', status_code=201)
def invite_member(family_id: UUID, body: InviteInput, user=Depends(authenticated_user), db=Depends(get_db)):
    family, _ = membership(db, family_id, user.id, lock=True, manage=True)
    if body.invitee_email == user.email.casefold():
        raise HTTPException(422, 'Hãy nhập email của người được mời.')
    expires_at = datetime.now(timezone.utc) + timedelta(days=7)
    for _ in range(3):
        code = ''.join(secrets.choice(InviteAlphabet) for _ in range(6))
        digest = hashlib.sha256(code.encode()).hexdigest()
        try:
            with db.begin_nested():
                db.add(FamilyInvitation(family_id=family.id, invited_by_user_id=user.id,
                                        invitee_email=body.invitee_email, invite_code_hash=digest, expires_at=expires_at))
                db.flush()
        except IntegrityError:
            continue
        db.commit()
        return api_success({'invitationCode': code, 'expiresAt': expires_at})
    raise HTTPException(503, 'Chưa tạo được mã mời. Vui lòng thử lại.')


@router.post('/invitations/accept')
def accept_invitation(body: AcceptInput, user=Depends(authenticated_user), db=Depends(get_db)):
    digest = hashlib.sha256(body.invitation_code.encode()).hexdigest()
    if is_postgres(db):
        family_id = db.execute(text('SELECT sharing.accept_family_invitation(:digest)'), {'digest': digest}).scalar()
    else:
        invitation = db.query(FamilyInvitation).filter_by(invite_code_hash=digest, invitee_email=user.email.casefold()).first()
        family = db.get(Family, invitation.family_id) if invitation else None
        family_id = None
        if family and family.deleted_at is None:
            existing = active_members(db, family.id).filter_by(user_id=user.id).first()
            now = datetime.now(timezone.utc)
            if invitation.status == 'pending' and utc(invitation.expires_at) > now:
                if existing is None:
                    db.add(FamilyMember(family_id=family.id, user_id=user.id, member_role='member'))
                invitation.status = 'accepted'
                invitation.accepted_by_user_id = user.id
                invitation.accepted_at = now
                family_id = family.id
            elif invitation.status == 'accepted' and invitation.accepted_by_user_id == user.id and existing:
                family_id = family.id
    if family_id is None:
        raise HTTPException(404, 'Mã mời không hợp lệ, đã hết hạn hoặc không dành cho tài khoản này.')
    db.commit()
    return api_success({'familyId': str(family_id)})


@router.delete('/{family_id}/members/{member_id}')
def remove_member(family_id: UUID, member_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    family, _ = membership(db, family_id, user.id, lock=True, manage=True)
    member = active_members(db, family.id).filter_by(id=str(member_id)).first()
    if member is None:
        raise HTTPException(404, 'Không tìm thấy thành viên.')
    if member.user_id in {user.id, family.created_by_user_id}:
        raise HTTPException(403, 'Không thể xóa thành viên này.')
    member.left_at = datetime.now(timezone.utc)
    if not is_postgres(db):
        revoke_orphaned_care(db, [member.user_id])
    db.commit()
    return api_success()


def exit_family(db, family_id, user, disband):
    family, member = membership(db, family_id, user.id)
    if disband != (family.created_by_user_id == user.id):
        raise HTTPException(403, 'Thao tác không phù hợp với vai trò của bạn.')
    if is_postgres(db):
        changed = db.execute(text('SELECT sharing.exit_family(CAST(:family AS uuid), :disband)'),
                             {'family': family.id, 'disband': disband}).scalar()
        if not changed:
            raise HTTPException(404, 'Không tìm thấy nhóm gia đình.')
    else:
        now = datetime.now(timezone.utc)
        leaving = [m.user_id for m in active_members(db, family.id)] if disband else [user.id]
        if disband:
            family.deleted_at = now
            active_members(db, family.id).update({'left_at': now})
            db.query(Cabinet).filter_by(family_id=family.id, deleted_at=None).update({'deleted_at': now})
            db.query(ProfileShare).filter_by(grantee_family_id=family.id, revoked_at=None).update({'revoked_at': now})
        else:
            member.left_at = now
        revoke_orphaned_care(db, leaving)
    db.commit()
    return api_success()


@router.delete('/{family_id}')
def disband_family(family_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return exit_family(db, family_id, user, True)


@router.delete('/{family_id}/membership')
def leave_family(family_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    return exit_family(db, family_id, user, False)


def family_cabinet(db, family_id, user_id):
    family, _ = membership(db, family_id, user_id)
    cabinet = db.query(Cabinet).filter_by(family_id=family.id, cabinet_type='family', deleted_at=None).first()
    if cabinet is None:
        raise HTTPException(404, 'Không tìm thấy tủ thuốc chung.')
    return cabinet


def cabinet_item(db, cabinet, item_id, *, lock=False):
    query = db.query(StockLot).filter_by(id=str(item_id), cabinet_id=cabinet.id, deleted_at=None)
    item = (query.with_for_update() if lock else query).first()
    if item is None:
        raise HTTPException(404, 'Không tìm thấy thuốc trong tủ chung.')
    return item


def stock_total(db, item):
    return db.query(func.coalesce(func.sum(StockMovement.quantity_delta), 0)).filter_by(stock_lot_id=item.id).scalar()


def item_data(item, quantity):
    return {'id': item.id, 'name': item.drug_name_snapshot, 'unit': item.unit, 'quantity': float(quantity)}


def record_movement(db, item, delta, user, request, reason):
    if not delta:
        return stock_total(db, item)
    if is_postgres(db):
        try:
            return db.execute(text('SELECT inventory.record_family_movement(CAST(:lot AS uuid), :delta, :reason)'),
                              {'lot': item.id, 'delta': delta, 'reason': reason}).scalar_one()
        except IntegrityError:
            db.rollback()
            raise HTTPException(422, 'Số lượng tồn kho không hợp lệ.') from None
        except ProgrammingError as exc:
            if getattr(exc.orig, 'sqlstate', None) != '42501':
                raise
            db.rollback()
            raise HTTPException(403, 'Bạn không còn quyền cập nhật tủ thuốc này.') from None
    total = stock_total(db, item) + delta
    if not 0 <= total <= STOCK_LIMIT:
        raise HTTPException(422, 'Số lượng tồn kho không hợp lệ.')
    db.add(StockMovement(stock_lot_id=item.id, movement_type='adjust', quantity_delta=delta,
                         recorded_by_user_id=user.id, device_id=request.state.device_id, reason=reason))
    return total


@router.get('/{family_id}/cabinet/items')
def list_items(family_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    cabinet = family_cabinet(db, family_id, user.id)
    totals = db.query(StockMovement.stock_lot_id.label('lot_id'), func.sum(StockMovement.quantity_delta).label('quantity')) \
        .join(StockLot, StockLot.id == StockMovement.stock_lot_id).filter(StockLot.cabinet_id == cabinet.id) \
        .group_by(StockMovement.stock_lot_id).subquery()
    rows = db.query(StockLot, func.coalesce(totals.c.quantity, 0)).outerjoin(totals, totals.c.lot_id == StockLot.id) \
        .filter(StockLot.cabinet_id == cabinet.id, StockLot.deleted_at.is_(None)).order_by(StockLot.drug_name_snapshot, StockLot.id).all()
    return api_success([item_data(item, quantity) for item, quantity in rows])


@router.post('/{family_id}/cabinet/items', status_code=201)
def add_item(family_id: UUID, body: NewItem, request: Request, user=Depends(authenticated_user), db=Depends(get_db)):
    cabinet = family_cabinet(db, family_id, user.id)
    item = StockLot(cabinet_id=cabinet.id, drug_name_snapshot=body.name, unit=body.unit,
                    is_custom_drug=True, source_type='self_purchased')
    db.add(item)
    db.flush()
    data = item_data(item, record_movement(db, item, body.quantity, user, request, 'Thêm thuốc'))
    db.commit()
    return api_success(data)


@router.patch('/{family_id}/cabinet/items/{item_id}')
def rename_item(family_id: UUID, item_id: UUID, body: ItemInput, user=Depends(authenticated_user), db=Depends(get_db)):
    item = cabinet_item(db, family_cabinet(db, family_id, user.id), item_id, lock=True)
    item.drug_name_snapshot, item.unit = body.name, body.unit
    data = item_data(item, stock_total(db, item))
    db.commit()
    return api_success(data)


@router.patch('/{family_id}/cabinet/items/{item_id}/stock')
def adjust_item(family_id: UUID, item_id: UUID, body: StockChange, request: Request,
                user=Depends(authenticated_user), db=Depends(get_db)):
    item = cabinet_item(db, family_cabinet(db, family_id, user.id), item_id, lock=True)
    data = item_data(item, record_movement(db, item, body.delta, user, request, 'Điều chỉnh tồn kho'))
    db.commit()
    return api_success(data)


@router.delete('/{family_id}/cabinet/items/{item_id}')
def delete_item(family_id: UUID, item_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    item = cabinet_item(db, family_cabinet(db, family_id, user.id), item_id, lock=True)
    item.deleted_at = datetime.now(timezone.utc)
    db.commit()
    return api_success()


@router.get('/{family_id}/cabinet/items/{item_id}/history')
def item_history(family_id: UUID, item_id: UUID, user=Depends(authenticated_user), db=Depends(get_db)):
    cabinet = family_cabinet(db, family_id, user.id)
    item = cabinet_item(db, cabinet, item_id)
    names = member_names(db, cabinet.family_id)
    members = db.query(FamilyMember.id, FamilyMember.user_id).filter_by(family_id=cabinet.family_id).all()
    actors = {user_id: names[member_id] for member_id, user_id in members if member_id in names}
    changes = db.query(StockMovement).filter_by(stock_lot_id=item.id).order_by(
        StockMovement.created_at.desc(), StockMovement.id.desc(),
    ).all()
    return api_success([{'actor': actors.get(change.recorded_by_user_id, 'Thành viên'),
                         'delta': float(change.quantity_delta), 'createdAt': utc(change.created_at),
                         'reason': change.reason or 'Điều chỉnh tồn kho'} for change in changes])
