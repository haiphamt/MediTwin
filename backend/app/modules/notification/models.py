import uuid
from datetime import datetime
from sqlalchemy import Column, String, DateTime, Integer, Text, JSON
from app.core.database import Base, table_schema_args, uuid_type


def generate_uuid() -> str:
    return str(uuid.uuid4())


class NotificationOutbox(Base):
    __tablename__ = "outbox"
    __table_args__ = table_schema_args("notification")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    recipient_user_id = Column(uuid_type(), nullable=False)
    profile_id = Column(uuid_type(), nullable=True)
    notification_type = Column(String(50), nullable=False)
    deduplication_key = Column(String(255), nullable=False, unique=True)
    payload = Column(JSON, nullable=False)
    available_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    attempts = Column(Integer, nullable=False, default=0)
    sent_at = Column(DateTime(timezone=True), nullable=True)
    last_error = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
