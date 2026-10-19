import uuid
from datetime import datetime, timezone

from sqlalchemy import (BigInteger, Boolean, CheckConstraint, Column, DateTime, ForeignKey,
                        Index, Integer, JSON, String, Text, UniqueConstraint, Uuid, text)

from app.core.database import Base, fk_ref, table_schema_args


def now():
    return datetime.now(timezone.utc)


def new_id():
    return str(uuid.uuid4())


ID = String(36).with_variant(Uuid(as_uuid=False), "postgresql")

class Timestamped:
    created_at = Column(DateTime(timezone=True), nullable=False, default=now)
    updated_at = Column(DateTime(timezone=True), nullable=False, default=now, onupdate=now)
    row_version = Column(BigInteger, nullable=False, default=1)


class DoctorVerification(Timestamped, Base):
    __tablename__ = "doctor_verifications"
    __table_args__ = table_schema_args("community", CheckConstraint("status IN ('pending','verified','rejected','suspended')"))
    id = Column(ID, primary_key=True, default=new_id)
    doctor_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False, unique=True)
    license_number = Column(Text, nullable=False)
    hospital_name = Column(Text, nullable=False)
    specialty = Column(Text, nullable=False)
    status = Column(String(20), nullable=False, default="pending")
    verified_at = Column(DateTime(timezone=True))
    reject_reason = Column(Text)
    evidence_id = Column(ID, ForeignKey(fk_ref("community.verification_evidence.id")))


class VerificationEvidence(Base):
    __tablename__ = "verification_evidence"
    __table_args__ = table_schema_args("community")
    id = Column(ID, primary_key=True, default=new_id)
    user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    storage_key = Column(String(100), nullable=False, unique=True)
    mime_type = Column(String(40), nullable=False)
    size = Column(Integer, nullable=False)
    created_at = Column(DateTime(timezone=True), nullable=False, default=now)


class ForumTopic(Base):
    __tablename__ = "forum_topics"
    __table_args__ = table_schema_args("community")
    id = Column(ID, primary_key=True, default=new_id)
    name = Column(Text, nullable=False, unique=True)
    description = Column(Text)
    icon = Column(String(40), nullable=False, default="forum")
    sort_order = Column(Integer, nullable=False, default=0)
    is_active = Column(Boolean, nullable=False, default=True)


class ForumPost(Timestamped, Base):
    __tablename__ = "forum_posts"
    __table_args__ = table_schema_args("community", CheckConstraint("status IN ('published','hidden','deleted')"))
    id = Column(ID, primary_key=True, default=new_id)
    topic_id = Column(ID, ForeignKey(fk_ref("community.forum_topics.id")), nullable=False)
    author_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    title = Column(Text, nullable=False)
    content = Column(Text, nullable=False)
    status = Column(String(20), nullable=False, default="published")
    deleted_at = Column(DateTime(timezone=True))


class ForumComment(Timestamped, Base):
    __tablename__ = "forum_comments"
    __table_args__ = table_schema_args("community")
    id = Column(ID, primary_key=True, default=new_id)
    post_id = Column(ID, ForeignKey(fk_ref("community.forum_posts.id")), nullable=False)
    author_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    parent_comment_id = Column(ID, ForeignKey(fk_ref("community.forum_comments.id")))
    content = Column(Text, nullable=False)
    deleted_at = Column(DateTime(timezone=True))
    status = Column(String(20), nullable=False, default="published")


class ForumLike(Base):
    __tablename__ = "forum_likes"
    __table_args__ = table_schema_args("community", UniqueConstraint("post_id", "user_id"))
    id = Column(ID, primary_key=True, default=new_id)
    post_id = Column(ID, ForeignKey(fk_ref("community.forum_posts.id")), nullable=False)
    user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    created_at = Column(DateTime(timezone=True), nullable=False, default=now)


class ForumReport(Timestamped, Base):
    __tablename__ = "forum_reports"
    __table_args__ = table_schema_args("community",
        CheckConstraint("resolution_snapshot IS NULL OR status IN ('resolved','dismissed')",
                        name="report_snapshot_closed"),
        Index("uq_forum_post_report", "post_id", "reporter_user_id", unique=True,
              postgresql_where=text("comment_id IS NULL AND status = 'pending'"),
              sqlite_where=text("comment_id IS NULL AND status = 'pending'")),
        Index("uq_forum_comment_report", "comment_id", "reporter_user_id", unique=True,
              postgresql_where=text("comment_id IS NOT NULL AND status = 'pending'"),
              sqlite_where=text("comment_id IS NOT NULL AND status = 'pending'")))
    id = Column(ID, primary_key=True, default=new_id)
    post_id = Column(ID, ForeignKey(fk_ref("community.forum_posts.id")), nullable=False)
    reporter_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    reason = Column(Text, nullable=False)
    status = Column(String(20), nullable=False, default="pending")
    comment_id = Column(ID, ForeignKey(fk_ref("community.forum_comments.id")))
    resolved_at = Column(DateTime(timezone=True))
    resolved_by_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")))
    resolution_note = Column(Text)
    resolution_snapshot = Column(JSON)


class Conversation(Timestamped, Base):
    __tablename__ = "consultation_conversations"
    __table_args__ = table_schema_args("community", UniqueConstraint("patient_user_id", "doctor_user_id"), CheckConstraint("status IN ('pending','active','rejected','closed')"))
    id = Column(ID, primary_key=True, default=new_id)
    patient_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    doctor_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    initiated_by_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    status = Column(String(20), nullable=False)
    source_type = Column(String(30), nullable=False)


class ConsultationMessage(Base):
    __tablename__ = "consultation_messages"
    __table_args__ = table_schema_args("community")
    id = Column(ID, primary_key=True, default=new_id)
    conversation_id = Column(ID, ForeignKey(fk_ref("community.consultation_conversations.id")), nullable=False)
    sender_user_id = Column(ID, ForeignKey(fk_ref("identity.users.id")), nullable=False)
    content = Column(Text, nullable=False, default="")
    attachment_type = Column(String(30))
    attachment_id = Column(ID)
    attachment_snapshot = Column(JSON)
    created_at = Column(DateTime(timezone=True), nullable=False, default=now)
    read_at = Column(DateTime(timezone=True))
