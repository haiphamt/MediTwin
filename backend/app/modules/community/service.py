from datetime import timezone

from fastapi import HTTPException
from sqlalchemy import func, or_, text

from app.modules.health.models import Profile
from app.modules.identity.models import User
from app.modules.medication.models import Prescription
from app.modules.community.models import (ConsultationMessage, Conversation,
    DoctorVerification, ForumComment, ForumLike, ForumPost, ForumReport, ForumTopic, now)
from app.modules.community.schemas import MessageCreate
from app.modules.community.policy import validate_content


def timestamp(value):
    if value is None:
        return None
    return value.replace(tzinfo=value.tzinfo or timezone.utc).isoformat()


class CommunityService:
    def __init__(self, db, user_id=None):
        self.db = db
        self.user_id = user_id or db.info["community_user_id"]
        self._directory = {}
        self.actor = db.get(User, self.user_id)
        if not self.actor:
            raise HTTPException(401, "Tài khoản không tồn tại. Vui lòng đăng nhập lại.")
        if self.actor.status != "active" or self.actor.deleted_at is not None:
            raise HTTPException(403, "Tài khoản hiện không được phép sử dụng cộng đồng.")

    def directory_user(self, user_id):
        if user_id not in self._directory:
            if self.db.bind.dialect.name == "postgresql":
                user = self.db.execute(text("SELECT * FROM community.public_user_profiles() WHERE id = :id"), {"id": str(user_id)}).mappings().first()
                self._directory[user_id] = dict(user) if user else None
            else:
                user = self.db.get(User, user_id)
                verification = self.db.query(DoctorVerification).filter_by(doctor_user_id=user_id).first()
                self._directory[user_id] = None if user is None or user.deleted_at else {
                    "id": str(user.id), "display_name": user.display_name, "role": user.role,
                    "status": user.status,
                    "is_verified_doctor": bool(user.role == "doctor" and user.status == "active" and verification and verification.status == "verified"),
                    "specialty": verification.specialty if verification else None,
                    "hospital_name": verification.hospital_name if verification else None,
                }
        return self._directory[user_id]

    def author(self, user_id):
        user = self.directory_user(user_id)
        if not user:
            return {"id": str(user_id), "display_name": "Người dùng", "role": "patient", "is_verified_doctor": False, "specialty": None, "hospital_name": None}
        return {key: user[key] for key in ("id", "display_name", "role", "is_verified_doctor", "specialty", "hospital_name")}

    def require_writer(self):
        if self.actor.role == "doctor" and not self.author(self.user_id)["is_verified_doctor"]:
            raise HTTPException(403, "Bác sĩ cần được xác thực để đăng bài, trả lời và tư vấn.")

    def require_doctor(self):
        if self.actor.role != "doctor" or not self.author(self.user_id)["is_verified_doctor"]:
            raise HTTPException(403, "Chỉ bác sĩ đã xác thực mới được truy cập danh sách bệnh nhân.")

    def topics(self):
        return [{"id": str(t.id), "name": t.name, "description": t.description, "icon": t.icon, "sort_order": t.sort_order, "is_active": t.is_active}
                for t in self.db.query(ForumTopic).filter_by(is_active=True).order_by(ForumTopic.sort_order, ForumTopic.name).all()]

    def get_post(self, post_id, lock=False):
        query = self.db.query(ForumPost).filter_by(id=str(post_id), status="published", deleted_at=None)
        post = query.with_for_update().first() if lock else query.first()
        if not post:
            raise HTTPException(404, "Bài viết không tồn tại hoặc đã được gỡ.")
        return post

    def post_view(self, post):
        comments = self.db.query(ForumComment).filter_by(post_id=post.id, deleted_at=None, status="published").all()
        return {
            "id": str(post.id), "topic_id": str(post.topic_id),
            "topic_name": self.db.get(ForumTopic, post.topic_id).name,
            "title": post.title, "content": post.content, "author": self.author(post.author_user_id),
            "created_at": timestamp(post.created_at), "updated_at": timestamp(post.updated_at),
            "likes_count": self.db.query(ForumLike).filter_by(post_id=post.id).count(),
            "comments_count": len(comments),
            "liked_by_me": self.db.query(ForumLike).filter_by(post_id=post.id, user_id=self.user_id).first() is not None,
            "is_answered": any(self.author(c.author_user_id)["is_verified_doctor"] for c in comments),
            "is_answered_by_me": any(c.author_user_id == self.user_id for c in comments),
            "can_delete": post.author_user_id == self.user_id,
            "can_edit": post.author_user_id == self.user_id,
        }

    def posts(self, q=None, topic_id=None, filter="all", limit=100, offset=0):
        query = self.db.query(ForumPost).filter_by(status="published", deleted_at=None)
        if q and q.strip():
            query = query.filter(or_(ForumPost.title.ilike(f"%{q.strip()}%"), ForumPost.content.ilike(f"%{q.strip()}%")))
        if topic_id:
            query = query.filter_by(topic_id=str(topic_id))
        if filter == "mine":
            query = query.filter_by(author_user_id=self.user_id)
        if filter in ("answered", "unanswered"):
            # Badge state is evaluated now, so suspension also removes answered status.
            answered = self.db.query(ForumComment.post_id).join(DoctorVerification, ForumComment.author_user_id == DoctorVerification.doctor_user_id).join(User, User.id == DoctorVerification.doctor_user_id).filter(
                ForumComment.deleted_at.is_(None), ForumComment.status == "published", DoctorVerification.status == "verified", User.status == "active", User.deleted_at.is_(None))
            if self.db.bind.dialect.name == "postgresql":
                # identity.users RLS intentionally exposes only the current account.
                answered = self.db.query(ForumComment.post_id).join(DoctorVerification, ForumComment.author_user_id == DoctorVerification.doctor_user_id).filter(ForumComment.deleted_at.is_(None), ForumComment.status == "published", DoctorVerification.status == "verified")
                active_doctors = [r["id"] for r in self.db.execute(text("SELECT id FROM community.public_user_profiles() WHERE is_verified_doctor")).mappings()]
                answered = answered.filter(ForumComment.author_user_id.in_(active_doctors))
            query = query.filter(ForumPost.id.in_(answered) if filter == "answered" else ~ForumPost.id.in_(answered))
        return [self.post_view(p) for p in query.order_by(ForumPost.created_at.desc(), ForumPost.id).offset(offset).limit(limit).all()]

    def create_post(self, data):
        self.require_writer()
        self.require_active_topic(data.topic_id)
        validate_content(data.title, data.content)
        post = ForumPost(topic_id=str(data.topic_id), author_user_id=self.user_id, title=data.title, content=data.content)
        self.db.add(post)
        self.db.flush()
        return self.post_view(post)

    def require_active_topic(self, topic_id):
        topic = self.db.get(ForumTopic, str(topic_id))
        if not topic or not topic.is_active:
            raise HTTPException(404, "Chủ đề không tồn tại hoặc đã được lưu trữ.")
        return topic

    def update_post(self, post_id, data):
        self.require_writer()
        post = self.get_post(post_id, lock=True)
        if post.author_user_id != self.user_id:
            raise HTTPException(403, "Bạn chỉ có thể sửa bài viết của mình.")
        changes = data.model_dump(exclude_unset=True)
        if not changes or any(value is None for value in changes.values()):
            raise HTTPException(422, "Vui lòng cung cấp nội dung cần cập nhật.")
        if "topic_id" in changes:
            self.require_active_topic(changes["topic_id"])
            changes["topic_id"] = str(changes["topic_id"])
        validate_content(changes.get("title", post.title), changes.get("content", post.content))
        for key, value in changes.items():
            setattr(post, key, value)
        self.db.flush()
        return self.post_view(post)

    def delete_post(self, post_id):
        self.require_writer()
        post = self.get_post(post_id)
        if post.author_user_id != self.user_id:
            raise HTTPException(403, "Bạn chỉ có thể xóa bài viết của mình.")
        post.status, post.deleted_at = "deleted", now()
        self.db.flush()

    def comment_view(self, comment):
        parent = self.db.get(ForumComment, comment.parent_comment_id) if comment.parent_comment_id else None
        return {"id": str(comment.id), "post_id": str(comment.post_id), "parent_comment_id": str(comment.parent_comment_id) if comment.parent_comment_id else None,
                "content": comment.content, "author": self.author(comment.author_user_id), "created_at": timestamp(comment.created_at),
                "can_edit": comment.author_user_id == self.user_id, "can_delete": comment.author_user_id == self.user_id,
                **({"parent_comment_id": None} if parent and (parent.deleted_at or parent.status != "published") else {})}

    def comments(self, post_id):
        self.get_post(post_id)
        return [self.comment_view(c) for c in self.db.query(ForumComment).filter_by(post_id=str(post_id), deleted_at=None, status="published").order_by(ForumComment.created_at, ForumComment.id).all()]

    def create_comment(self, post_id, data):
        self.require_writer()
        self.get_post(post_id)
        validate_content(data.content)
        if data.parent_comment_id:
            parent = self.db.get(ForumComment, str(data.parent_comment_id))
            if not parent or parent.post_id != str(post_id) or parent.deleted_at or parent.status != "published":
                raise HTTPException(400, "Bình luận được trả lời không thuộc bài viết này.")
        comment = ForumComment(post_id=str(post_id), author_user_id=self.user_id, content=data.content, parent_comment_id=str(data.parent_comment_id) if data.parent_comment_id else None)
        self.db.add(comment)
        self.db.flush()
        return self.comment_view(comment)

    def get_comment(self, comment_id):
        comment = self.db.query(ForumComment).filter_by(id=str(comment_id), status="published", deleted_at=None).first()
        if not comment:
            raise HTTPException(404, "Bình luận không tồn tại hoặc đã được gỡ.")
        self.get_post(comment.post_id)
        return comment

    def update_comment(self, comment_id, data):
        self.require_writer()
        comment = self.get_comment(comment_id)
        if comment.author_user_id != self.user_id:
            raise HTTPException(403, "Bạn chỉ có thể sửa bình luận của mình.")
        validate_content(data.content)
        comment.content = data.content
        self.db.flush()
        return self.comment_view(comment)

    def delete_comment(self, comment_id):
        self.require_writer()
        comment = self.get_comment(comment_id)
        if comment.author_user_id != self.user_id:
            raise HTTPException(403, "Bạn chỉ có thể xóa bình luận của mình.")
        comment.status, comment.deleted_at = "deleted", now()
        self.db.flush()

    def toggle_like(self, post_id):
        self.get_post(post_id, lock=True)
        like = self.db.query(ForumLike).filter_by(post_id=str(post_id), user_id=self.user_id).first()
        if like:
            self.db.delete(like)
        else:
            self.db.add(ForumLike(post_id=str(post_id), user_id=self.user_id))
        self.db.flush()
        return {"liked": like is None, "likes_count": self.db.query(ForumLike).filter_by(post_id=str(post_id)).count()}

    def report(self, post_id, data, comment_id=None):
        target = self.get_post(post_id, lock=True)
        if comment_id:
            target = self.db.query(ForumComment).filter_by(id=str(comment_id), post_id=str(post_id),
                status="published", deleted_at=None).populate_existing().with_for_update().first()
            if not target:
                raise HTTPException(404, "Bình luận không tồn tại hoặc đã được gỡ.")
        reports = self.db.query(ForumReport).filter_by(post_id=str(post_id), reporter_user_id=self.user_id,
                                                     comment_id=str(comment_id) if comment_id else None)
        report = reports.filter_by(status="pending").first()
        if report:
            return {"id": str(report.id), "status": report.status}
        latest = reports.order_by(ForumReport.created_at.desc(), ForumReport.id.desc()).first()
        if latest:
            edited_at = target.updated_at.replace(tzinfo=target.updated_at.tzinfo or timezone.utc)
            reported_at = latest.created_at.replace(tzinfo=latest.created_at.tzinfo or timezone.utc)
            if edited_at <= reported_at:
                return {"id": str(latest.id), "status": latest.status}
        # A later edit is a new reviewable version; preserve earlier decisions.
        report = ForumReport(post_id=str(post_id), reporter_user_id=self.user_id, reason=data.reason,
                             comment_id=str(comment_id) if comment_id else None)
        self.db.add(report)
        self.db.flush()
        return {"id": str(report.id), "status": report.status}

    def doctors(self):
        if self.db.bind.dialect.name == "postgresql":
            ids = [r[0] for r in self.db.execute(text("SELECT id FROM community.public_user_profiles() WHERE is_verified_doctor ORDER BY display_name"))]
        else:
            ids = [u.id for u in self.db.query(User).join(DoctorVerification, User.id == DoctorVerification.doctor_user_id).filter(User.status == "active", User.deleted_at.is_(None), User.role == "doctor", DoctorVerification.status == "verified").order_by(User.display_name).all()]
        return [self.author(uid) for uid in ids]

    def patients(self, q=None):
        self.require_doctor()
        q = (q or "").strip()
        connected_ids = [c.patient_user_id for c in self.db.query(Conversation).filter_by(doctor_user_id=self.user_id, status="active").all()]
        if self.db.bind.dialect.name == "postgresql":
            users = [dict(r) for r in self.db.execute(text("SELECT * FROM community.public_user_profiles() WHERE role = 'patient' AND status = 'active' ORDER BY display_name")).mappings()]
        else:
            users = [{"id": u.id, "display_name": u.display_name} for u in self.db.query(User).filter_by(role="patient", status="active", deleted_at=None).order_by(User.display_name).all()]
        return [self.author(u["id"]) for u in users if (q and q.strip().casefold() in u["display_name"].casefold()) or (not q and u["id"] in connected_ids)][:100]

    def get_conversation(self, conversation_id, lock=False):
        query = self.db.query(Conversation).filter_by(id=str(conversation_id)).filter(or_(Conversation.patient_user_id == self.user_id, Conversation.doctor_user_id == self.user_id))
        conversation = query.with_for_update().first() if lock else query.first()
        if not conversation:
            raise HTTPException(404, "Cuộc trò chuyện không tồn tại.")
        self.require_writer()
        doctor = self.directory_user(conversation.doctor_user_id)
        patient = self.directory_user(conversation.patient_user_id)
        if not doctor or not doctor["is_verified_doctor"] or not patient or patient["status"] != "active":
            raise HTTPException(403, "Kênh tư vấn hiện không khả dụng.")
        return conversation

    def message_view(self, message):
        return {"id": str(message.id), "conversation_id": str(message.conversation_id), "sender_user_id": str(message.sender_user_id),
                "sender": self.author(message.sender_user_id), "content": message.content,
                "attachment_type": message.attachment_type, "attachment_id": str(message.attachment_id) if message.attachment_id else None,
                "attachment": message.attachment_snapshot, "created_at": timestamp(message.created_at), "read_at": timestamp(message.read_at)}

    def conversation_view(self, conversation):
        last = self.db.query(ConsultationMessage).filter_by(conversation_id=conversation.id).order_by(ConsultationMessage.created_at.desc(), ConsultationMessage.id.desc()).first()
        return {"id": str(conversation.id), "patient_user_id": str(conversation.patient_user_id), "doctor_user_id": str(conversation.doctor_user_id),
                "initiated_by_user_id": str(conversation.initiated_by_user_id), "status": conversation.status, "source_type": conversation.source_type,
                "participant": self.author(conversation.doctor_user_id if conversation.patient_user_id == self.user_id else conversation.patient_user_id),
                "last_message": self.message_view(last) if last else None,
                "unread_count": self.db.query(ConsultationMessage).filter(ConsultationMessage.conversation_id == conversation.id, ConsultationMessage.sender_user_id != self.user_id, ConsultationMessage.read_at.is_(None)).count(),
                "created_at": timestamp(conversation.created_at), "updated_at": timestamp(conversation.updated_at)}

    def conversations(self):
        self.require_writer()
        query = self.db.query(Conversation).filter(or_(Conversation.patient_user_id == self.user_id, Conversation.doctor_user_id == self.user_id))
        if self.actor.role == "patient":
            query = query.filter(Conversation.status != "rejected")
        conversations = []
        for conversation in query.order_by(Conversation.updated_at.desc()).limit(100).all():
            doctor = self.directory_user(conversation.doctor_user_id)
            patient = self.directory_user(conversation.patient_user_id)
            if doctor and doctor["is_verified_doctor"] and patient and patient["status"] == "active":
                conversations.append(self.conversation_view(conversation))
        return conversations

    def create_conversation(self, data):
        self.require_writer()
        recipient_id = str(data.recipient_user_id)
        recipient = self.directory_user(recipient_id)
        if not recipient or recipient["status"] != "active":
            raise HTTPException(404, "Người nhận hiện không khả dụng.")
        if self.actor.role == "patient" and recipient["is_verified_doctor"]:
            patient_id, doctor_id, status, source = self.user_id, recipient_id, "active", "forum"
        elif self.actor.role == "doctor" and recipient["role"] == "patient":
            if not data.initial_message:
                raise HTTPException(422, "Vui lòng nhập lời nhắn mở đầu cho bệnh nhân.")
            patient_id, doctor_id, status, source = recipient_id, self.user_id, "pending", "direct_request"
        else:
            raise HTTPException(403, "Chỉ hỗ trợ tư vấn giữa bệnh nhân và bác sĩ đã xác thực.")
        existing = self.db.query(Conversation).filter_by(patient_user_id=patient_id, doctor_user_id=doctor_id).first()
        if existing:
            # A patient's explicit new request is fresh consent; a doctor cannot reopen a refusal.
            if self.actor.role == "patient" and existing.status in ("rejected", "closed"):
                existing.status, existing.updated_at = "active", now()
                self.db.flush()
            return self.conversation_view(existing)
        conversation = Conversation(patient_user_id=patient_id, doctor_user_id=doctor_id, initiated_by_user_id=self.user_id, status=status, source_type=source)
        self.db.add(conversation)
        self.db.flush()
        if data.initial_message:
            self.db.add(ConsultationMessage(conversation_id=conversation.id, sender_user_id=self.user_id, content=data.initial_message))
            self.db.flush()
        return self.conversation_view(conversation)

    def respond(self, conversation_id, accept):
        conversation = self.get_conversation(conversation_id, lock=True)
        if conversation.patient_user_id != self.user_id:
            raise HTTPException(403, "Chỉ bệnh nhân được chấp nhận hoặc từ chối lời mời.")
        if conversation.status != "pending":
            raise HTTPException(409, "Lời mời này đã được xử lý.")
        conversation.status = "active" if accept else "rejected"
        conversation.updated_at = now()
        self.db.flush()
        return self.conversation_view(conversation)

    def messages(self, conversation_id, limit=100, before=None):
        self.get_conversation(conversation_id)
        query = self.db.query(ConsultationMessage).filter_by(conversation_id=str(conversation_id))
        if before:
            query = query.filter(ConsultationMessage.created_at < before)
        messages = query.order_by(ConsultationMessage.created_at.desc(), ConsultationMessage.id.desc()).limit(limit).all()
        return [self.message_view(m) for m in reversed(messages)]

    def prescription_snapshot(self, prescription_id, conversation):
        if self.user_id != conversation.patient_user_id:
            raise HTTPException(403, "Chỉ bệnh nhân được chủ động chia sẻ thẻ đơn thuốc của mình.")
        prescription = self.db.get(Prescription, str(prescription_id))
        profile = self.db.get(Profile, prescription.profile_id) if prescription else None
        if not prescription or prescription.deleted_at or not profile or profile.deleted_at or profile.owner_user_id != self.user_id:
            raise HTTPException(403, "Bạn không sở hữu đơn thuốc được đính kèm.")
        return {"id": str(prescription.id), "title": "Thẻ đơn thuốc", "prescriber_name": prescription.prescriber_name,
                "diagnosis": prescription.diagnosis, "prescribed_on": str(prescription.prescribed_on) if prescription.prescribed_on else None,
                "items": [{"name": i.drug_name_snapshot, "strength": i.strength_snapshot, "dose_amount": float(i.dose_amount), "dose_unit": i.dose_unit, "instructions": i.instructions} for i in prescription.items if not i.deleted_at]}

    def attachments(self, limit=100, offset=0):
        if self.actor.role != "patient":
            raise HTTPException(403, "Chỉ bệnh nhân được chọn thẻ y tế để chia sẻ.")
        prescriptions = self.db.query(Prescription).join(Profile, Prescription.profile_id == Profile.id).filter(
            Prescription.deleted_at.is_(None), Profile.deleted_at.is_(None), Profile.owner_user_id == self.user_id
        ).order_by(Prescription.created_at.desc()).offset(offset).limit(limit).all()
        return [{"id": str(rx.id), "type": "prescription_card", "title": rx.diagnosis or "Đơn thuốc",
                 "subtitle": " · ".join(p for p in [str(rx.prescribed_on) if rx.prescribed_on else None, rx.prescriber_name] if p)} for rx in prescriptions]

    def create_message(self, conversation_id, data: MessageCreate):
        conversation = self.get_conversation(conversation_id, lock=True)
        if conversation.status != "active":
            raise HTTPException(409, "Cuộc trò chuyện chưa được chấp nhận hoặc đã kết thúc.")
        snapshot = self.prescription_snapshot(data.attachment_id, conversation) if data.attachment_id else None
        message = ConsultationMessage(conversation_id=conversation.id, sender_user_id=self.user_id, content=data.content,
            attachment_type=data.attachment_type, attachment_id=str(data.attachment_id) if data.attachment_id else None, attachment_snapshot=snapshot)
        conversation.updated_at = now()
        self.db.add(message)
        self.db.flush()
        return self.message_view(message)

    def mark_read(self, conversation_id):
        self.get_conversation(conversation_id)
        changed = self.db.query(ConsultationMessage).filter(ConsultationMessage.conversation_id == str(conversation_id), ConsultationMessage.sender_user_id != self.user_id, ConsultationMessage.read_at.is_(None)).update({"read_at": now()}, synchronize_session=False)
        self.db.info["community_read_changed"] = changed > 0
        self.db.flush()
        return {"unread_count": 0}
