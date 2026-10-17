import uuid
from datetime import datetime, timezone
from sqlalchemy import Column, String, DateTime, BigInteger, ForeignKey, Text, Uuid
from sqlalchemy.orm import relationship

from app.core.database import Base, table_schema_args, fk_ref


def generate_uuid() -> str:
    return str(uuid.uuid4())


def now():
    return datetime.now(timezone.utc)


class User(Base):
    __tablename__ = "users"
    __table_args__ = table_schema_args("identity")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    email = Column(String(255), nullable=False, unique=True)
    display_name = Column(String(255), nullable=False)
    role = Column(String(50), nullable=False, default="patient")
    status = Column(String(50), nullable=False, default="active")
    timezone = Column(String(100), nullable=False, default="Asia/Ho_Chi_Minh")
    created_at = Column(DateTime(timezone=True), default=now)
    updated_at = Column(DateTime(timezone=True), default=now, onupdate=now)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    devices = relationship("Device", back_populates="user", cascade="all, delete-orphan")


class Device(Base):
    __tablename__ = "devices"
    __table_args__ = table_schema_args("identity")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    user_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), ForeignKey(fk_ref("identity.users.id")), nullable=False)
    platform = Column(String(20), nullable=False)  # android, ios, web
    device_name = Column(String(100), nullable=True)
    push_token_hash = Column(Text, nullable=True)
    last_seen_at = Column(DateTime(timezone=True), nullable=True)
    revoked_at = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), default=now)
    updated_at = Column(DateTime(timezone=True), default=now, onupdate=now)
    row_version = Column(BigInteger, nullable=False, default=1)

    user = relationship("User", back_populates="devices")


class RefreshToken(Base):
    __tablename__ = "refresh_tokens"
    __table_args__ = table_schema_args("identity")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    user_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), ForeignKey(fk_ref("identity.users.id")), nullable=False)
    device_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), ForeignKey(fk_ref("identity.devices.id")), nullable=False)
    token_hash = Column(String(255), nullable=False, unique=True)
    expires_at = Column(DateTime(timezone=True), nullable=False)
    created_at = Column(DateTime(timezone=True), default=now)
    revoked_at = Column(DateTime(timezone=True), nullable=True)
