import uuid
from datetime import datetime
from sqlalchemy import Column, String, DateTime, BigInteger, ForeignKey, Boolean
from sqlalchemy.orm import relationship

from app.core.database import Base, table_schema_args, fk_ref, uuid_type


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Family(Base):
    __tablename__ = "families"
    __table_args__ = table_schema_args("sharing")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    name = Column(String(100), nullable=False)
    created_by_user_id = Column(uuid_type(), nullable=False)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    members = relationship("FamilyMember", back_populates="family", cascade="all, delete-orphan")


class FamilyMember(Base):
    __tablename__ = "family_members"
    __table_args__ = table_schema_args("sharing")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    family_id = Column(uuid_type(), ForeignKey(fk_ref("sharing.families.id")), nullable=False)
    user_id = Column(uuid_type(), nullable=False)
    member_role = Column(String(50), nullable=False, default="member")  # manager, member, caregiver
    joined_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    left_at = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    row_version = Column(BigInteger, nullable=False, default=1)

    family = relationship("Family", back_populates="members")


class FamilyInvitation(Base):
    __tablename__ = 'family_invitations'
    __table_args__ = table_schema_args('sharing')

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    family_id = Column(uuid_type(), ForeignKey(fk_ref('sharing.families.id')), nullable=False)
    invited_by_user_id = Column(uuid_type(), nullable=False)
    invitee_email = Column(String(254), nullable=False)
    invite_code_hash = Column(String(64), unique=True, nullable=False)
    status = Column(String(20), nullable=False, default='pending')
    expires_at = Column(DateTime(timezone=True), nullable=False)
    accepted_by_user_id = Column(uuid_type())
    accepted_at = Column(DateTime(timezone=True))
    created_at = Column(DateTime(timezone=True), nullable=False, default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), nullable=False, default=datetime.utcnow, onupdate=datetime.utcnow)
    row_version = Column(BigInteger, nullable=False, default=1)


class CaregiverGrant(Base):
    __tablename__ = "caregiver_grants"
    __table_args__ = table_schema_args("sharing")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), nullable=False)
    caregiver_user_id = Column(uuid_type(), nullable=False)
    can_manage = Column(Boolean, nullable=False, default=True)
    granted_by_user_id = Column(uuid_type(), nullable=False)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    revoked_at = Column(DateTime(timezone=True), nullable=True)


class ProfileShare(Base):
    __tablename__ = "profile_shares"
    __table_args__ = table_schema_args("sharing")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), nullable=False)
    grantee_user_id = Column(uuid_type(), nullable=True)
    grantee_family_id = Column(uuid_type(), nullable=True)
    can_view = Column(Boolean, nullable=False, default=True)
    can_manage = Column(Boolean, nullable=False, default=False)
    expires_at = Column(DateTime(timezone=True), nullable=True)
    created_by_user_id = Column(uuid_type(), nullable=False)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    revoked_at = Column(DateTime(timezone=True), nullable=True)
