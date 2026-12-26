import uuid
from datetime import datetime, date
from sqlalchemy import Column, String, DateTime, Date, BigInteger, ForeignKey, Text, Numeric, Boolean
from sqlalchemy.orm import relationship

from app.core.database import Base, table_schema_args, fk_ref, uuid_type


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Profile(Base):
    __tablename__ = "profiles"
    __table_args__ = table_schema_args("health")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    owner_user_id = Column(uuid_type(), nullable=True)
    family_id = Column(uuid_type(), nullable=True)
    profile_type = Column(String(20), nullable=False, default="self")  # self, dependent
    display_name = Column(String(255), nullable=False)
    date_of_birth = Column(Date, nullable=True)
    sex_at_birth = Column(String(20), nullable=True)  # female, male, intersex, unknown
    blood_type = Column(String(10), nullable=True)
    height_cm = Column(Numeric(5, 2), nullable=True)
    weight_kg = Column(Numeric(6, 2), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)


class Allergy(Base):
    __tablename__ = "allergies"
    __table_args__ = table_schema_args("health")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), ForeignKey(fk_ref("health.profiles.id")), nullable=False)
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

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), ForeignKey(fk_ref("health.profiles.id")), nullable=False)
    condition_name = Column(String(255), nullable=False)
    diagnosed_on = Column(Date, nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)


class Vaccination(Base):
    __tablename__ = 'vaccinations'
    __table_args__ = table_schema_args('health')

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), ForeignKey(fk_ref('health.profiles.id')), nullable=False)
    name = Column(String(160), nullable=False)
    vaccination_date = Column(Date, nullable=False)
    dose = Column(String(80), nullable=False)
    location = Column(String(200))
    batch = Column(String(80))
    doctor = Column(String(160))
    reactions = Column(Text)
    is_scheduled = Column(Boolean, nullable=False)
    deleted_at = Column(DateTime(timezone=True))


class LabResult(Base):
    __tablename__ = 'lab_results'
    __table_args__ = table_schema_args('health')

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), ForeignKey(fk_ref('health.profiles.id')), nullable=False)
    title = Column(String(160), nullable=False)
    test_date = Column(Date, nullable=False)
    summary = Column(Text, nullable=False)
    status = Column(String(20), nullable=False)
    doctor_name = Column(String(160))
    lab_center = Column(String(200))
    deleted_at = Column(DateTime(timezone=True))
