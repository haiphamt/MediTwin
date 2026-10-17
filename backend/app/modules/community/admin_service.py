from pathlib import Path
from datetime import timezone

from fastapi import HTTPException
from sqlalchemy import func

from app.core.config import settings
from app.modules.community.models import DoctorVerification, ForumComment, ForumPost, ForumReport, ForumTopic, VerificationEvidence, now
from app.modules.community.service import CommunityService, timestamp
from app.modules.identity.models import User


def evidence_directory():
    return Path(getattr(settings, "COMMUNITY_EVIDENCE_DIR", Path(__file__).resolve().parents[3] / ".runtime" / "verifications")).resolve()


def evidence_path(evidence):
    directory = evidence_directory()
    target = (directory / evidence.storage_key).resolve()
    if target.parent != directory or not target.is_file():
        raise HTTPException(404, "Không tìm thấy ảnh chứng chỉ.")
    return target


class AdminCommunityService(CommunityService):
    def __init__(self, db, user_id=None):
        super().__init__(db, user_id)
        if self.actor.role != "admin":
            raise HTTPException(403, "Chỉ quản trị viên được thực hiện thao tác này.")

    def overview(self):
        return {
            "posts": self.db.query(ForumPost).filter_by(status="published", deleted_at=None).count(),
            "comments": self.db.query(ForumComment).filter_by(status="published", deleted_at=None).count(),
            "pending_reports": self.db.query(ForumReport).filter_by(status="pending").count(),
            "topics": self.db.query(ForumTopic).filter_by(is_active=True).count(),
            "pending_doctors": self.db.query(DoctorVerification).filter_by(status="pending").count(),
        }

    def topic_view(self, topic):
        return {"id": str(topic.id), "name": topic.name, "description": topic.description or "", "icon": topic.icon,
                "sort_order": topic.sort_order, "is_active": topic.is_active,
                "posts_count": self.db.query(ForumPost).filter_by(topic_id=topic.id, deleted_at=None).count()}

    def all_topics(self):
        return [self.topic_view(t) for t in self.db.query(ForumTopic).order_by(ForumTopic.sort_order, ForumTopic.name).all()]

    def save_topic(self, data, topic_id=None):
        topic = self.db.get(ForumTopic, str(topic_id)) if topic_id else ForumTopic()
        if not topic:
            raise HTTPException(404, "Không tìm thấy chủ đề.")
        values = data.model_dump(exclude_unset=bool(topic_id))
        if any(value is None for value in values.values()):
            raise HTTPException(422, "Thông tin chủ đề không được để trống.")
        if "name" in values:
            other = self.db.query(ForumTopic).filter(func.lower(ForumTopic.name) == values["name"].lower()).first()
            if other and other.id != topic.id:
                raise HTTPException(409, "Tên chủ đề đã tồn tại. Bạn có thể khôi phục chủ đề đã lưu trữ.")
        for key, value in values.items():
            setattr(topic, key, value)
        self.db.add(topic)
        self.db.flush()
        return self.topic_view(topic)

    def archive_topic(self, topic_id):
        topic = self.db.get(ForumTopic, str(topic_id))
        if not topic:
            raise HTTPException(404, "Không tìm thấy chủ đề.")
        topic.is_active = False
        self.db.flush()
        return self.topic_view(topic)

    def report_view(self, report):
        target = self.db.get(ForumComment, report.comment_id) if report.comment_id else self.db.get(ForumPost, report.post_id)
        snapshot = report.resolution_snapshot if report.status != "pending" else None
        return {
            "id": str(report.id), "target_type": "comment" if report.comment_id else "post",
            "target_id": str(report.comment_id or report.post_id), "post_id": str(report.post_id),
            "content": snapshot["content"] if snapshot else target.content,
            "title": snapshot["title"] if snapshot else getattr(target, "title", None),
            "target_status": snapshot["status"] if snapshot else target.status,
            "target_updated_at": snapshot["updated_at"] if snapshot else timestamp(target.updated_at),
            "author": self.author(target.author_user_id), "reporter": self.author(report.reporter_user_id),
            "reason": report.reason, "status": report.status, "created_at": timestamp(report.created_at),
            "resolved_at": timestamp(report.resolved_at), "resolution_note": report.resolution_note,
            "resolved_by_user_id": report.resolved_by_user_id,
            "resolution_snapshot": snapshot,
        }

    def reports(self, status=None, target_type=None, offset=0, limit=30):
        query = self.db.query(ForumReport)
        if status:
            query = query.filter_by(status=status)
        if target_type:
            query = query.filter(ForumReport.comment_id.is_(None) if target_type == "post" else ForumReport.comment_id.is_not(None))
        total = query.count()
        return [self.report_view(r) for r in query.order_by(ForumReport.created_at.desc(), ForumReport.id).offset(offset).limit(limit)], total

    def resolve_report(self, report_id, data):
        report = self.db.query(ForumReport).filter_by(id=str(report_id)).first()
        if not report:
            raise HTTPException(404, "Không tìm thấy báo cáo.")
        # Lock the target before any report so simultaneous decisions share one
        # lock order, including a hide that resolves every pending report.
        model = ForumComment if report.comment_id else ForumPost
        target = self.db.query(model).filter_by(id=report.comment_id or report.post_id).populate_existing().with_for_update().first()
        if not target:
            raise HTTPException(404, "Không tìm thấy nội dung được báo cáo.")
        report = self.db.query(ForumReport).filter_by(id=str(report_id)).populate_existing().with_for_update().one()
        if report.status != "pending":
            raise HTTPException(409, "Báo cáo đã được xử lý. Vui lòng tải lại danh sách.")
        current_updated = target.updated_at.replace(tzinfo=target.updated_at.tzinfo or timezone.utc)
        expected_updated = data.expected_target_updated_at.replace(tzinfo=data.expected_target_updated_at.tzinfo or timezone.utc)
        if expected_updated != current_updated:
            raise HTTPException(409, "Nội dung đã thay đổi. Vui lòng tải lại và xem phiên bản mới nhất trước khi quyết định.")
        targets = self.db.query(ForumReport).filter_by(post_id=report.post_id, comment_id=report.comment_id, status="pending")
        if data.action == "hide":
            if target.status != "deleted":
                target.status = "hidden"
            # One decision hides the target for all reporters; retain every reason.
            decisions = targets.with_for_update().all()
        else:
            decisions = [report]
        snapshot = {"title": getattr(target, "title", None), "content": target.content,
                    "status": target.status, "updated_at": timestamp(current_updated)}
        for decision in decisions:
            decision.status = "resolved" if data.action == "hide" else "dismissed"
            decision.resolved_at = now()
            decision.resolved_by_user_id = self.user_id
            decision.resolution_note = data.note
            decision.resolution_snapshot = snapshot
        self.db.flush()
        return self.report_view(report)

    def verification_view(self, verification):
        user = self.db.get(User, verification.doctor_user_id)
        return {"id": str(verification.id), "doctor_user_id": str(verification.doctor_user_id),
                "display_name": user.display_name, "email": user.email,
                "license_number": verification.license_number, "hospital_name": verification.hospital_name,
                "specialty": verification.specialty, "status": verification.status,
                "verified_at": timestamp(verification.verified_at), "reject_reason": verification.reject_reason,
                "evidence_id": verification.evidence_id, "created_at": timestamp(verification.created_at),
                "updated_at": timestamp(verification.updated_at)}

    def verifications(self, status=None, offset=0, limit=30):
        query = self.db.query(DoctorVerification)
        if status:
            query = query.filter_by(status=status)
        total = query.count()
        return [self.verification_view(v) for v in query.order_by(DoctorVerification.created_at, DoctorVerification.id).offset(offset).limit(limit)], total

    def review_doctor(self, verification_id, data):
        verification = self.db.query(DoctorVerification).filter_by(id=str(verification_id)).with_for_update().first()
        if not verification:
            raise HTTPException(404, "Không tìm thấy hồ sơ bác sĩ.")
        if data.action == "approve" and (not data.expected_evidence_id or not data.expected_updated_at):
            raise HTTPException(422, "Vui lòng mở ảnh chứng chỉ và tải hồ sơ mới nhất trước khi phê duyệt.")
        if data.expected_updated_at:
            current_updated = verification.updated_at.replace(tzinfo=verification.updated_at.tzinfo or timezone.utc)
            if data.expected_updated_at != current_updated or (data.expected_evidence_id and str(data.expected_evidence_id) != str(verification.evidence_id)):
                raise HTTPException(409, "Hồ sơ đã thay đổi. Vui lòng tải lại và xem chứng chỉ mới nhất trước khi quyết định.")
        if data.action == "approve":
            evidence = self.db.get(VerificationEvidence, verification.evidence_id) if verification.evidence_id else None
            if not evidence or evidence.user_id != verification.doctor_user_id:
                raise HTTPException(409, "Hồ sơ chưa có ảnh chứng chỉ hợp lệ để xét duyệt.")
            evidence_path(evidence)
            duplicate = self.db.query(DoctorVerification).filter(func.lower(DoctorVerification.license_number) == verification.license_number.lower(), DoctorVerification.status == "verified", DoctorVerification.id != verification.id).first()
            if duplicate:
                raise HTTPException(409, "Số giấy phép này đã được xác minh cho một tài khoản khác.")
            verification.status, verification.verified_at, verification.reject_reason = "verified", now(), None
        else:
            if len(data.reason.strip()) < 3:
                raise HTTPException(422, "Vui lòng nhập lý do từ chối hoặc đình chỉ.")
            if data.action == "suspend" and verification.status != "verified":
                raise HTTPException(409, "Chỉ đình chỉ hồ sơ đang được xác minh.")
            verification.status = "suspended" if data.action == "suspend" else "rejected"
            verification.reject_reason = data.reason
        self.db.flush()
        return self.verification_view(verification)
