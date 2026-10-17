from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query
from fastapi.responses import FileResponse

from app.core.schemas import api_success
from app.modules.community.auth import community_db
from app.modules.community.admin_service import AdminCommunityService, evidence_path
from app.modules.community.models import DoctorVerification, VerificationEvidence
from app.modules.community.router import commit
from app.modules.community.schemas import DoctorReview, ReportResolve, TopicCreate, TopicUpdate

router = APIRouter(prefix="/admin", tags=["Community administration"])


def admin_service(db=Depends(community_db)):
    return AdminCommunityService(db)


@router.get("/forum/overview")
def overview(svc=Depends(admin_service)):
    return api_success(svc.overview())


@router.get("/forum/topics")
def topics(svc=Depends(admin_service)):
    return api_success(svc.all_topics())


@router.post("/forum/topics", status_code=201)
def create_topic(data: TopicCreate, svc=Depends(admin_service)):
    result = svc.save_topic(data)
    commit(svc)
    return api_success(result)


@router.patch("/forum/topics/{topic_id}")
def update_topic(topic_id: UUID, data: TopicUpdate, svc=Depends(admin_service)):
    result = svc.save_topic(data, topic_id)
    commit(svc)
    return api_success(result)


@router.delete("/forum/topics/{topic_id}")
def archive_topic(topic_id: UUID, svc=Depends(admin_service)):
    result = svc.archive_topic(topic_id)
    commit(svc)
    return api_success(result)


@router.get("/forum/reports")
def reports(status: Literal["pending", "resolved", "dismissed"] | None = None,
            type: Literal["post", "comment"] | None = None,
            offset: int = Query(0, ge=0), limit: int = Query(30, ge=1, le=100), svc=Depends(admin_service)):
    data, total = svc.reports(status, type, offset, limit)
    return api_success(data, {"offset": offset, "limit": limit, "total": total, "has_more": offset + len(data) < total})


@router.post("/forum/reports/{report_id}/resolve")
def resolve_report(report_id: UUID, data: ReportResolve, svc=Depends(admin_service)):
    result = svc.resolve_report(report_id, data)
    commit(svc)
    return api_success(result)


@router.get("/doctor-verifications")
def verifications(status: Literal["pending", "verified", "rejected", "suspended"] | None = None,
                  offset: int = Query(0, ge=0), limit: int = Query(30, ge=1, le=100), svc=Depends(admin_service)):
    data, total = svc.verifications(status, offset, limit)
    return api_success(data, {"offset": offset, "limit": limit, "total": total, "has_more": offset + len(data) < total})


@router.get("/doctor-verifications/{verification_id}/evidence")
def evidence(verification_id: UUID, svc=Depends(admin_service)):
    verification = svc.db.get(DoctorVerification, str(verification_id))
    record = svc.db.get(VerificationEvidence, verification.evidence_id) if verification and verification.evidence_id else None
    if not record or record.user_id != verification.doctor_user_id:
        raise HTTPException(404, "Không tìm thấy ảnh chứng chỉ.")
    return FileResponse(evidence_path(record), media_type=record.mime_type,
                        headers={"Cache-Control": "no-store", "X-Content-Type-Options": "nosniff"})


@router.post("/doctor-verifications/{verification_id}/review")
def review(verification_id: UUID, data: DoctorReview, svc=Depends(admin_service)):
    result = svc.review_doctor(verification_id, data)
    commit(svc)
    return api_success(result)
