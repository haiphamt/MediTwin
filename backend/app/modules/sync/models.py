import uuid
from datetime import datetime
from sqlalchemy import Column, String, DateTime, BigInteger, Integer, Text, JSON, ForeignKey
from app.core.database import Base, table_schema_args, uuid_type


def generate_uuid() -> str:
    return str(uuid.uuid4())


class ClientMutation(Base):
    __tablename__ = "client_mutations"
    __table_args__ = table_schema_args("sync")

    id = Column(BigInteger().with_variant(Integer, "sqlite"), primary_key=True, autoincrement=True)
    device_id = Column(uuid_type(), nullable=False)
    mutation_id = Column(uuid_type(), nullable=False)
    actor_user_id = Column(uuid_type(), nullable=False)
    entity_type = Column(String(50), nullable=False)
    entity_id = Column(uuid_type(), nullable=False)
    operation = Column(String(20), nullable=False)  # insert, update, delete, command
    base_version = Column(BigInteger, nullable=True)
    patch = Column(JSON, nullable=False, default=dict)
    occurred_at = Column(DateTime(timezone=True), nullable=False)
    received_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    applied_at = Column(DateTime(timezone=True), nullable=True)
    result_version = Column(BigInteger, nullable=True)
    status = Column(String(20), nullable=False, default="received")  # received, applied, conflict, rejected
    error_code = Column(String(50), nullable=True)


class ChangeFeed(Base):
    __tablename__ = "change_feed"
    __table_args__ = table_schema_args("sync")

    server_seq = Column(BigInteger().with_variant(Integer, "sqlite"), primary_key=True, autoincrement=True)
    profile_id = Column(uuid_type(), nullable=True)
    family_id = Column(uuid_type(), nullable=True)
    entity_type = Column(String(50), nullable=False)
    entity_id = Column(uuid_type(), nullable=False)
    operation = Column(String(20), nullable=False)  # insert, update, delete
    row_version = Column(BigInteger, nullable=True)
    payload = Column(JSON, nullable=False)
    changed_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    actor_user_id = Column(uuid_type(), nullable=True)
    device_id = Column(uuid_type(), nullable=True)
    request_id = Column(String(100), nullable=True)


class Conflict(Base):
    __tablename__ = "conflicts"
    __table_args__ = table_schema_args("sync")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    client_mutation_id = Column(BigInteger, nullable=False)
    entity_type = Column(String(50), nullable=False)
    entity_id = Column(uuid_type(), nullable=False)
    base_version = Column(BigInteger, nullable=True)
    server_version = Column(BigInteger, nullable=True)
    client_patch = Column(JSON, nullable=False)
    server_record = Column(JSON, nullable=False)
    resolution = Column(String(20), nullable=True)  # client, server, merged, rejected
    resolved_by_user_id = Column(uuid_type(), nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    resolved_at = Column(DateTime(timezone=True), nullable=True)
