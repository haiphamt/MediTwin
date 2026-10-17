import uuid
from datetime import datetime, date, time
from sqlalchemy import Column, String, DateTime, Date, Time, BigInteger, Numeric, Boolean, Text, ForeignKey, SmallInteger, Uuid
from sqlalchemy.orm import relationship

from app.core.database import Base, table_schema_args, fk_ref


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Prescription(Base):
    __tablename__ = "prescriptions"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    source_document_id = Column(String(36), nullable=True)
    ocr_job_id = Column(String(36), nullable=True)
    prescriber_name = Column(String(255), nullable=True)
    diagnosis = Column(Text, nullable=True)
    prescribed_on = Column(Date, nullable=True)
    status = Column(String(20), nullable=False, default="active")  # draft, active, completed, archived
    verified_by_user_id = Column(String(36), nullable=True)
    verified_at = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    items = relationship("PrescriptionItem", back_populates="prescription", cascade="all, delete-orphan")


class PrescriptionItem(Base):
    __tablename__ = "prescription_items"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    prescription_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"), ForeignKey(fk_ref("medication.prescriptions.id")), nullable=False)
    drug_id = Column(String(36), nullable=True)
    drug_release_id = Column(String(36), nullable=True)
    is_custom_drug = Column(Boolean, nullable=False, default=False)
    drug_name_snapshot = Column(String(255), nullable=False)
    strength_snapshot = Column(String(100), nullable=True)
    dosage_form_snapshot = Column(String(100), nullable=True)
    dose_amount = Column(Numeric(12, 3), nullable=False)
    dose_unit = Column(String(50), nullable=False)
    instructions = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    prescription = relationship("Prescription", back_populates="items")


class ScheduleRule(Base):
    __tablename__ = "schedule_rules"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    prescription_item_id = Column(String(36), nullable=True)
    drug_id = Column(String(36), nullable=True)
    drug_release_id = Column(String(36), nullable=True)
    drug_name_snapshot = Column(String(255), nullable=False)
    dose_amount = Column(Numeric(12, 3), nullable=False)
    dose_unit = Column(String(50), nullable=False)
    recurrence_type = Column(String(20), nullable=False)  # daily, interval_days, weekdays
    interval_days = Column(BigInteger, nullable=True)
    weekdays = Column(String(100), nullable=True)
    meal_relation = Column(String(20), nullable=False, default="independent")  # before, during, after, independent
    start_date = Column(Date, nullable=False)
    end_date = Column(Date, nullable=True)
    timezone = Column(String(100), nullable=False, default="Asia/Ho_Chi_Minh")
    status = Column(String(20), nullable=False, default="active")  # active, paused, completed, cancelled
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    times = relationship("ScheduleTime", back_populates="schedule", cascade="all, delete-orphan")
    occurrences = relationship("DoseOccurrence", back_populates="schedule", cascade="all, delete-orphan")


class ScheduleTime(Base):
    __tablename__ = "schedule_times"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    schedule_id = Column(String(36), ForeignKey(fk_ref("medication.schedule_rules.id")), nullable=False)
    local_time = Column(Time, nullable=False)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    schedule = relationship("ScheduleRule", back_populates="times")


class DoseOccurrence(Base):
    __tablename__ = "dose_occurrences"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    schedule_id = Column(String(36), ForeignKey(fk_ref("medication.schedule_rules.id")), nullable=False)
    scheduled_for = Column(DateTime(timezone=True), nullable=False)
    status = Column(String(20), nullable=False, default="scheduled")  # scheduled, taken, taken_late, missed, skipped, cancelled
    snooze_count = Column(SmallInteger, nullable=False, default=0)
    last_snoozed_at = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    schedule = relationship("ScheduleRule", back_populates="occurrences")
    intake_events = relationship("IntakeEvent", back_populates="occurrence", cascade="all, delete-orphan")


class IntakeEvent(Base):
    __tablename__ = "intake_events"
    __table_args__ = table_schema_args("medication")

    id = Column(String(36), primary_key=True, default=generate_uuid)
    profile_id = Column(String(36), nullable=False)
    occurrence_id = Column(String(36), ForeignKey(fk_ref("medication.dose_occurrences.id")), nullable=False)
    event_type = Column(String(20), nullable=False)  # taken, taken_late, skipped, void
    actual_at = Column(DateTime(timezone=True), nullable=True)
    reason = Column(Text, nullable=True)
    recorded_by_user_id = Column(String(36), nullable=False)
    device_id = Column(String(36), nullable=True)
    mutation_id = Column(String(36), nullable=False)
    supersedes_event_id = Column(String(36), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)

    occurrence = relationship("DoseOccurrence", back_populates="intake_events")
