"""SL-03: a member grants a relative caregiver access; leaving the family ends it ."""
import os

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.engine import make_url
from sqlalchemy.orm import sessionmaker

from app.main import app
from app.core.database import SessionLocal, get_db
from app.modules.notification.policy import caregiver_recipients
from tests.test_merged_sessions import merged_client, register  # noqa: F401  (fixture)


def account(client):
    session = register(client)
    headers = {'Authorization': 'Bearer ' + session['access_token']}
    profile = client.post('/api/v1/auth/mobile-profile', headers=headers).json()['data']
    return headers, profile, session['user']['email']


def data(response):
    assert response.status_code < 300, response.text
    return response.json().get('data')


ENDINGS = ['revoke', 'leave', 'remove', 'disband']


@pytest.mark.parametrize('ending', ENDINGS)
def test_grant_reaches_alert_recipients_until_it_ends(merged_client, ending):
    scenario(*merged_client, ending)


@pytest.mark.parametrize('ending', ENDINGS)
def test_same_rules_under_postgres_app_role(ending, monkeypatch):
    """Opt-in like test_postgres_notification_runtime: migrated *_security_test database, app-only login."""
    role_url = os.getenv('SCHEDULE_TEST_APP_URL')
    if os.getenv('RUN_NOTIFICATION_PG_TESTS') != '1' or not role_url:
        pytest.skip('Requires a migrated disposable PostgreSQL database')
    assert make_url(role_url).database.endswith('_security_test')
    app_factory = sessionmaker(create_engine(role_url, hide_parameters=True))

    def app_database():
        with app_factory() as db:
            yield db

    monkeypatch.setitem(app.dependency_overrides, get_db, app_database)
    scenario(TestClient(app), SessionLocal, ending)


def scenario(client, factory, ending):
    owner, _, _ = account(client)
    patient, profile, patient_email = account(client)
    family = data(client.post('/api/v1/family', headers=owner, json={'familyName': 'QA'}))['id']
    code = data(client.post(f'/api/v1/family/{family}/invitations', headers=owner,
                            json={'inviteeEmail': patient_email}))['invitationCode']
    data(client.post('/api/v1/family/invitations/accept', headers=patient, json={'invitationCode': code}))
    members = data(client.get(f'/api/v1/family/{family}/members', headers=patient))
    carer = next(m for m in members if not m['isMe'])
    me = next(m for m in members if m['isMe'])
    url = f'/api/v1/family/{family}/members/{carer["id"]}/caregiver'

    assert client.put(f'/api/v1/family/{family}/members/{me["id"]}/caregiver', headers=patient).status_code == 422
    outsider, _, _ = account(client)
    assert client.put(url, headers=outsider).status_code == 404

    def recipients():
        with factory() as db:
            return len(caregiver_recipients(db, profile['profileID']))

    def followed():
        rows = data(client.get('/api/v1/notifications/caregiver-profiles', headers=owner))
        return profile['profileID'] in {row['profileId'] for row in rows}

    assert recipients() == 0
    data(client.put(url, headers=patient))
    data(client.put(url, headers=patient))
    assert recipients() == 1
    assert followed()
    assert [m['isMyCaregiver'] for m in data(client.get(f'/api/v1/family/{family}/members', headers=patient))
            if not m['isMe']] == [True]
    # The grant is one-way: the carer has not shared anything back.
    assert not any(m['isMyCaregiver'] for m in data(client.get(f'/api/v1/family/{family}/members', headers=owner)))

    if ending == 'revoke':
        data(client.delete(url, headers=patient))
    elif ending == 'leave':
        data(client.delete(f'/api/v1/family/{family}/membership', headers=patient))
    elif ending == 'remove':
        mine = next(m for m in data(client.get(f'/api/v1/family/{family}/members', headers=owner)) if not m['isMe'])
        data(client.delete(f'/api/v1/family/{family}/members/{mine["id"]}', headers=owner))
    else:
        data(client.delete(f'/api/v1/family/{family}', headers=owner))
    assert recipients() == 0
    assert not followed()
