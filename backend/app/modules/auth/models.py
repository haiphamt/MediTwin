from sqlalchemy import Column, DateTime, ForeignKey, Integer, String, Text, Uuid

from app.core.database import Base, fk_ref, table_schema_args


class AuthCredential(Base):
    __tablename__ = "auth_credentials"
    __table_args__ = table_schema_args("identity")

    user_id = Column(String(36).with_variant(Uuid(as_uuid=False), "postgresql"),
                     ForeignKey(fk_ref("identity.users.id")), primary_key=True)
    password_hash = Column(Text, nullable=False)
    failed_attempts = Column(Integer, nullable=False, default=0)
    locked_until = Column(DateTime(timezone=True))
