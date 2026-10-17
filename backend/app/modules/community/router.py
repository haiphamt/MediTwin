import asyncio
import json
import time
from datetime import datetime
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, Request, Response, WebSocket, WebSocketDisconnect
from sqlalchemy.exc import IntegrityError

from app.modules.community.auth import community_db, identity_from_connection, open_session
from app.modules.community.realtime import connections
from app.modules.community.schemas import (CommentCreate, ConversationCreate,
    ConversationRespond, MessageCreate, PostCreate, ReportCreate, PostUpdate, CommentUpdate, DoctorApplication)
from app.modules.community.service import CommunityService
from app.core.schemas import api_success
from app.modules.community.verification_service import own_verification, store_evidence, submit_verification


router = APIRouter(tags=["Community - Diễn đàn & Tư vấn"])


def service(db=Depends(community_db)):
    return CommunityService(db)


def commit(svc):
    try:
        svc.db.commit()
    except IntegrityError:
        svc.db.rollback()
        raise HTTPException(409, "Dữ liệu vừa được cập nhật. Vui lòng tải lại và thử lại.")


@router.get("/forum/topics")
def topics(svc=Depends(service)):
    return api_success(svc.topics())


@router.get("/forum/posts")
def posts(q: str | None = Query(None, max_length=200), topic_id: UUID | None = None,
          filter: Literal["all", "mine", "answered", "unanswered"] = "all",
          limit: int = Query(100, ge=1, le=100), offset: int = Query(0, ge=0), svc=Depends(service)):
    data = svc.posts(q, topic_id, filter, limit, offset)
    return api_success(data, {"offset": offset, "limit": limit, "has_more": len(data) == limit})


@router.post("/forum/posts", status_code=201)
def create_post(data: PostCreate, svc=Depends(service)):
    result = svc.create_post(data)
    commit(svc)
    return api_success(result)


@router.get("/forum/posts/{post_id}")
def post(post_id: UUID, svc=Depends(service)):
    return api_success(svc.post_view(svc.get_post(post_id)))


@router.patch("/forum/posts/{post_id}")
def update_post(post_id: UUID, data: PostUpdate, svc=Depends(service)):
    result = svc.update_post(post_id, data)
    commit(svc)
    return api_success(result)


@router.delete("/forum/posts/{post_id}", status_code=204)
def delete_post(post_id: UUID, svc=Depends(service)):
    svc.delete_post(post_id)
    commit(svc)
    return Response(status_code=204)


@router.get("/forum/posts/{post_id}/comments")
def comments(post_id: UUID, svc=Depends(service)):
    return api_success(svc.comments(post_id))


@router.post("/forum/posts/{post_id}/comments", status_code=201)
def create_comment(post_id: UUID, data: CommentCreate, svc=Depends(service)):
    result = svc.create_comment(post_id, data)
    commit(svc)
    return api_success(result)


@router.patch("/forum/comments/{comment_id}")
def update_comment(comment_id: UUID, data: CommentUpdate, svc=Depends(service)):
    result = svc.update_comment(comment_id, data)
    commit(svc)
    return api_success(result)


@router.delete("/forum/comments/{comment_id}", status_code=204)
def delete_comment(comment_id: UUID, svc=Depends(service)):
    svc.delete_comment(comment_id)
    commit(svc)
    return Response(status_code=204)


@router.post("/forum/comments/{comment_id}/report", status_code=201)
def report_comment(comment_id: UUID, data: ReportCreate, svc=Depends(service)):
    comment = svc.get_comment(comment_id)
    result = svc.report(comment.post_id, data, comment_id)
    commit(svc)
    return api_success(result)


@router.post("/forum/posts/{post_id}/like")
def like(post_id: UUID, svc=Depends(service)):
    result = svc.toggle_like(post_id)
    commit(svc)
    return api_success(result)


@router.post("/forum/posts/{post_id}/report", status_code=201)
def report(post_id: UUID, data: ReportCreate, svc=Depends(service)):
    result = svc.report(post_id, data)
    commit(svc)
    return api_success(result)


@router.get("/community/doctors")
def doctors(svc=Depends(service)):
    return api_success(svc.doctors())


@router.get("/community/doctor-verification")
def doctor_verification(svc=Depends(service)):
    return api_success(own_verification(svc))


@router.post("/community/doctor-verification")
def apply_doctor(data: DoctorApplication, svc=Depends(service)):
    result = submit_verification(svc, data)
    commit(svc)
    return api_success(result)


@router.post("/community/doctor-verification/evidence", status_code=201)
async def upload_evidence(request: Request, svc=Depends(service)):
    content = bytearray()
    async for chunk in request.stream():
        content.extend(chunk)
        if len(content) > 5 * 1024 * 1024:
            raise HTTPException(413, "Ảnh chứng chỉ phải có dung lượng tối đa 5 MB.")
    result = store_evidence(svc, bytes(content), request.headers.get("Content-Type", "").split(";")[0])
    commit(svc)
    return api_success(result)


@router.get("/chat/patients")
def patients(q: str | None = Query(None, max_length=200), svc=Depends(service)):
    return api_success(svc.patients(q))


@router.get("/chat/attachments")
def attachments(limit: int = Query(100, ge=1, le=100), offset: int = Query(0, ge=0), svc=Depends(service)):
    return api_success(svc.attachments(limit, offset))


@router.get("/chat/conversations")
def conversations(svc=Depends(service)):
    return api_success(svc.conversations())


@router.post("/chat/conversations", status_code=201)
async def create_conversation(data: ConversationCreate, svc=Depends(service)):
    result = svc.create_conversation(data)
    commit(svc)
    await connections.publish(result["id"], {"type": "conversation.updated", "conversation_id": result["id"]})
    return api_success(result)


@router.get("/chat/conversations/{conversation_id}")
def conversation(conversation_id: UUID, svc=Depends(service)):
    return api_success(svc.conversation_view(svc.get_conversation(conversation_id)))


@router.post("/chat/conversations/{conversation_id}/respond")
async def respond(conversation_id: UUID, data: ConversationRespond, svc=Depends(service)):
    result = svc.respond(conversation_id, data.accept)
    commit(svc)
    await connections.publish(str(conversation_id), {"type": "conversation.updated", "conversation_id": str(conversation_id)})
    return api_success(result)


@router.get("/chat/conversations/{conversation_id}/messages")
def messages(conversation_id: UUID, limit: int = Query(100, ge=1, le=200), before: datetime | None = None, svc=Depends(service)):
    return api_success(svc.messages(conversation_id, limit, before))


@router.post("/chat/conversations/{conversation_id}/messages", status_code=201)
async def create_message(conversation_id: UUID, data: MessageCreate, svc=Depends(service)):
    result = svc.create_message(conversation_id, data)
    commit(svc)
    await connections.publish(str(conversation_id), {"type": "message.created", "conversation_id": str(conversation_id), "message": result})
    return api_success(result)


@router.post("/chat/conversations/{conversation_id}/read")
async def read(conversation_id: UUID, svc=Depends(service)):
    result = svc.mark_read(conversation_id)
    commit(svc)
    if svc.db.info.get("community_read_changed"):
        await connections.publish(str(conversation_id), {"type": "conversation.read", "conversation_id": str(conversation_id), "user_id": svc.user_id})
    return api_success(result)


@router.websocket("/chat/ws")
async def websocket_chat(websocket: WebSocket):
    try:
        user_id = identity_from_connection(websocket)
        with open_session(user_id) as db:
            CommunityService(db).require_writer()
    except HTTPException:
        await websocket.close(code=1008)
        return
    protocols = [p.strip() for p in websocket.headers.get("Sec-WebSocket-Protocol", "").split(",")]
    await websocket.accept(subprotocol="meditwin" if "meditwin" in protocols else None)
    connections.add(user_id, websocket)
    try:
        while True:
            try:
                try:
                    frame = await asyncio.wait_for(websocket.receive_json(), timeout=25)
                except asyncio.TimeoutError:
                    if getattr(websocket.state, "token_exp", float("inf")) <= time.time():
                        await websocket.close(code=1008)
                        break
                    if getattr(websocket.state, "access_token", None):
                        try:
                            identity_from_connection(websocket)
                        except HTTPException:
                            await websocket.close(code=1008)
                            break
                    with open_session(user_id) as db:
                        CommunityService(db).require_writer()
                    continue
                if getattr(websocket.state, "access_token", None):
                    identity_from_connection(websocket)
                with open_session(user_id) as db:
                    svc = CommunityService(db)
                    svc.require_writer()
                    if frame == {"type": "ping"}:
                        await websocket.send_json({"type": "pong"})
                        continue
                    if not isinstance(frame, dict):
                        raise ValueError("Tin nhắn không hợp lệ.")
                    conversation_id = str(UUID(str(frame.pop("conversation_id", ""))))
                    frame.pop("type", None)
                    result = svc.create_message(conversation_id, MessageCreate.model_validate(frame))
                    commit(svc)
                await connections.publish(conversation_id, {"type": "message.created", "conversation_id": conversation_id, "message": result})
            except HTTPException as exc:
                if exc.status_code in (401, 403):
                    await websocket.close(code=1008)
                    break
                await websocket.send_json({"type": "error", "status": exc.status_code, "detail": exc.detail})
            except IntegrityError:
                await websocket.send_json({"type": "error", "status": 409, "detail": "Dữ liệu vừa được cập nhật. Vui lòng thử lại."})
            except (ValueError, TypeError, json.JSONDecodeError):
                await websocket.send_json({"type": "error", "status": 422, "detail": "Tin nhắn không hợp lệ."})
    except WebSocketDisconnect:
        pass
    finally:
        connections.remove(user_id, websocket)
