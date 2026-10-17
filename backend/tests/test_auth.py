"""Real SQL authentication/session contracts; rows exist only in temporary test DBs."""
import hashlib
import secrets
from datetime import timedelta

import jwt
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.core.database import Base
from app.modules.auth import service
from app.modules.auth.dependencies import get_auth_db
from app.modules.auth.models import AuthCredential
from app.modules.auth.router import router
from app.modules.community.models import DoctorVerification, VerificationEvidence
from app.modules.identity.models import Device, RefreshToken, User


@pytest.fixture
def auth_app(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'real-auth.db'}", connect_args={"check_same_thread": False})
    Base.metadata.create_all(engine, tables=[User.__table__, Device.__table__,
        RefreshToken.__table__, AuthCredential.__table__, VerificationEvidence.__table__, DoctorVerification.__table__])
    factory = sessionmaker(bind=engine)
    monkeypatch.setattr(settings, "JWT_SECRET", secrets.token_urlsafe(48))
    app = FastAPI()
    app.include_router(router, prefix="/api/v1")

    def database():
        with factory() as db:
            try:
                yield db
            except Exception:
                db.rollback()
                raise

    app.dependency_overrides[get_auth_db] = database
    with TestClient(app) as client:
        yield client, factory
    engine.dispose()


def register(client, role="patient", email="member@example.test"):
    return client.post("/api/v1/auth/register", json={"email": email,
        "password": "Private-Account-42", "display_name": "Người dùng thật", "role": role})


def bearer(tokens):
    return {"Authorization": "Bearer " + tokens["access_token"]}


def test_registration_stores_only_salted_hash_and_uses_db_identity(auth_app):
    client, factory = auth_app
    response = register(client)
    assert response.status_code == 201, response.text
    tokens = response.json()["data"]
    assert response.json()["success"] and "timestamp" in response.json()["meta"]
    assert tokens["user"]["role"] == "patient"
    with factory() as db:
        credential = db.get(AuthCredential, tokens["user"]["id"])
        assert "Private-Account-42" not in credential.password_hash
        assert service.verify_password("Private-Account-42", credential.password_hash)
        assert not service.verify_password("incorrect", credential.password_hash)
        assert db.scalar(select(RefreshToken.token_hash)) == hashlib.sha256(tokens["refresh_token"].encode()).hexdigest()
        db.get(User, tokens["user"]["id"]).display_name = "Tên đã cập nhật"
        db.commit()
    assert client.get("/api/v1/auth/me", headers=bearer(tokens)).json()["data"]["display_name"] == "Tên đã cập nhật"
    assert register(client, email="MEMBER@example.test").status_code == 409
    login = client.post("/api/v1/auth/login", json={"email": "MEMBER@example.test", "password": "Private-Account-42"})
    assert login.status_code == 200 and login.json()["data"]["user"]["id"] == tokens["user"]["id"]


def test_public_signup_cannot_create_admin_or_inject_status(auth_app):
    client, factory = auth_app
    assert register(client, role="admin").status_code == 422
    assert client.post("/api/v1/auth/register", json={"email": "member@example.test", "password": "Private-Account-42",
        "display_name": "Admin", "status": "active"}).status_code == 422
    with factory() as db:
        assert db.scalar(select(User)) is None


def test_doctor_is_unverified_until_database_approval(auth_app):
    client, factory = auth_app
    tokens = register(client, role="doctor").json()["data"]
    assert tokens["user"]["verification_status"] == "pending"
    with factory() as db:
        db.add(DoctorVerification(doctor_user_id=tokens["user"]["id"], license_number="TEST-LICENSE",
            hospital_name="Test hospital", specialty="General", status="verified", verified_at=service.now()))
        db.commit()
    assert client.get("/api/v1/auth/me", headers=bearer(tokens)).json()["data"]["verification_status"] == "verified"


def test_forged_expired_wrong_issuer_wrong_type_and_missing_claims_denied(auth_app):
    client, _ = auth_app
    tokens = register(client).json()["data"]
    claims = service.decode_access_token(tokens["access_token"])
    candidates = [jwt.encode(claims, secrets.token_urlsafe(48), algorithm="HS256")]
    for change in ({"exp": service.now() - timedelta(seconds=1)}, {"iss": "other-service"},
                   {"type": "refresh"}, {"sub": "invalid-uuid"}):
        candidates.append(jwt.encode({**claims, **change}, settings.JWT_SECRET, algorithm="HS256"))
    without_exp = {key: value for key, value in claims.items() if key != "exp"}
    candidates.append(jwt.encode(without_exp, settings.JWT_SECRET, algorithm="HS256"))
    candidates.append(jwt.encode(claims, "", algorithm="none"))
    for token in candidates:
        assert client.get("/api/v1/auth/me", headers={"Authorization": "Bearer " + token}).status_code == 401
    assert client.get("/api/v1/auth/me").status_code == 401


def test_disabled_account_revokes_access_login_and_refresh(auth_app):
    client, factory = auth_app
    tokens = register(client).json()["data"]
    with factory() as db:
        db.get(User, tokens["user"]["id"]).status = "suspended"
        db.commit()
    assert client.get("/api/v1/auth/me", headers=bearer(tokens)).status_code == 401
    assert client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}).status_code == 401
    assert client.post("/api/v1/auth/login", json={"email": "member@example.test", "password": "Private-Account-42"}).status_code == 401


def test_refresh_rotates_and_replay_revokes_entire_device_session(auth_app):
    client, _ = auth_app
    original = register(client).json()["data"]
    response = client.post("/api/v1/auth/refresh", json={"refresh_token": original["refresh_token"]})
    assert response.status_code == 200
    rotated = response.json()["data"]
    assert rotated["refresh_token"] != original["refresh_token"]
    assert client.get("/api/v1/auth/me", headers=bearer(rotated)).status_code == 200
    assert client.post("/api/v1/auth/refresh", json={"refresh_token": original["refresh_token"]}).status_code == 401
    assert client.post("/api/v1/auth/refresh", json={"refresh_token": rotated["refresh_token"]}).status_code == 401
    assert client.get("/api/v1/auth/me", headers=bearer(rotated)).status_code == 401


def test_logout_and_expired_refresh_revoke_access(auth_app):
    client, factory = auth_app
    original = register(client).json()["data"]
    assert client.post("/api/v1/auth/logout", json={"refresh_token": original["refresh_token"]}).status_code == 200
    assert client.get("/api/v1/auth/me", headers=bearer(original)).status_code == 401
    tokens = client.post("/api/v1/auth/login", json={"email": "member@example.test", "password": "Private-Account-42"}).json()["data"]
    with factory() as db:
        record = db.scalar(select(RefreshToken).where(RefreshToken.token_hash == hashlib.sha256(tokens["refresh_token"].encode()).hexdigest()))
        record.expires_at = service.now() - timedelta(seconds=1)
        db.commit()
    assert client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}).status_code == 401
    assert client.get("/api/v1/auth/me", headers=bearer(tokens)).status_code == 401


def test_failed_password_persistently_locks_account(auth_app):
    client, factory = auth_app
    tokens = register(client).json()["data"]
    for _ in range(5):
        assert client.post("/api/v1/auth/login", json={"email": "member@example.test", "password": "wrong"}).status_code == 401
    assert client.post("/api/v1/auth/login", json={"email": "member@example.test", "password": "Private-Account-42"}).status_code == 429
    with factory() as db:
        credential = db.get(AuthCredential, tokens["user"]["id"])
        assert credential.failed_attempts == 5
        credential.locked_until = service.now() - timedelta(seconds=1)
        db.commit()
    assert client.post("/api/v1/auth/login", json={"email": "member@example.test", "password": "Private-Account-42"}).status_code == 200


def test_missing_signing_key_fails_closed_without_persisting_account(auth_app, tmp_path, monkeypatch):
    client, factory = auth_app
    monkeypatch.setattr(settings, "JWT_SECRET", "")
    monkeypatch.setattr(settings, "JWT_SECRET_FILE", str(tmp_path / "no-secret"))
    assert register(client).status_code == 503
    with factory() as db:
        assert db.scalar(select(User)) is None


def test_admin_provisioning_hashes_password_and_never_overwrites_existing_account(auth_app, monkeypatch, capsys):
    from app.modules.auth import cli
    client, factory = auth_app
    monkeypatch.setattr(cli, "SessionLocal", factory)
    monkeypatch.setenv("MEDITWIN_ADMIN_PASSWORD", "Admin-Private-42")
    cli.create_admin("ADMIN@example.test", "Quản trị thật")
    assert "Admin-Private-42" not in capsys.readouterr().out
    assert "MEDITWIN_ADMIN_PASSWORD" not in __import__("os").environ
    result = client.post("/api/v1/auth/login", json={"email": "admin@example.test", "password": "Admin-Private-42"})
    assert result.status_code == 200 and result.json()["data"]["user"]["role"] == "admin"
    monkeypatch.setenv("MEDITWIN_ADMIN_PASSWORD", "Replacement-Private-42")
    with pytest.raises(SystemExit, match="Email đã có tài khoản"):
        cli.create_admin("admin@example.test", "Other name")
    assert client.post("/api/v1/auth/login", json={"email": "admin@example.test", "password": "Admin-Private-42"}).status_code == 200


def test_explicit_secret_setup_never_overwrites_and_never_prints_secret(auth_app, tmp_path, monkeypatch, capsys):
    from app.modules.auth import cli
    secret_path = tmp_path / ".env.jwt-key"
    monkeypatch.setattr(settings, "JWT_SECRET_FILE", str(secret_path))
    cli.init_secret()
    key = secret_path.read_text()
    assert len(key) >= 32 and key not in capsys.readouterr().out
    cli.init_secret()
    assert secret_path.read_text() == key


def test_weak_admin_password_validation_does_not_print_secret(auth_app, monkeypatch, capsys):
    from app.modules.auth import cli
    monkeypatch.setenv("MEDITWIN_ADMIN_PASSWORD", "shortpw")
    with pytest.raises(SystemExit) as error:
        cli.create_admin("admin@example.test", "Admin")
    assert "shortpw" not in str(error.value) + capsys.readouterr().out
