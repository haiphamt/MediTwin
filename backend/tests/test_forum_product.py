"""Full production-router contracts with real accounts in an isolated persistent DB."""
from datetime import timedelta
from io import BytesIO
from types import SimpleNamespace
import secrets

import jwt
from PIL import Image
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker
from starlette.websockets import WebSocketDisconnect

from app.core.config import settings
from app.core.database import Base
from app.main import app
from app.modules.auth import dependencies as auth_dependencies
from app.modules.auth.models import AuthCredential
from app.modules.auth.service import decode_access_token, now, password_hash
from app.modules.community import auth as community_auth
from app.modules.community.models import ForumComment, ForumPost, ForumReport, VerificationEvidence
from app.modules.community.realtime import connections
from app.modules.identity.models import User


@pytest.fixture
def product(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'forum-product.db'}", connect_args={"check_same_thread": False})

    @event.listens_for(engine, "connect")
    def foreign_keys(connection, _):
        connection.execute("PRAGMA foreign_keys=ON")

    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine, autoflush=False)
    monkeypatch.setattr(auth_dependencies, "auth_session_factory", lambda: factory)
    monkeypatch.setattr(community_auth, "SessionLocal", factory)
    monkeypatch.setattr(settings, "JWT_SECRET", secrets.token_urlsafe(48))
    monkeypatch.setattr(settings, "COMMUNITY_ALLOW_DEV_IDENTITY", False)
    monkeypatch.setattr(settings, "COMMUNITY_EVIDENCE_DIR", str(tmp_path / "private-evidence"))
    connections.connections.clear()
    with TestClient(app) as client:
        p = SimpleNamespace(client=client, factory=factory, sessions={}, storage=tmp_path / "private-evidence")
        for key, role in (("patient", "patient"), ("outsider", "patient"), ("doctor", "doctor")):
            result = client.post("/api/v1/auth/register", json={"email": f"{key}@example.test", "password": "Test-Account-42",
                "display_name": f"Test {key}", "role": role})
            assert result.status_code == 201, result.text
            p.sessions[key] = result.json()["data"]
        # Only a trusted deployment operator can provision an administrator.
        with factory() as db:
            user = User(email="admin@example.test", display_name="Test administrator", role="admin", status="active")
            db.add(user)
            db.flush()
            db.add(AuthCredential(user_id=user.id, password_hash=password_hash("Test-Admin-42")))
            db.commit()
        login = client.post("/api/v1/auth/login", json={"email": "admin@example.test", "password": "Test-Admin-42"})
        assert login.status_code == 200, login.text
        p.sessions["admin"] = login.json()["data"]
        assert call(p, "GET", "/forum/topics") == []
        p.topic = call(p, "POST", "/admin/forum/topics", actor="admin", expected=201,
                       json={"name": "Clinical questions", "description": "Created using the real admin API"})
        yield p
    connections.connections.clear()
    engine.dispose()


def headers(product, actor="patient"):
    return {"Authorization": "Bearer " + product.sessions[actor]["access_token"]}


def response(product, method, path, actor="patient", expected=200, **kwargs):
    if method == "POST" and path.startswith("/admin/forum/reports/") and path.endswith("/resolve"):
        payload = kwargs.get("json", {})
        if "expected_target_updated_at" not in payload:
            report_id = path.split("/")[-2]
            current = next(item for item in call(product, "GET", "/admin/forum/reports", "admin") if item["id"] == report_id)
            kwargs["json"] = {**payload, "expected_target_updated_at": current["target_updated_at"]}
    custom = kwargs.pop("headers", {})
    result = product.client.request(method, "/api/v1" + path, headers={**headers(product, actor), **custom}, **kwargs)
    assert result.status_code == expected, result.text
    if expected >= 400:
        body = result.json()
        assert body["success"] is False and body["error"]["message"]
    return result


def call(product, method, path, actor="patient", expected=200, **kwargs):
    result = response(product, method, path, actor, expected, **kwargs)
    return result.json()["data"] if expected < 400 else result.json()


def post(product, actor="patient", title="How can I prepare for a consultation?"):
    return call(product, "POST", "/forum/posts", actor, 201,
                json={"topic_id": product.topic["id"], "title": title, "content": "A clear question for the community."})


def png():
    stream = BytesIO()
    Image.new("RGB", (8, 8), (240, 240, 240)).save(stream, format="PNG")
    return stream.getvalue()


def apply_doctor(product):
    image = png()
    evidence = call(product, "POST", "/community/doctor-verification/evidence", "doctor", 201,
                    content=image, headers={"Content-Type": "image/png"})
    application = call(product, "POST", "/community/doctor-verification", "doctor", json={
        "license_number": "TEST-LICENSE-42", "hospital_name": "Test hospital", "specialty": "General practice", "evidence_id": evidence["id"]})
    return application, image


def approve_doctor(product):
    application, image = apply_doctor(product)
    result = call(product, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", json=approval_payload(product, application["id"]))
    assert result["status"] == "verified"
    return application, image


def approval_payload(product, verification_id):
    snapshot = next(item for item in call(product, "GET", "/admin/doctor-verifications", "admin") if item["id"] == verification_id)
    return {"action": "approve", "expected_evidence_id": snapshot["evidence_id"], "expected_updated_at": snapshot["updated_at"]}


def test_real_accounts_persist_forum_and_enforce_owner_edit_permissions(product):
    p = product
    published = post(p)
    assert published["author"]["id"] == p.sessions["patient"]["user"]["id"]
    edited = call(p, "PATCH", f"/forum/posts/{published['id']}", json={"title": "Updated question", "content": "Updated question details."})
    assert edited["title"] == "Updated question"
    comment = call(p, "POST", f"/forum/posts/{published['id']}/comments", expected=201, json={"content": "My own comment."})
    edited_comment = call(p, "PATCH", f"/forum/comments/{comment['id']}", json={"content": "Edited comment."})
    assert edited_comment["content"] == "Edited comment."
    response(p, "PATCH", f"/forum/posts/{published['id']}", "outsider", 403, json={"title": "Hijacked title"})
    response(p, "PATCH", f"/forum/comments/{comment['id']}", "outsider", 403, json={"content": "Hijacked comment"})
    response(p, "DELETE", f"/forum/comments/{comment['id']}", "outsider", 403)
    response(p, "GET", "/admin/forum/overview", "patient", 403)
    with p.factory() as db:
        assert db.get(ForumPost, published["id"]).title == "Updated question"
        assert db.get(ForumComment, comment["id"]).content == "Edited comment."
        assert db.query(User).count() == 4
    # Arbitrary identity headers do not grant a real session.
    denied = p.client.get("/api/v1/forum/topics", headers={"X-User-Id": p.sessions["patient"]["user"]["id"]})
    assert denied.status_code == 401 and denied.json()["success"] is False
    validation = p.client.post("/api/v1/auth/register", json={"email": "valid@example.test", "display_name": "Test", "password": "weakpw"})
    assert validation.status_code == 422 and "weakpw" not in validation.text


def test_admin_topic_archive_restore_retains_existing_posts(product):
    p = product
    published = post(p)
    topic_id = p.topic["id"]
    updated = call(p, "PATCH", f"/admin/forum/topics/{topic_id}", "admin", json={"name": "Updated clinical topic", "sort_order": 2})
    assert updated["name"] == "Updated clinical topic"
    response(p, "POST", "/admin/forum/topics", "admin", 409, json={"name": "updated clinical topic"})
    response(p, "POST", "/admin/forum/topics", "patient", 403, json={"name": "Not authorized"})
    assert not call(p, "DELETE", f"/admin/forum/topics/{topic_id}", "admin")["is_active"]
    assert call(p, "GET", "/forum/topics") == []
    assert call(p, "GET", f"/forum/posts/{published['id']}")["id"] == published["id"]
    response(p, "POST", "/forum/posts", expected=404, json={"topic_id": topic_id, "title": "Archived", "content": "Cannot create here."})
    restored = call(p, "PATCH", f"/admin/forum/topics/{topic_id}", "admin", json={"is_active": True})
    assert restored["is_active"] and restored["posts_count"] == 1
    assert call(p, "GET", "/forum/topics")[0]["id"] == topic_id


def test_reports_cover_post_and_comment_and_admin_decisions_persist(product):
    p = product
    published = post(p)
    comment = call(p, "POST", f"/forum/posts/{published['id']}/comments", "outsider", 201, json={"content": "Comment needing review."})
    comment_report = call(p, "POST", f"/forum/comments/{comment['id']}/report", expected=201, json={"reason": "Review comment accuracy."})
    post_report = call(p, "POST", f"/forum/posts/{published['id']}/report", expected=201, json={"reason": "Review post accuracy."})
    assert comment_report["id"] != post_report["id"]
    assert call(p, "POST", f"/forum/comments/{comment['id']}/report", expected=201, json={"reason": "Same reporter retry."})["id"] == comment_report["id"]
    pending = response(p, "GET", "/admin/forum/reports?status=pending", "admin")
    assert pending.json()["meta"]["total"] == 2
    assert {item["target_type"] for item in pending.json()["data"]} == {"post", "comment"}
    response(p, "POST", f"/admin/forum/reports/{comment_report['id']}/resolve", "patient", 403, json={"action": "hide", "note": "Unauthorized."})
    response(p, "POST", f"/admin/forum/reports/{comment_report['id']}/resolve", "admin", 422, json={"action": "hide", "note": "x"})
    decision = call(p, "POST", f"/admin/forum/reports/{comment_report['id']}/resolve", "admin", json={"action": "hide", "note": "Hidden after clinical review."})
    assert decision["status"] == "resolved" and decision["target_status"] == "hidden"
    assert decision["resolved_by_user_id"] == p.sessions["admin"]["user"]["id"]
    assert decision["resolved_at"] and decision["resolution_note"] == "Hidden after clinical review."
    assert call(p, "GET", f"/forum/posts/{published['id']}/comments") == []
    response(p, "PATCH", f"/forum/comments/{comment['id']}", "outsider", 404, json={"content": "Cannot restore hidden comment."})
    dismissed = call(p, "POST", f"/admin/forum/reports/{post_report['id']}/resolve", "admin", json={"action": "dismiss", "note": "Content is acceptable."})
    assert dismissed["status"] == "dismissed" and dismissed["target_status"] == "published"
    response(p, "POST", f"/admin/forum/reports/{post_report['id']}/resolve", "admin", 409, json={"action": "hide", "note": "Already processed."})
    another_report = call(p, "POST", f"/forum/posts/{published['id']}/report", "outsider", 201, json={"reason": "Different report requiring review."})
    call(p, "POST", f"/admin/forum/reports/{another_report['id']}/resolve", "admin", json={"action": "hide", "note": "Post hidden by administrator."})
    response(p, "GET", f"/forum/posts/{published['id']}", expected=404)
    response(p, "PATCH", f"/forum/posts/{published['id']}", expected=404, json={"title": "Cannot restore hidden post"})
    with p.factory() as db:
        assert db.get(ForumPost, published["id"]).status == "hidden"
        assert db.get(ForumComment, comment["id"]).status == "hidden"
        assert db.get(ForumReport, post_report["id"]).status == "dismissed"


def test_content_rules_apply_to_creates_and_edits_with_normalization(product, monkeypatch):
    p = product
    monkeypatch.setattr(settings, "COMMUNITY_BLOCKED_TERMS", "cấm thử")
    published = post(p)
    for blocked in ("cấm thử", "CẤM THỬ", "cam thu", "CẤM\u200b THỬ"):
        response(p, "POST", "/forum/posts", expected=422, json={"topic_id": p.topic["id"], "title": blocked, "content": "Other details."})
        response(p, "PATCH", f"/forum/posts/{published['id']}", expected=422, json={"content": blocked})
        response(p, "POST", f"/forum/posts/{published['id']}/comments", expected=422, json={"content": blocked})
    response(p, "POST", f"/forum/posts/{published['id']}/comments", expected=422,
             json={"content": " ".join(f"https://example.test/{index}" for index in range(6))})
    with p.factory() as db:
        assert db.query(ForumPost).count() == 1 and db.query(ForumComment).count() == 0


def test_configured_blocked_terms_are_loaded_from_settings_file(tmp_path, monkeypatch):
    from app.core.config import Settings
    from app.modules.community import policy
    from fastapi import HTTPException
    monkeypatch.delenv("COMMUNITY_BLOCKED_TERMS", raising=False)
    path = tmp_path / ".env"
    path.write_text("COMMUNITY_BLOCKED_TERMS=nội dung cấm riêng\n", encoding="utf-8")
    configured = Settings(_env_file=path)
    assert configured.COMMUNITY_BLOCKED_TERMS == "nội dung cấm riêng"
    monkeypatch.setattr(policy, "settings", configured)
    with pytest.raises(HTTPException) as error:
        policy.validate_content("NỘI DUNG CẤM RIÊNG")
    assert error.value.status_code == 422
    policy.validate_content("Nội dung bình thường.")


def test_edited_post_and_comment_can_be_reported_again_without_losing_decisions(product):
    p = product
    published = post(p)
    comment = call(p, "POST", f"/forum/posts/{published['id']}/comments", expected=201, json={"content": "Original comment for review."})
    for resource, identifier in (("posts", published["id"]), ("comments", comment["id"])):
        target = f"/forum/{resource}/{identifier}"
        report_path = target + "/report"
        original = call(p, "POST", report_path, "outsider", 201, json={"reason": "Initial review request."})
        assert call(p, "POST", report_path, "outsider", 201, json={"reason": "Pending retry."})["id"] == original["id"]
        call(p, "POST", f"/admin/forum/reports/{original['id']}/resolve", "admin", json={"action": "dismiss", "note": "Original version acceptable."})
        unchanged = call(p, "POST", report_path, "outsider", 201, json={"reason": "Unchanged content retry."})
        assert unchanged == {"id": original["id"], "status": "dismissed"}
        call(p, "PATCH", target, json={"content": "Changed content requires a fresh moderation decision."})
        revised = call(p, "POST", report_path, "outsider", 201, json={"reason": "New content version needs review."})
        assert revised["id"] != original["id"] and revised["status"] == "pending"
        assert call(p, "POST", report_path, "outsider", 201, json={"reason": "New pending retry."})["id"] == revised["id"]
        with p.factory() as db:
            historical = db.get(ForumReport, original["id"])
            assert historical.status == "dismissed" and historical.resolution_note == "Original version acceptable."
            assert db.get(ForumReport, revised["id"]).status == "pending"


def test_moderation_rejects_stale_content_and_preserves_reviewed_version_history(product):
    p = product
    for resource in ("posts", "comments"):
        published = post(p)
        target = published if resource == "posts" else call(p, "POST", f"/forum/posts/{published['id']}/comments",
            expected=201, json={"content": "Original comment version."})
        path = f"/forum/{resource}/{target['id']}"
        report = call(p, "POST", path + "/report", "outsider", 201, json={"reason": "Please review this version."})
        old_view = next(item for item in call(p, "GET", "/admin/forum/reports", "admin") if item["id"] == report["id"])
        call(p, "PATCH", path, json={"content": "Second version before moderation."})
        response(p, "POST", f"/admin/forum/reports/{report['id']}/resolve", "admin", 409,
                 json={"action": "hide", "note": "Stale review must not change content.", "expected_target_updated_at": old_view["target_updated_at"]})
        with p.factory() as db:
            pending = db.get(ForumReport, report["id"])
            assert pending.status == "pending" and pending.resolution_snapshot is None
        current = next(item for item in call(p, "GET", "/admin/forum/reports", "admin") if item["id"] == report["id"])
        assert current["target_updated_at"] != old_view["target_updated_at"]
        decision = call(p, "POST", f"/admin/forum/reports/{report['id']}/resolve", "admin", json={
            "action": "dismiss", "note": "Second version reviewed and acceptable.", "expected_target_updated_at": current["target_updated_at"]})
        assert decision["resolution_snapshot"]["content"] == "Second version before moderation."
        call(p, "PATCH", path, json={"content": "Third version written after the earlier decision."})
        history = next(item for item in call(p, "GET", "/admin/forum/reports", "admin") if item["id"] == report["id"])
        assert history["content"] == "Second version before moderation."
        assert history["resolution_snapshot"] == decision["resolution_snapshot"]
        assert history["target_updated_at"] == current["target_updated_at"]
        revised = call(p, "POST", path + "/report", "outsider", 201, json={"reason": "Review the third version."})
        related = call(p, "POST", path + "/report", "patient", 201, json={"reason": "Another report for the same version."})
        call(p, "POST", f"/admin/forum/reports/{revised['id']}/resolve", "admin", json={"action": "hide", "note": "Third version hidden after review."})
        decisions = [item for item in call(p, "GET", "/admin/forum/reports", "admin") if item["id"] in (revised["id"], related["id"])]
        assert len(decisions) == 2 and all(item["status"] == "resolved" for item in decisions)
        assert decisions[0]["resolution_snapshot"] == decisions[1]["resolution_snapshot"]
        assert decisions[0]["content"] == "Third version written after the earlier decision."


def test_evidence_upload_validation_ownership_and_private_admin_image(product):
    p = product
    image = png()
    response(p, "POST", "/community/doctor-verification/evidence", "patient", 403, content=image, headers={"Content-Type": "image/png"})
    for content, mime in ((b"not an image", "image/png"), (image, "image/jpeg"), (image, "text/html")):
        response(p, "POST", "/community/doctor-verification/evidence", "doctor", 422, content=content, headers={"Content-Type": mime})
    response(p, "POST", "/community/doctor-verification/evidence", "doctor", 413, content=b"x" * (5 * 1024 * 1024 + 1), headers={"Content-Type": "image/png"})
    with p.factory() as db:
        assert db.query(VerificationEvidence).count() == 0
    application, actual_image = apply_doctor(p)
    other = p.client.post("/api/v1/auth/register", json={"email": "other-doctor@example.test", "password": "Test-Account-42", "display_name": "Other doctor", "role": "doctor"})
    assert other.status_code == 201
    p.sessions["other-doctor"] = other.json()["data"]
    response(p, "POST", "/community/doctor-verification", "other-doctor", 403, json={"license_number": "OTHER-LICENSE", "hospital_name": "Other hospital", "specialty": "General", "evidence_id": application["evidence_id"]})
    path = f"/admin/doctor-verifications/{application['id']}/evidence"
    response(p, "GET", path, "doctor", 403)
    response(p, "GET", path, "outsider", 403)
    assert p.client.get("/api/v1" + path).status_code == 401
    result = response(p, "GET", path, "admin")
    assert result.content == actual_image
    assert result.headers["content-type"] == "image/png"
    assert result.headers["cache-control"] == "no-store" and result.headers["x-content-type-options"] == "nosniff"
    assert len(list(p.storage.iterdir())) == 1


def test_doctor_verification_controls_live_badge_writes_and_websocket(product):
    p = product
    published = post(p)
    assert call(p, "GET", "/community/doctors") == []
    response(p, "POST", f"/forum/posts/{published['id']}/comments", "doctor", 403, json={"content": "Not verified yet."})
    application, _ = apply_doctor(p)
    assert application["status"] == "pending" and call(p, "GET", "/community/doctors") == []
    approval = approval_payload(p, application["id"])
    response(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "doctor", 403, json=approval)
    call(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", json=approval)
    assert call(p, "GET", "/auth/me", "doctor")["verification_status"] == "verified"
    assert call(p, "GET", "/community/doctors")[0]["id"] == p.sessions["doctor"]["user"]["id"]
    verified_comment = call(p, "POST", f"/forum/posts/{published['id']}/comments", "doctor", 201, json={"content": "Verified medical response."})
    assert verified_comment["author"]["is_verified_doctor"]
    assert call(p, "GET", "/forum/posts?filter=answered")[0]["id"] == published["id"]
    token = p.sessions["doctor"]["access_token"]
    with p.client.websocket_connect("/api/v1/chat/ws", subprotocols=["meditwin", "bearer." + token]) as socket:
        assert socket.accepted_subprotocol == "meditwin"
        socket.send_json({"type": "ping"})
        assert socket.receive_json() == {"type": "pong"}
        response(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", 422, json={"action": "suspend", "reason": "x"})
        call(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", json={"action": "suspend", "reason": "License suspended after review."})
        socket.send_json({"type": "ping"})
        with pytest.raises(WebSocketDisconnect) as disconnected:
            socket.receive_json()
        assert disconnected.value.code == 1008
    assert call(p, "GET", "/community/doctors") == []
    assert not call(p, "GET", f"/forum/posts/{published['id']}/comments")[0]["author"]["is_verified_doctor"]
    assert call(p, "GET", "/forum/posts?filter=answered") == []
    response(p, "POST", f"/forum/posts/{published['id']}/comments", "doctor", 403, json={"content": "Suspended doctor cannot write."})


def test_logout_revokes_live_websocket_before_message_delivery(product):
    p = product
    approve_doctor(p)
    conversation = call(p, "POST", "/chat/conversations", expected=201,
                        json={"recipient_user_id": p.sessions["doctor"]["user"]["id"], "initial_message": "Please review my question."})
    token = p.sessions["patient"]["access_token"]
    with p.client.websocket_connect("/api/v1/chat/ws", subprotocols=["meditwin", "bearer." + token]) as socket:
        logout = p.client.post("/api/v1/auth/logout", json={"refresh_token": p.sessions["patient"]["refresh_token"]})
        assert logout.status_code == 200
        sent = call(p, "POST", f"/chat/conversations/{conversation['id']}/messages", "doctor", 201, json={"content": "Persisted response after patient logout."})
        with pytest.raises(WebSocketDisconnect) as disconnected:
            socket.receive_json()
        assert disconnected.value.code in (1001, 1008)
    response(p, "GET", "/forum/topics", expected=401)
    assert call(p, "GET", f"/chat/conversations/{conversation['id']}/messages", "doctor")[-1]["id"] == sent["id"]


def test_expired_jwt_and_identity_headers_cannot_open_websocket(product):
    p = product
    claims = decode_access_token(p.sessions["patient"]["access_token"])
    claims["exp"] = now() - timedelta(seconds=1)
    expired = jwt.encode(claims, settings.JWT_SECRET, algorithm="HS256")
    for options in ({"subprotocols": ["meditwin", "bearer." + expired]},
                    {"headers": {"X-User-Id": p.sessions["patient"]["user"]["id"]}}):
        with pytest.raises(WebSocketDisconnect) as disconnected:
            with p.client.websocket_connect("/api/v1/chat/ws", **options):
                pass
        assert disconnected.value.code == 1008
    with pytest.raises(WebSocketDisconnect) as disconnected:
        with p.client.websocket_connect("/api/v1/chat/ws?token=" + p.sessions["patient"]["access_token"]):
            pass
    assert disconnected.value.code == 1008


def test_admin_cannot_approve_stale_application_or_replaced_evidence(product):
    p = product
    application, _ = apply_doctor(p)
    snapshot = approval_payload(p, application["id"])
    edited = call(p, "POST", "/community/doctor-verification", "doctor", json={
        "license_number": "TEST-LICENSE-42", "hospital_name": "Updated hospital", "specialty": "General practice", "evidence_id": application["evidence_id"]})
    assert edited["status"] == "pending"
    response(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", 409, json=snapshot)
    next_snapshot = approval_payload(p, application["id"])
    new_evidence = call(p, "POST", "/community/doctor-verification/evidence", "doctor", 201,
                        content=png(), headers={"Content-Type": "image/png"})
    call(p, "POST", "/community/doctor-verification", "doctor", json={
        "license_number": "TEST-LICENSE-42", "hospital_name": "Updated hospital", "specialty": "General practice", "evidence_id": new_evidence["id"]})
    response(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", 409, json=next_snapshot)
    assert call(p, "GET", "/community/doctor-verification", "doctor")["status"] == "pending"
    approved = call(p, "POST", f"/admin/doctor-verifications/{application['id']}/review", "admin", json=approval_payload(p, application["id"]))
    assert approved["status"] == "verified" and approved["evidence_id"] == new_evidence["id"]
