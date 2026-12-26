"""Run separately with RUN_NOTIFICATION_PG_TESTS=1 and SYSTEM_DATABASE_URL for a disposable DB."""
import os
from uuid import uuid4
from datetime import datetime, timedelta, timezone, date, time
from zoneinfo import ZoneInfo

import pytest

if os.getenv('RUN_NOTIFICATION_PG_TESTS') != '1':
    pytest.skip('Requires a migrated disposable PostgreSQL database', allow_module_level=True)

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.engine import make_url
from sqlalchemy.orm import sessionmaker
from app.main import app
from app.core.database import SessionLocal, get_db
from app.core.session_context import set_transaction_context
from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.medication.models import ScheduleRule, ScheduleTime, DoseOccurrence
from app.modules.sharing.models import CaregiverGrant
from app.modules.notification.policy import caregiver_recipients
from app.modules.notification.models import NotificationOutbox
from app.workers.run_notifications import tick
from app.workers.scheduler_jobs import scan_caregiver_alerts


@pytest.fixture
def account():
    url = make_url(os.environ['SYSTEM_DATABASE_URL'])
    if not (url.database or '').endswith('_security_test'):
        raise RuntimeError('Only disposable *_security_test databases are allowed')
    return register_account(TestClient(app))


def register_account(client):
    response = client.post('/api/v1/auth/register', json={
        'email': f'{uuid4()}@example.invalid', 'password': 'Synthetic-QA-password-123!',
        'display_name': 'QA synthetic', 'platform': 'android', 'role': 'patient'})
    assert response.status_code == 201
    token = response.json()['data']['access_token']
    headers = {'Authorization': 'Bearer ' + token}
    response = client.post('/api/v1/auth/mobile-profile', headers=headers)
    assert response.status_code == 200
    return client, headers, response.json()['data']


def test_personal_schedule_stock_and_push_under_postgres_app_role(account, monkeypatch):
    role_url = os.getenv('SCHEDULE_TEST_APP_URL')
    if not role_url:
        pytest.skip('Set SCHEDULE_TEST_APP_URL to a disposable app-only PostgreSQL login')
    assert make_url(role_url).database == make_url(os.environ['SYSTEM_DATABASE_URL']).database
    engine = create_engine(role_url, hide_parameters=True)
    factory = sessionmaker(engine)

    def app_database():
        with factory() as db:
            yield db

    monkeypatch.setitem(app.dependency_overrides, get_db, app_database)
    client, headers, owner = account
    profile = owner['profileID']
    device, rule, slot, cabinet, lot, movement = (str(uuid4()) for _ in range(6))
    tomorrow = datetime.now(ZoneInfo('Asia/Ho_Chi_Minh')).date() + timedelta(days=1)

    def change(kind, entity, patch, op='insert', version=0):
        return {'mutationId': str(uuid4()), 'entityType': kind, 'entityId': entity,
                'operation': op, 'baseVersion': version, 'patch': {'profile_id': profile, **patch}}

    def send(changes):
        response = client.post('/api/v1/sync/batch', headers=headers,
                               json={'deviceId': device, 'mutations': changes})
        assert response.status_code == 200, response.text
        assert [item['status'] for item in response.json()['data']] == ['applied'] * len(changes), response.text

    try:
        send([
            change('medication.schedule_rules', rule, {'drug_name_snapshot': 'QA vitamin', 'dose_amount': 1,
                   'dose_unit': 'pill', 'recurrence_type': 'daily', 'start_date': tomorrow.isoformat(),
                   'timezone': 'Asia/Ho_Chi_Minh'}),
            change('medication.schedule_times', slot, {'schedule_id': rule, 'local_time': '08:00'}),
            change('inventory.cabinets', cabinet, {'name': 'QA cabinet', 'cabinet_type': 'personal'}),
            change('inventory.stock_lots', lot, {'cabinet_id': cabinet, 'drug_name_snapshot': 'QA vitamin',
                                               'unit': 'pill', 'is_custom_drug': True}),
        ])
        receive = change('inventory.stock_movements', movement, {
            'stock_lot_id': lot, 'movement_type': 'receive', 'quantity_delta': 3,
        })
        send([receive])
        send([receive])
        send([change('inventory.stock_movements', str(uuid4()), {
            'stock_lot_id': lot, 'movement_type': 'adjust', 'quantity_delta': -1,
        })])
        reply = client.post('/api/v1/notifications/test', headers=headers, json={'delaySeconds': 30})
        assert reply.status_code == 200, reply.text
        assert reply.json()['data']['queued'] is True
        update = change('medication.schedule_times', slot, {'schedule_id': rule, 'local_time': '09:00'}, 'update', 1)
        send([update])
        send([update])
        response = client.get('/api/v1/sync/pull', headers=headers, params={'profileID': profile})
        assert response.status_code == 200, response.text
        assert sorted(row['payload']['quantity_delta'] for row in response.json()['data']
                      if row['entityType'] == 'inventory.stock_movements') == [-1, 3]
        doses = {row['entityId']: row['payload'] for row in response.json()['data']
                 if row['entityType'] == 'medication.dose_occurrences'}
        first_day = {due.hour: dose['status'] for dose in doses.values()
                     if (due := datetime.fromisoformat(dose['scheduled_for'])).date() == tomorrow}
        assert first_day == {1: 'cancelled', 2: 'scheduled'}
        cancelled = next(key for key, value in doses.items() if value['status'] == 'cancelled')
        response = client.post('/api/v1/sync/batch', headers=headers, json={'deviceId': device, 'mutations': [
            change('medication.record_intake', cancelled, {'occurrence_id': cancelled, 'action': 'skipped', 'reason': 'QA'}),
        ]})
        assert response.status_code == 200, response.text
        assert response.json()['data'][0]['status'] == 'rejected'
    finally:
        engine.dispose()



def test_app_rls_and_api_both_deny_other_profiles(account):
    client, headers, owner = account
    _, _, other = register_account(client)
    other_profile = other['profileID']
    with SessionLocal() as db:
        set_transaction_context(db, user_id=owner['userID'])
        assert db.get(Profile, owner['profileID'])
        assert db.get(Profile, other_profile) is None
        assert db.query(User).count() == 1
    assert client.get(f"/api/v1/sync/pull?profileID={owner['profileID']}", headers=headers).status_code == 200
    assert client.get(f'/api/v1/sync/pull?profileID={other_profile}', headers=headers).status_code == 403


def test_worker_detects_missed_pair_with_real_rls_and_cooldown(account):
    client, _, caregiver = account
    _, _, patient = register_account(client)
    patient_id, profile_id = patient['userID'], patient['profileID']
    schedule_id = str(uuid4())
    now = datetime.now(timezone.utc)
    with SessionLocal() as db:
        set_transaction_context(db, user_id=patient_id)
        db.add(CaregiverGrant(profile_id=profile_id, caregiver_user_id=caregiver['userID'], granted_by_user_id=patient_id, can_manage=False))
        db.add(ScheduleRule(id=schedule_id, profile_id=profile_id, drug_name_snapshot='QA vitamin',
            dose_amount=1, dose_unit='tablet', recurrence_type='daily', start_date=date(2026, 10, 1)))
        db.flush()
        db.add(ScheduleTime(id=str(uuid4()), profile_id=profile_id, schedule_id=schedule_id, local_time=time(8)))
        for days in (2, 1):
            db.add(DoseOccurrence(id=str(uuid4()), profile_id=profile_id, schedule_id=schedule_id,
                scheduled_for=now - timedelta(days=days), status='missed'))
        db.commit()
    from app.core.session_context import system_session_scope
    with system_session_scope(role='worker') as db:
        assert caregiver['userID'] in caregiver_recipients(db, profile_id)
        assert scan_caregiver_alerts(db, now_dt=now) == 1
        set_transaction_context(db, role='worker')
        queued = db.query(NotificationOutbox).filter_by(profile_id=profile_id, notification_type='caregiver_alert').one()
        assert queued.recipient_user_id == caregiver['userID']
        assert scan_caregiver_alerts(db, now_dt=now + timedelta(hours=1)) == 0
    tick()
    with system_session_scope(role='worker') as db:
        assert db.query(DoseOccurrence).filter(DoseOccurrence.schedule_id == schedule_id,
                                               DoseOccurrence.scheduled_for > now).count() >= 6
