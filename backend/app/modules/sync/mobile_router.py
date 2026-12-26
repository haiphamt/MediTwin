"""Authenticated personal sync. Identity and sharing grants never come from generic mutations."""
import json
from datetime import date, datetime, time, timezone
from uuid import UUID
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from sqlalchemy import Boolean, Date, DateTime, Time
from sqlalchemy.exc import IntegrityError

from app.core.database import get_db
from app.core.schemas import api_success
from app.core.session_context import set_transaction_context
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.identity.models import Device
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.medication.models import DoseOccurrence, ScheduleRule, ScheduleTime, Prescription, PrescriptionItem
from app.modules.medication.intake_service import intake_service, IntakeError
from app.modules.medication.schedule_service import expand_occurrences_for_rule
from app.modules.notification.policy import utc
from app.modules.sync.models import ClientMutation
from app.modules.sync.service import ENTITY_MODEL_REGISTRY, apply_batch_mutations, pull_changes

router = APIRouter(prefix='/sync', tags=['Authenticated mobile sync'])
ALLOWED = {'health.profiles', 'inventory.cabinets', 'inventory.stock_lots',
           'inventory.stock_movements', 'medication.prescriptions', 'medication.prescription_items',
           'medication.schedule_rules', 'medication.schedule_times', 'medication.dose_occurrences',
           'medication.record_intake'}


class Batch(BaseModel):
    deviceId: UUID
    mutations: list[dict] = Field(max_length=100)


def own_profile(db, user, profile_id):
    profile = db.query(Profile).filter(Profile.id == profile_id, Profile.owner_user_id == user.id,
        Profile.profile_type == 'self', Profile.deleted_at.is_(None)).first()
    if not profile:
        raise HTTPException(403, 'Personal profile access denied')
    return profile


def normalize(model, patch):
    patch = dict(patch)
    if 'weekdays_json' in patch:
        patch['weekdays'] = patch.pop('weekdays_json')
    columns = {c.name: c for c in model.__table__.columns}
    result = {}
    for key, value in patch.items():
        if key not in columns or key in {'id', 'row_version', 'updated_at', 'created_at'}:
            continue
        typ = columns[key].type
        if value is not None:
            if isinstance(typ, DateTime): value = datetime.fromisoformat(value.replace('Z', '+00:00'))
            elif isinstance(typ, Date): value = date.fromisoformat(value)
            elif isinstance(typ, Time): value = time.fromisoformat(value)
            elif isinstance(typ, Boolean): value = bool(value)
        result[key] = value
    return result


def validate_mutation(db, user, mutation):
    kind = mutation.get('entityType')
    if kind not in ALLOWED:
        raise HTTPException(403, 'Identity, sharing and unsupported entities cannot be synchronized')
    entity_id = str(UUID(mutation['entityId']))
    patch = mutation.get('patch') or {}
    profile_id = entity_id if kind == 'health.profiles' else patch.get('profile_id')
    own_profile(db, user, profile_id)
    if kind == 'health.profiles':
        if patch.get('owner_user_id', user.id) != user.id or patch.get('family_id') or patch.get('profile_type', 'self') != 'self':
            raise HTTPException(403, 'Cannot change profile ownership or type')
    if kind == 'medication.record_intake':
        occurrence = db.get(DoseOccurrence, patch.get('occurrence_id'))
        if not occurrence or occurrence.profile_id != profile_id:
            raise HTTPException(403, 'Dose access denied')
        if patch.get('stock_lot_id'):
            lot = db.get(StockLot, patch['stock_lot_id'])
            if not lot or lot.profile_id != profile_id:
                raise HTTPException(403, 'Stock access denied')
        return entity_id, patch, None
    model = ENTITY_MODEL_REGISTRY[kind]
    existing = db.get(model, entity_id)
    if existing:
        existing_profile = existing.id if kind == 'health.profiles' else existing.profile_id
        if existing_profile != profile_id:
            raise HTTPException(403, 'Cannot move a record between profiles')
    for field, parent_model in [('cabinet_id', Cabinet), ('stock_lot_id', StockLot),
                                ('schedule_id', ScheduleRule), ('prescription_id', Prescription),
                                ('prescription_item_id', PrescriptionItem)]:
        if patch.get(field):
            parent = db.get(parent_model, patch[field])
            if not parent or parent.profile_id != profile_id:
                raise HTTPException(403, f'{field} access denied')
    if kind == 'inventory.cabinets' and (patch.get('family_id') or patch.get('cabinet_type', 'personal') != 'personal'):
        raise HTTPException(403, 'This endpoint only synchronizes personal cabinets')
    if kind == 'inventory.stock_movements' and (mutation.get('operation') != 'insert' or patch.get('intake_event_id')):
        raise HTTPException(422, 'Stock audit is append-only; intake uses its command')
    if kind == 'inventory.stock_lots':
        source = patch.get('source_type', existing.source_type if existing else 'self_purchased')
        link = patch.get('prescription_item_id', existing.prescription_item_id if existing else None)
        if source not in {'self_purchased', 'prescription'} or (source == 'prescription') != bool(link):
            raise HTTPException(422, 'Invalid prescription stock link')
    if kind == 'inventory.stock_movements' and db.get_bind().dialect.name == 'sqlite':
        from app.modules.inventory.service import inventory_service
        delta = float(patch.get('quantity_delta', 0))
        if float(inventory_service.get_stock_lot_current_quantity(db, patch['stock_lot_id'])) + delta < 0:
            raise HTTPException(422, 'Stock cannot become negative')
    result = normalize(model, patch)
    if kind == 'medication.schedule_rules' and 'timezone' in result:
        try:
            ZoneInfo(result['timezone'])
        except (TypeError, ValueError, ZoneInfoNotFoundError):
            raise ValueError('Invalid schedule timezone') from None
    if kind == 'inventory.stock_movements':
        result['recorded_by_user_id'] = user.id
    if kind == 'medication.dose_occurrences':
        if result.get('scheduled_for') is not None:
            result['scheduled_for'] = utc(result['scheduled_for'])
        # Intake outcomes are projected only from the atomic record_intake command.
        outcomes = {'taken', 'taken_late', 'skipped'}
        if result.get('status') in outcomes or (existing and existing.status in outcomes):
            result['status'] = existing.status if existing else 'scheduled'
        result.pop('snooze_count', None)
        result.pop('last_snoozed_at', None)
    return entity_id, result, existing


@router.post('/batch')
def batch(body: Batch, user=Depends(authenticated_user), db=Depends(get_db)):
    device = db.get(Device, str(body.deviceId))
    if not device:
        # Stable offline mutation identity is separate from the short-lived JWT
        # session sid. Bind a new UUID to the authenticated owner, never revive it.
        device = Device(id=str(body.deviceId), user_id=user.id, platform='android')
        db.add(device)
        try:
            db.flush()
        except IntegrityError:
            db.rollback()
            raise HTTPException(403, 'Device identity unavailable') from None
    if not device or device.user_id != user.id or device.revoked_at:
        raise HTTPException(403, 'Active device owned by this account required')
    device_id = str(body.deviceId)
    results = []
    touched_schedules = set()
    for mutation in body.mutations:
        try:
            # Re-establish transaction-scoped RLS after each committed mutation.
            set_transaction_context(db, user_id=user.id, device_id=device_id)
            mid = mutation['mutationId']
            prior = db.query(ClientMutation).filter_by(device_id=device_id, mutation_id=mid).first()
            if prior:
                results.append({'mutationId': mid, 'status': prior.status, 'resultVersion': prior.result_version})
                if prior.status == 'applied' and prior.entity_type == 'medication.schedule_rules':
                    touched_schedules.add(prior.entity_id)
                elif prior.status == 'applied' and prior.entity_type == 'medication.schedule_times':
                    slot = db.get(ScheduleTime, prior.entity_id)
                    if slot:
                        touched_schedules.add(slot.schedule_id)
                continue
            eid, patch, existing = validate_mutation(db, user, mutation)
            if db.get_bind().dialect.name == 'postgresql' and isinstance(patch.get('weekdays'), str):
                patch['weekdays'] = json.loads(patch['weekdays'])
            if mutation['entityType'] == 'inventory.stock_movements':
                patch['device_id'] = device_id
                patch['mutation_id'] = patch.get('mutation_id') or mid
            if mutation['entityType'] == 'medication.record_intake':
                actual = datetime.fromisoformat(patch['actual_at'].replace('Z', '+00:00')) if patch.get('actual_at') else None
                intake_service.confirm_intake(db, patch['occurrence_id'], patch['action'], actual, patch.get('reason'),
                    user.id, device_id, mid, patch.get('stock_lot_id'))
                set_transaction_context(db, user_id=user.id, device_id=device_id)
                db.add(ClientMutation(device_id=device_id, actor_user_id=user.id, mutation_id=mid,
                    entity_type=mutation['entityType'], entity_id=eid, operation='command', patch=mutation['patch'],
                    occurred_at=datetime.now(timezone.utc), applied_at=datetime.now(timezone.utc), status='applied'))
                db.commit()
                results.append({'mutationId': mid, 'status': 'applied'})
                continue
            op = mutation.get('operation')
            kind = mutation['entityType']
            same_dose = kind == 'medication.dose_occurrences' and existing and (
                existing.deleted_at is None and patch.get('schedule_id') == existing.schedule_id
                and patch.get('scheduled_for') == utc(existing.scheduled_for)
            )
            if op == 'insert' and existing and (kind in {'health.profiles', 'inventory.cabinets'} or same_dose):
                # The session or schedule projection has already provisioned this row.
                version = existing.row_version
                db.add(ClientMutation(device_id=device_id, actor_user_id=user.id, mutation_id=mid,
                    entity_type=mutation['entityType'], entity_id=eid, operation='insert', patch=mutation['patch'],
                    occurred_at=datetime.now(timezone.utc), status='applied', result_version=version))
                db.commit()
                results.append({'mutationId': mid, 'status': 'applied', 'resultVersion': version})
                continue
            old_schedule_id = existing.schedule_id if kind == 'medication.schedule_times' and existing else None
            serial_patch = dict(patch)
            # apply_batch_mutations keeps a JSON audit and SQL typed values separately.
            typed = {'mutationId': mid, 'entityType': mutation['entityType'], 'entityId': eid,
                'operation': op, 'baseVersion': existing.row_version if mutation['entityType'] == 'health.profiles' and existing else mutation.get('baseVersion'),
                'patch': serial_patch}
            results.extend(apply_batch_mutations(db, [typed], user.id, device_id))
            if results[-1]['status'] == 'applied':
                if kind == 'medication.schedule_rules':
                    touched_schedules.add(eid)
                elif kind == 'medication.schedule_times':
                    if patch.get('schedule_id'):
                        touched_schedules.add(patch['schedule_id'])
                    if old_schedule_id:
                        touched_schedules.add(old_schedule_id)
        except HTTPException:
            db.rollback()
            raise
        except (ValueError, KeyError, TypeError, IntakeError, IntegrityError) as exc:
            db.rollback()
            results.append({'mutationId': mutation.get('mutationId'), 'status': 'rejected', 'errorCode': type(exc).__name__})
    if touched_schedules:
        set_transaction_context(db, user_id=user.id, device_id=device_id)
        now = datetime.now(timezone.utc)
        for schedule_id in sorted(touched_schedules):
            rule = db.get(ScheduleRule, schedule_id, with_for_update={'key_share': True})
            if rule:
                expand_occurrences_for_rule(db, rule, start_from=now.astimezone(ZoneInfo(rule.timezone)).date(),
                                            days=6, reconcile_from=now, actor_user_id=user.id, device_id=device_id)
        db.commit()
    return api_success(results)


@router.get('/pull')
def pull(profileID: str, cursor: int = Query(0, ge=0), limit: int = Query(100, ge=1, le=500),
         user=Depends(authenticated_user), db=Depends(get_db)):
    own_profile(db, user, profileID)
    result = pull_changes(db, cursor, limit, profileID)
    return api_success(result['items'], meta={'cursor': result['nextCursor'], 'hasMore': result['hasMore']})
