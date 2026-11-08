"""Run separately with RUN_NOTIFICATION_PG_TESTS=1 and SYSTEM_DATABASE_URL for a disposable DB."""
import os
from uuid import uuid4
from datetime import datetime, timedelta, timezone, date

import pytest

if os.getenv('RUN_NOTIFICATION_PG_TESTS') != '1':
    pytest.skip('Requires a migrated disposable PostgreSQL database', allow_module_level=True)

from fastapi.testclient import TestClient
from app.main import app
from app.core.database import SessionLocal
from app.core.session_context import set_transaction_context
from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.medication.models import ScheduleRule, DoseOccurrence
from app.modules.sharing.models import CaregiverGrant
from app.modules.notification.policy import caregiver_recipients
from app.modules.notification.models import NotificationOutbox
from app.workers.scheduler_jobs import scan_caregiver_alerts


@pytest.fixture
def account():
    from sqlalchemy.engine import make_url
    url = make_url(os.environ['SYSTEM_DATABASE_URL'])
    if not (url.database or '').endswith('_security_test'):
        raise RuntimeError('Only disposable *_security_test databases are allowed')
    client = TestClient(app)
    response = client.post('/api/v1/auth/register', json={
        'email': f'{uuid4()}@example.invalid', 'password': 'Synthetic-QA-password-123!',
        'display_name': 'QA synthetic', 'platform': 'android', 'role': 'patient'})
    assert response.status_code == 201
    token = response.json()['data']['access_token']
    headers = {'Authorization': 'Bearer ' + token}
    response = client.post('/api/v1/auth/mobile-profile', headers=headers)
    assert response.status_code == 200
    return client, headers, response.json()['data']



def test_app_rls_and_api_both_deny_other_profiles(account):
    client, headers, owner = account
    other_user, other_profile = str(uuid4()), str(uuid4())
    with SessionLocal() as db:
        set_transaction_context(db, role='worker')
        db.add(User(id=other_user, email=f'{other_user}@example.invalid', display_name='QA other'))
        db.flush()
        db.add(Profile(id=other_profile, owner_user_id=other_user, profile_type='self', display_name='QA other'))
        db.commit()
        set_transaction_context(db, user_id=owner['userID'])
        assert db.get(Profile, owner['profileID'])
        assert db.get(Profile, other_profile) is None
        assert db.query(User).count() == 1
    assert client.get(f"/api/v1/sync/pull?profileID={owner['profileID']}", headers=headers).status_code == 200
    assert client.get(f'/api/v1/sync/pull?profileID={other_profile}', headers=headers).status_code == 403


def test_worker_detects_missed_pair_with_real_rls_and_cooldown(account):
    _, _, caregiver = account
    patient_id, profile_id, schedule_id = [str(uuid4()) for _ in range(3)]
    now = datetime.now(timezone.utc)
    with SessionLocal() as db:
        set_transaction_context(db, role='worker')
        db.add(User(id=patient_id, email=f'{patient_id}@example.invalid', display_name='QA patient'))
        db.flush()
        db.add(Profile(id=profile_id, owner_user_id=patient_id, profile_type='self', display_name='QA patient'))
        db.flush()
        db.add(CaregiverGrant(profile_id=profile_id, caregiver_user_id=caregiver['userID'], granted_by_user_id=patient_id, can_manage=False))
        db.add(ScheduleRule(id=schedule_id, profile_id=profile_id, drug_name_snapshot='QA vitamin',
            dose_amount=1, dose_unit='tablet', recurrence_type='daily', start_date=date(2026, 10, 1)))
        db.flush()
        for days in (2, 1):
            db.add(DoseOccurrence(id=str(uuid4()), profile_id=profile_id, schedule_id=schedule_id,
                scheduled_for=now - timedelta(days=days), status='missed'))
        db.commit()
        set_transaction_context(db, role='worker')
        assert caregiver['userID'] in caregiver_recipients(db, profile_id)
        assert scan_caregiver_alerts(db, now_dt=now) == 1
        set_transaction_context(db, role='worker')
        queued = db.query(NotificationOutbox).filter_by(profile_id=profile_id, notification_type='caregiver_alert').one()
        assert queued.recipient_user_id == caregiver['userID']
        assert scan_caregiver_alerts(db, now_dt=now + timedelta(hours=1)) == 0
