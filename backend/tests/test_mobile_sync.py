import uuid
from datetime import datetime, timedelta, timezone
from types import SimpleNamespace
from zoneinfo import ZoneInfo

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from app.main import app
from app.modules.health.models import Profile
from app.modules.identity.models import User, Device
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.inventory.models import Cabinet, StockLot
from app.modules.medication.models import DoseOccurrence, ScheduleRule
from app.modules.notification.models import NotificationOutbox
from app.modules.notification.runtime_store import NotificationRuntimeStore
from app.core.config import settings


def uid(): return str(uuid.uuid4())


@pytest.fixture
def mobile():
    engine = create_engine('sqlite://', connect_args={'check_same_thread': False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine)
    user, profile, device = uid(), uid(), uid()
    with factory() as db:
        db.add_all([User(id=user, email='qa@example.invalid', display_name='QA'),
            Profile(id=profile, owner_user_id=user, profile_type='self', display_name='QA'),
            Device(id=device, user_id=user, platform='android')])
        db.commit()
    def override():
        with factory() as db: yield db
    app.dependency_overrides[get_db] = override
    app.dependency_overrides[authenticated_user] = lambda: SimpleNamespace(id=user)
    yield TestClient(app), factory, user, profile, device
    app.dependency_overrides.clear()
    engine.dispose()


def mutation(kind, eid, profile, patch, operation='insert', base=0):
    return {'mutationId': uid(), 'entityType': kind, 'entityId': eid, 'operation': operation,
            'baseVersion': base, 'patch': {'profile_id': profile, **patch}}


def send(mobile, mutations):
    client, _, _, _, device = mobile
    return client.post('/api/v1/sync/batch', json={'deviceId': device, 'mutations': mutations})


def test_personal_medicine_add_schedule_delete_and_replay(mobile):
    client, factory, user, profile, _ = mobile
    cabinet, medicine = uid(), uid()
    changes = [mutation('inventory.cabinets', cabinet, profile, {'name': 'QA cabinet', 'cabinet_type': 'personal'}),
               mutation('inventory.stock_lots', medicine, profile, {'cabinet_id': cabinet, 'drug_name_snapshot': 'QA vitamin', 'unit': 'viên', 'expires_on': '2027-01-01'}),
               mutation('medication.schedule_rules', medicine, profile, {'drug_name_snapshot': 'QA vitamin', 'dose_amount': 1, 'dose_unit': 'viên', 'recurrence_type': 'daily', 'start_date': '2026-10-14', 'timezone': 'Asia/Ho_Chi_Minh'}),
               mutation('medication.schedule_times', uid(), profile, {'schedule_id': medicine, 'local_time': '08:00'})]
    result = send(mobile, changes)
    assert result.status_code == 200, result.text
    assert all(r['status'] == 'applied' for r in result.json()['data'])
    assert send(mobile, changes).json()['data'] == result.json()['data']
    with factory() as db:
        assert db.get(StockLot, medicine).expires_on.isoformat() == '2027-01-01'
        assert db.get(ScheduleRule, medicine).times[0].local_time.hour == 8
    delete = [mutation('inventory.stock_lots', medicine, profile, {}, 'delete', 1),
              mutation('medication.schedule_rules', medicine, profile, {}, 'delete', 1)]
    assert all(r['status'] == 'applied' for r in send(mobile, delete).json()['data'])
    with factory() as db:
        assert db.get(StockLot, medicine).deleted_at
        assert db.get(ScheduleRule, medicine).deleted_at
    pull = client.get(f'/api/v1/sync/pull?profileID={profile}')
    assert pull.status_code == 200
    assert sum(row['entityType'] != 'medication.dose_occurrences' for row in pull.json()['data']) == 6


def test_schedule_time_replacement_reconciles_doses_and_publishes_changes(mobile):
    client, factory, _, profile, _ = mobile
    rule, morning, evening = uid(), uid(), uid()
    tomorrow = datetime.now(ZoneInfo('Asia/Ho_Chi_Minh')).date() + timedelta(days=1)
    send(mobile, [
        mutation('medication.schedule_rules', rule, profile, {
            'drug_name_snapshot': 'QA vitamin', 'dose_amount': 1, 'dose_unit': 'pill',
            'recurrence_type': 'daily', 'start_date': tomorrow.isoformat(), 'timezone': 'Asia/Ho_Chi_Minh',
        }),
        mutation('medication.schedule_times', morning, profile, {'schedule_id': rule, 'local_time': '08:00'}),
        mutation('medication.schedule_times', evening, profile, {'schedule_id': rule, 'local_time': '20:00'}),
    ]).raise_for_status()
    with factory() as db:
        morning_dose = db.query(DoseOccurrence).filter_by(schedule_id=rule).order_by(DoseOccurrence.scheduled_for).first()
        morning_id, due = morning_dose.id, morning_dose.scheduled_for.replace(tzinfo=timezone.utc)

    offline_copy = mutation('medication.dose_occurrences', morning_id, profile, {
        'schedule_id': rule, 'scheduled_for': due.astimezone(ZoneInfo('Asia/Ho_Chi_Minh')).isoformat(), 'status': 'scheduled',
    })
    changes = [offline_copy, mutation('medication.schedule_times', evening, profile, {
        'schedule_id': rule, 'local_time': '21:00',
    }, 'update', 1)]
    for _ in range(2):
        reply = send(mobile, changes)
        assert reply.status_code == 200, reply.text
        assert [row['status'] for row in reply.json()['data']] == ['applied', 'applied']

    pull = client.get('/api/v1/sync/pull', params={'profileID': profile}).json()['data']
    doses = {row['entityId']: row['payload'] for row in pull if row['entityType'] == 'medication.dose_occurrences'}
    assert doses[morning_id]['status'] == 'scheduled'
    assert all(datetime.fromisoformat(dose['scheduled_for']).tzinfo is not None for dose in doses.values())
    on_first_day = {datetime.fromisoformat(row['scheduled_for']).hour: row['status'] for row in doses.values()
                    if datetime.fromisoformat(row['scheduled_for']).date() == tomorrow}
    assert on_first_day == {1: 'scheduled', 13: 'cancelled', 14: 'scheduled'}

    reply = send(mobile, [mutation('medication.schedule_times', evening, profile, {
        'schedule_id': rule, 'local_time': '20:00',
    }, 'update', 2)])
    assert reply.json()['data'][0]['status'] == 'applied'
    with factory() as db:
        evening_doses = db.query(DoseOccurrence).filter_by(schedule_id=rule).order_by(DoseOccurrence.scheduled_for).limit(3).all()
        assert [(row.scheduled_for.hour, row.status) for row in evening_doses] == [
            (1, 'scheduled'), (13, 'scheduled'), (14, 'cancelled'),
        ]


def test_profile_ownership_cannot_be_forged(mobile):
    _, factory, user, profile, _ = mobile
    other = uid()
    with factory() as db:
        db.add(Profile(id=other, owner_user_id=uid(), display_name='Other'))
        db.commit()
    assert send(mobile, [mutation('inventory.cabinets', uid(), other, {'name': 'attack'})]).status_code == 403
    assert mobile[0].get(f'/api/v1/sync/pull?profileID={other}').status_code == 403
    assert send(mobile, [mutation('health.profiles', profile, profile, {'owner_user_id': uid()}, 'update', 1)]).status_code == 403


def test_sync_cannot_grant_caregiver_access(mobile):
    assert send(mobile, [mutation('sharing.caregiver_grants', uid(), mobile[3], {'caregiver_user_id': mobile[2]})]).status_code == 403
    assert send(mobile, [mutation('identity.users', mobile[2], mobile[3], {'role': 'admin'}, 'update', 1)]).status_code == 403


def test_cross_profile_parent_and_revoked_device_denied(mobile):
    _, factory, _, profile, device = mobile
    cabinet = uid()
    with factory() as db:
        db.add(Cabinet(id=cabinet, profile_id=uid(), name='Other'))
        db.commit()
    assert send(mobile, [mutation('inventory.stock_lots', uid(), profile, {'cabinet_id': cabinet, 'drug_name_snapshot': 'Attack'})]).status_code == 403
    with factory() as db:
        db.get(Device, device).revoked_at = datetime.now(timezone.utc)
        db.commit()
    assert send(mobile, []).status_code == 403


def test_conflict_is_reported_instead_of_overwriting(mobile):
    cabinet, profile = uid(), mobile[3]
    assert send(mobile, [mutation('inventory.cabinets', cabinet, profile, {'name': 'original'})]).status_code == 200
    reply = send(mobile, [mutation('inventory.cabinets', cabinet, profile, {'name': 'stale'}, 'update', 99)])
    assert reply.json()['data'][0]['status'] == 'conflict'
    with mobile[1]() as db: assert db.get(Cabinet, cabinet).name == 'original'


def test_no_auth_cannot_register_or_sync(mobile):
    app.dependency_overrides.pop(authenticated_user)
    assert send(mobile, []).status_code == 401
    assert mobile[0].post('/api/v1/devices/push-token', json={'deviceId': mobile[4], 'token': 't'*30, 'platform':'android'}).status_code == 401
    assert mobile[0].post('/api/v1/cabinets/shares/invite', json={}).status_code == 404


def test_push_connection_test_can_only_target_current_account(mobile):
    client, factory, user, profile, _ = mobile
    result = client.post('/api/v1/notifications/test', json={'delaySeconds': 15, 'recipientUserId': uid()})
    assert result.status_code == 200 and result.json()['data']['queued']
    with factory() as db:
        item = db.query(NotificationOutbox).one()
        assert item.recipient_user_id == user and item.profile_id == profile
        assert item.sent_at is None


def test_local_vault_persists_encrypted_tokens_and_consent(tmp_path, monkeypatch):
    from cryptography.fernet import Fernet
    monkeypatch.setattr(settings, 'PUSH_TOKEN_STORE', 'file')
    monkeypatch.setattr(settings, 'PUSH_TOKEN_STORE_PATH', str(tmp_path / 'push.bin'))
    monkeypatch.setattr(settings, 'PUSH_TOKEN_ENCRYPTION_KEY', Fernet.generate_key().decode())
    store = NotificationRuntimeStore()
    token = 'private-test-token'
    digest = store.save_token(token)
    assert token.encode() not in (tmp_path / 'push.bin').read_bytes()
    restarted = NotificationRuntimeStore()
    assert restarted.resolve_token(digest) == token
    assert not restarted.reminders_enabled('u', 'p')
    restarted.set_reminders_enabled('u', 'p', True)
    assert store.reminders_enabled('u', 'p')
