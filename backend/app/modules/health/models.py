import uuid
from datetime import datetime, date
from sqlalchemy import Column, String, DateTime, Date, BigInteger, ForeignKey, Text, Uuid
from sqlalchemy.orm import relationship

from app.core.database import Base, table_schema_args, fk_ref


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Profile(Base):
    __tablename__ = "profiles"
    __table_args__ = table_schema_args("health")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    owner_user_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), nullable=True)
    family_id = Column(String(36), nullable=True)
    profile_type = Column(String(20), nullable=False, default="self")  # self, dependent
    display_name = Column(String(255), nullable=False)
    date_of_birth = Column(Date, nullable=True)
    sex_at_birth = Column(String(20), nullable=True)  # female, male, intersex, unknown
    blood_type = Column(String(10), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)


class Allergy(Base):
    __tablename__ = "allergies"
    __table_args__ = table_schema_args("health")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), ForeignKey(fk_ref("health.profiles.id")), nullable=False)
    substance = Column(String(255), nullable=False)
    reaction = Column(Text, nullable=True)
    severity = Column(String(20), nullable=True)  # mild, moderate, severe, unknown
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)


class ChronicCondition(Base):
    __tablename__ = "chronic_conditions"
    __table_args__ = table_schema_args("health")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), ForeignKey(fk_ref("health.profiles.id")), nullable=False)
    condition_name = Column(String(255), nullable=False)
    diagnosed_on = Column(Date, nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)
