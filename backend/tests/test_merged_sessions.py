"""Integration contracts across JWT/Firebase, mobile sync, chatbot and OCR."""
import secrets
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker

from app.main import app
from app.core.config import settings
from app.core.database import Base, get_db
from app.modules.auth.dependencies import get_auth_db
from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.chatbot import service as chatbot
from app.modules.chatbot.repository import LookupResult


@pytest.fixture
def merged_client(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'merged.db'}", connect_args={"check_same_thread": False})
    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine)
    monkeypatch.setattr(settings, 'JWT_SECRET', secrets.token_urlsafe(48))
    monkeypatch.setattr(settings, 'GEMINI_API_KEY', '')
    monkeypatch.setattr(settings, 'CHAT_LOG_PATH', str(tmp_path / 'chat.jsonl'))
    monkeypatch.setattr(chatbot, 'lookup_drug', lambda *_: LookupResult(status='no_published_release'))

    def database():
        with factory() as db:
            yield db

    previous = app.dependency_overrides.copy()
    app.dependency_overrides[get_db] = database
    app.dependency_overrides[get_auth_db] = database
    try:
        with TestClient(app) as client:
            yield client, factory
    finally:
        app.dependency_overrides.clear()
        app.dependency_overrides.update(previous)
        engine.dispose()


def register(client):
    response = client.post('/api/v1/auth/register', json={
        'display_name': 'Merge QA', 'email': f'{uuid4()}@example.invalid',
        'password': 'Merge-test-password-123!', 'role': 'patient', 'platform': 'android',
    })
    assert response.status_code == 201, response.text
    return response.json()['data']


def test_jwt_opens_stable_mobile_profile_and_sync_without_firebase(merged_client):
    client, factory = merged_client
    session = register(client)
    headers = {'Authorization': 'Bearer ' + session['access_token']}
    first = client.post('/api/v1/auth/mobile-profile', headers=headers)
    assert first.status_code == 200, first.text
    profile = first.json()['data']
    assert profile['userID'] == session['user']['id']
    assert client.post('/api/v1/auth/mobile-profile', headers=headers).json()['data'] == profile
    assert client.get('/api/v1/sync/pull', params={'profileID': profile['profileID']}, headers=headers).status_code == 200
    with factory() as db:
        assert len(list(db.scalars(select(Profile).where(Profile.owner_user_id == profile['userID'])))) == 1


def test_jwt_chat_binds_identity_and_logout_revokes_mobile_access(merged_client, monkeypatch):
    from app.modules.chatbot import router
    from app.modules.chatbot.schemas import ChatResponse
    client, _ = merged_client
    session = register(client)
    headers = {'Authorization': 'Bearer ' + session['access_token']}
    seen = []

    async def answer(request, db):
        seen.append(request.user_id)
        return ChatResponse(reply='OK', intent='ai_consult', prescription_mode=False)

    monkeypatch.setattr(router, 'answer_chat', answer)
    response = client.post('/api/chat', headers=headers, json={'message': 'Xin chào', 'user_id': str(uuid4())})
    assert response.status_code == 200, response.text
    assert seen == [session['user']['id']]
    assert client.post('/api/v1/auth/logout', json={'refresh_token': session['refresh_token']}).status_code == 200
    assert client.post('/api/v1/auth/mobile-profile', headers=headers).status_code == 401
    assert client.post('/api/chat', headers=headers, json={'message': 'Xin chào'}).status_code == 401


def test_firebase_exchange_returns_jwt_usable_by_ocr_and_mobile(merged_client, monkeypatch):
    from firebase_admin import auth
    from app.core.fcm import fcm_client
    client, factory = merged_client
    monkeypatch.setattr(fcm_client, '_initialized', True)
    monkeypatch.setattr(fcm_client, '_app', None)
    monkeypatch.setattr(auth, 'verify_id_token', lambda *a, **kw: {
        'email': 'verified-merge@example.invalid', 'email_verified': True, 'name': 'Firebase QA',
    })
    response = client.post('/api/v1/auth/firebase-session', headers={'Authorization': 'Bearer firebase-test-token'})
    assert response.status_code == 200, response.text
    session = response.json()['data']
    headers = {'Authorization': 'Bearer ' + session['access_token']}
    assert session['user']['id'] == session['userID']
    assert client.get('/api/v1/auth/me', headers=headers).status_code == 200
    assert client.post('/api/v1/auth/mobile-profile', headers=headers).json()['data']['profileID'] == session['profileID']
    # An invalid image reaches input validation, proving the JWT passed OCR auth.
    result = client.post('/api/v1/assistant/prescription-ocr', headers=headers,
                         json={'image_data': 'not-an-image', 'image_mime_type': 'image/png'})
    assert result.status_code in {400, 422}, result.text
    with factory() as db:
        assert db.get(User, session['userID']).role == 'patient'


@pytest.mark.parametrize('header', ['', 'Bearer invalid', 'Basic invalid'])
def test_mobile_profile_rejects_missing_or_invalid_credentials(merged_client, header):
    client, _ = merged_client
    assert client.post('/api/v1/auth/mobile-profile', headers={'Authorization': header}).status_code == 401
