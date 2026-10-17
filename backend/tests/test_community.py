"""Community contracts exercise real SQL persistence and authenticated boundaries."""
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker
from starlette.websockets import WebSocketDisconnect

from app.core.config import settings
from app.core.database import Base
from app.modules.community import auth
from tests.community_fixtures import (COMMUNITY_TABLES, DOCTOR_ID, PATIENT_ID,
    POST_ID, PRESCRIPTION_ID, PROFILE_ID, SECOND_PATIENT_ID, seed)
from app.modules.community.models import ConsultationMessage, DoctorVerification, ForumPost
from app.modules.community.realtime import connections
from app.modules.community.router import router
from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.medication.models import Prescription, PrescriptionItem


@pytest.fixture
def community(tmp_path, monkeypatch):
    engine = create_engine(f"sqlite:///{tmp_path / 'community.db'}", connect_args={"check_same_thread": False})

    @event.listens_for(engine, "connect")
    def foreign_keys(connection, _):
        connection.execute("PRAGMA foreign_keys=ON")

    tables = [User.__table__, Profile.__table__, Prescription.__table__, PrescriptionItem.__table__]
    Base.metadata.create_all(engine, tables=tables + [model.__table__ for model in COMMUNITY_TABLES])
    factory = sessionmaker(bind=engine)
    monkeypatch.setattr(auth, "SessionLocal", factory)
    monkeypatch.setattr(settings, "COMMUNITY_ALLOW_DEV_IDENTITY", True)
    with factory() as db:
        seed(db)
    app = FastAPI()
    app.include_router(router, prefix="/api/v1")

    @app.middleware("http")
    async def trusted_test_auth(request, call_next):
        if request.headers.get("X-Test-Authenticated-User"):
            request.state.user_id = request.headers["X-Test-Authenticated-User"]
        return await call_next(request)

    with TestClient(app) as client:
        yield client, factory
    connections.connections.clear()
    engine.dispose()


def headers(user_id=PATIENT_ID):
    return {"X-User-Id": user_id}


def request(client, method, path, user_id=PATIENT_ID, **kwargs):
    return client.request(method, "/api/v1" + path, headers=headers(user_id), **kwargs)


def new_conversation(client, initiator=PATIENT_ID, recipient=DOCTOR_ID):
    result = request(client, "POST", "/chat/conversations", initiator, json={"recipient_user_id": recipient, "initial_message": "Xin chào, tôi muốn trao đổi."})
    assert result.status_code == 201, result.text
    return result.json()["data"]


def test_identity_fails_closed_and_uses_stored_account(community, monkeypatch):
    client, factory = community
    monkeypatch.setattr(settings, "COMMUNITY_ALLOW_DEV_IDENTITY", False)
    assert request(client, "GET", "/forum/topics").status_code == 401
    assert client.get("/api/v1/forum/topics?user_id=" + PATIENT_ID).status_code == 401
    assert client.get("/api/v1/forum/topics", headers={"X-Test-Authenticated-User": PATIENT_ID}).status_code == 200
    with pytest.raises(WebSocketDisconnect):
        with client.websocket_connect("/api/v1/chat/ws?user_id=" + PATIENT_ID):
            pass
    monkeypatch.setattr(settings, "COMMUNITY_ALLOW_DEV_IDENTITY", True)
    assert client.get("/api/v1/forum/topics", headers={"X-User-Id": "bad-id"}).status_code == 401
    # An arbitrary role header never grants doctor privileges.
    assert client.get("/api/v1/chat/patients", headers={**headers(), "X-User-Role": "doctor"}).status_code == 403
    with factory() as db:
        db.get(User, PATIENT_ID).status = "suspended"
        db.commit()
    assert request(client, "GET", "/forum/topics").status_code == 403


def test_forum_persistence_filters_nested_replies_and_owner_permissions(community):
    client, factory = community
    topic = request(client, "GET", "/forum/topics").json()["data"][1]
    result = request(client, "POST", "/forum/posts", json={"topic_id": topic["id"], "title": "  Câu hỏi mới  ", "content": "Nội dung câu hỏi"})
    assert result.status_code == 201
    post = result.json()["data"]
    assert post["title"] == "Câu hỏi mới"
    assert post["author"]["id"] == PATIENT_ID and post["can_delete"]
    with factory() as db:
        assert db.get(ForumPost, post["id"]).title == "Câu hỏi mới"
    feed = request(client, "GET", "/forum/posts?q=Câu hỏi mới&topic_id=" + topic["id"] + "&filter=mine").json()["data"]
    assert [p["id"] for p in feed] == [post["id"]]
    assert request(client, "POST", "/forum/posts", json={"topic_id": topic["id"], "title": " ", "content": "abc"}).status_code == 422
    comment = request(client, "POST", f"/forum/posts/{post['id']}/comments", DOCTOR_ID, json={"content": "Phản hồi của bác sĩ"}).json()["data"]
    assert comment["author"]["is_verified_doctor"]
    reply = request(client, "POST", f"/forum/posts/{post['id']}/comments", json={"content": "Cảm ơn", "parent_comment_id": comment["id"]})
    assert reply.status_code == 201 and reply.json()["data"]["parent_comment_id"] == comment["id"]
    assert request(client, "POST", f"/forum/posts/{POST_ID}/comments", json={"content": "Sai bài viết", "parent_comment_id": comment["id"]}).status_code == 400
    answered = request(client, "GET", "/forum/posts?filter=answered").json()["data"]
    assert post["id"] in [p["id"] for p in answered]
    assert request(client, "DELETE", f"/forum/posts/{post['id']}", DOCTOR_ID).status_code == 403
    assert request(client, "DELETE", f"/forum/posts/{post['id']}").status_code == 204
    assert request(client, "GET", f"/forum/posts/{post['id']}").status_code == 404
    assert request(client, "GET", f"/forum/posts/{post['id']}/comments").status_code == 404


def test_badge_tracks_verification_and_unverified_doctor_cannot_consult(community):
    client, factory = community
    assert len(request(client, "GET", "/community/doctors").json()["data"]) == 1
    with factory() as db:
        db.query(DoctorVerification).filter_by(doctor_user_id=DOCTOR_ID).one().status = "suspended"
        db.commit()
    assert request(client, "GET", "/community/doctors").json()["data"] == []
    comments = request(client, "GET", f"/forum/posts/{POST_ID}/comments").json()["data"]
    assert not comments[0]["author"]["is_verified_doctor"]
    assert request(client, "GET", "/forum/posts?filter=answered").json()["data"] == []
    assert request(client, "POST", f"/forum/posts/{POST_ID}/comments", DOCTOR_ID, json={"content": "Không được phép"}).status_code == 403
    assert request(client, "GET", "/chat/patients?q=Demo", DOCTOR_ID).status_code == 403
    assert request(client, "POST", "/chat/conversations", json={"recipient_user_id": DOCTOR_ID}).status_code == 403


def test_likes_toggle_and_reports_are_idempotent(community):
    client, _ = community
    assert request(client, "POST", f"/forum/posts/{POST_ID}/like").json()["data"] == {"liked": True, "likes_count": 1}
    assert request(client, "POST", f"/forum/posts/{POST_ID}/like").json()["data"] == {"liked": False, "likes_count": 0}
    report = request(client, "POST", f"/forum/posts/{POST_ID}/report", json={"reason": "Thông tin cần kiểm tra"}).json()["data"]
    assert request(client, "POST", f"/forum/posts/{POST_ID}/report", json={"reason": "Báo cáo lại"}).json()["data"] == report
    assert request(client, "POST", f"/forum/posts/{POST_ID}/report", json={"reason": " "}).status_code == 422


def test_doctor_request_requires_patient_acceptance_and_preserves_rejection(community):
    client, _ = community
    conversation = new_conversation(client, DOCTOR_ID, PATIENT_ID)
    cid = conversation["id"]
    assert conversation["status"] == "pending" and conversation["source_type"] == "direct_request"
    assert len(request(client, "GET", f"/chat/conversations/{cid}/messages").json()["data"]) == 1
    assert request(client, "POST", f"/chat/conversations/{cid}/messages", DOCTOR_ID, json={"content": "Tin thứ hai"}).status_code == 409
    assert request(client, "POST", f"/chat/conversations/{cid}/messages", json={"content": "Tin trước khi chấp nhận"}).status_code == 409
    assert request(client, "POST", f"/chat/conversations/{cid}/respond", DOCTOR_ID, json={"accept": True}).status_code == 403
    assert request(client, "GET", f"/chat/conversations/{cid}/messages", SECOND_PATIENT_ID).status_code == 404
    assert request(client, "POST", f"/chat/conversations/{cid}/respond", json={"accept": False}).json()["data"]["status"] == "rejected"
    assert request(client, "GET", "/chat/conversations").json()["data"] == []
    assert new_conversation(client, DOCTOR_ID, PATIENT_ID)["status"] == "rejected"
    assert request(client, "POST", f"/chat/conversations/{cid}/respond", json={"accept": True}).status_code == 409
    # A patient's explicit new consultation request reopens their own rejected thread.
    assert new_conversation(client)["status"] == "active"


def test_patient_starts_active_and_unread_state_is_persisted(community, monkeypatch):
    client, factory = community
    conversation = new_conversation(client)
    cid = conversation["id"]
    assert conversation["status"] == "active"
    assert new_conversation(client)["id"] == cid
    assert request(client, "GET", "/chat/conversations", DOCTOR_ID).json()["data"][0]["unread_count"] == 1
    published = []

    async def publish(conversation_id, event):
        published.append(event)

    monkeypatch.setattr(connections, "publish", publish)
    assert request(client, "POST", f"/chat/conversations/{cid}/read", DOCTOR_ID).json()["data"] == {"unread_count": 0}
    assert request(client, "POST", f"/chat/conversations/{cid}/read", DOCTOR_ID).status_code == 200
    assert [event["type"] for event in published] == ["conversation.read"]
    with factory() as db:
        assert db.query(ConsultationMessage).filter_by(conversation_id=cid).one().read_at is not None
    patients = request(client, "GET", "/chat/patients", DOCTOR_ID).json()["data"]
    assert [p["id"] for p in patients] == [PATIENT_ID]
    assert "email" not in patients[0] and "date_of_birth" not in patients[0]


def test_patient_accepts_doctor_request_and_can_exchange_messages(community):
    client, _ = community
    cid = new_conversation(client, DOCTOR_ID, PATIENT_ID)["id"]
    assert request(client, "POST", f"/chat/conversations/{cid}/respond", json={"accept": True}).json()["data"]["status"] == "active"
    sent = request(client, "POST", f"/chat/conversations/{cid}/messages", DOCTOR_ID, json={"content": "Có thể trao đổi ngay"})
    assert sent.status_code == 201 and sent.json()["data"]["sender"]["is_verified_doctor"]
    assert len(request(client, "GET", f"/chat/conversations/{cid}/messages?limit=1").json()["data"]) == 1


def test_attachments_are_owned_server_snapshots_only(community):
    client, factory = community
    cid = new_conversation(client)["id"]
    cards = request(client, "GET", "/chat/attachments").json()["data"]
    assert [card["id"] for card in cards] == [PRESCRIPTION_ID]
    assert request(client, "GET", "/chat/attachments", SECOND_PATIENT_ID).json()["data"] == []
    assert request(client, "GET", "/chat/attachments", DOCTOR_ID).status_code == 403
    payload = {"content": "Mời bác sĩ xem thẻ", "attachment_type": "prescription_card", "attachment_id": PRESCRIPTION_ID}
    sent = request(client, "POST", f"/chat/conversations/{cid}/messages", json=payload)
    assert sent.status_code == 201
    snapshot = sent.json()["data"]["attachment"]
    assert snapshot["id"] == PRESCRIPTION_ID and snapshot["diagnosis"] == "Đơn thuốc minh họa"
    with factory() as db:
        db.get(Prescription, PRESCRIPTION_ID).diagnosis = "Nội dung đã thay đổi"
        db.commit()
    assert request(client, "GET", f"/chat/conversations/{cid}/messages", DOCTOR_ID).json()["data"][-1]["attachment"] == snapshot
    assert request(client, "POST", f"/chat/conversations/{cid}/messages", DOCTOR_ID, json=payload).status_code == 403
    other_cid = new_conversation(client, SECOND_PATIENT_ID, DOCTOR_ID)["id"]
    assert request(client, "POST", f"/chat/conversations/{other_cid}/messages", SECOND_PATIENT_ID, json=payload).status_code == 403
    assert request(client, "POST", f"/chat/conversations/{cid}/messages", json={**payload, "attachment_snapshot": {"fake": True}}).status_code == 422
    assert request(client, "POST", f"/chat/conversations/{cid}/messages", json={"content": " "}).status_code == 422


def test_websocket_delivery_excludes_nonparticipants_and_rechecks_revocation(community):
    client, factory = community
    cid = new_conversation(client)["id"]
    with client.websocket_connect("/api/v1/chat/ws?user_id=" + DOCTOR_ID) as doctor_ws:
        with client.websocket_connect("/api/v1/chat/ws?user_id=" + SECOND_PATIENT_ID) as unrelated_ws:
            result = request(client, "POST", f"/chat/conversations/{cid}/messages", json={"content": "Tin nhắn thời gian thực"})
            assert result.status_code == 201
            event = doctor_ws.receive_json()
            assert event["type"] == "message.created" and event["message"]["content"] == "Tin nhắn thời gian thực"
            unrelated_ws.send_json({"type": "ping"})
            assert unrelated_ws.receive_json() == {"type": "pong"}
            unrelated_ws.send_json({"conversation_id": cid, "content": "Không được phép"})
            assert unrelated_ws.receive_json()["status"] == 404
            with factory() as db:
                db.query(DoctorVerification).filter_by(doctor_user_id=DOCTOR_ID).one().status = "suspended"
                db.commit()
            doctor_ws.send_json({"type": "ping"})
            with pytest.raises(WebSocketDisconnect) as disconnected:
                doctor_ws.receive_json()
            assert disconnected.value.code == 1008
    assert request(client, "GET", f"/chat/conversations/{cid}/messages").status_code == 403


def test_test_fixtures_are_repeatable_and_only_used_in_isolated_database(community):
    _, factory = community
    with factory() as db:
        seed(db)
        assert db.query(User).count() == 3
        assert db.query(DoctorVerification).count() == 1
        assert db.query(ForumPost).count() == 1
