import uuid
from datetime import datetime, date
from sqlalchemy import Column, String, DateTime, Date, BigInteger, Numeric, Boolean, Text, ForeignKey
from sqlalchemy.orm import relationship, synonym
from sqlalchemy.ext.hybrid import hybrid_property

from app.core.database import Base, table_schema_args, fk_ref, uuid_type


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Cabinet(Base):
    __tablename__ = "cabinets"
    __table_args__ = table_schema_args("inventory")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), nullable=True)
    family_id = Column(uuid_type(), nullable=True)
    name = Column(String(100), nullable=False)
    cabinet_type = Column(String(20), nullable=False, default="personal")  # personal, family
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    stock_lots = relationship("StockLot", back_populates="cabinet", cascade="all, delete-orphan")
    cabinet_id = synonym("id")
    cabinet_name = synonym("name")

    @hybrid_property
    def is_deleted(self) -> bool:
        return self.deleted_at is not None

    @is_deleted.expression
    def is_deleted(cls):
        return cls.deleted_at.is_not(None)

    def __init__(self, **kwargs):
        if "cabinet_name" in kwargs and "name" not in kwargs:
            kwargs["name"] = kwargs.pop("cabinet_name")
        if "cabinet_id" in kwargs and "id" not in kwargs:
            kwargs["id"] = kwargs.pop("cabinet_id")
        if "owner_user_id" in kwargs and "profile_id" not in kwargs:
            kwargs["profile_id"] = kwargs.pop("owner_user_id")
        if "owner_family_id" in kwargs and "family_id" not in kwargs:
            kwargs["family_id"] = kwargs.pop("owner_family_id")
        super().__init__(**kwargs)


class StockLot(Base):
    __tablename__ = "stock_lots"
    __table_args__ = table_schema_args("inventory")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), nullable=True)
    cabinet_id = Column(uuid_type(), ForeignKey(fk_ref("inventory.cabinets.id")), nullable=False)
    prescription_item_id = Column(uuid_type(), nullable=True)
    drug_id = Column(uuid_type(), nullable=True)
    drug_release_id = Column(uuid_type(), nullable=True)
    is_custom_drug = Column(Boolean, nullable=False, default=False)
    drug_name_snapshot = Column(String(255), nullable=False)
    strength_snapshot = Column(String(100), nullable=True)
    unit = Column(String(50), nullable=False)
    lot_number = Column(String(100), nullable=True)
    expires_on = Column(Date, nullable=True)
    tracking_enabled = Column(Boolean, nullable=False, default=True)
    low_stock_threshold = Column(Numeric(12, 3), nullable=False, default=5)
    source_type = Column(String(20), nullable=False, default="self_purchased")  # prescription, self_purchased
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime(timezone=True), nullable=True)
    row_version = Column(BigInteger, nullable=False, default=1)

    cabinet = relationship("Cabinet", back_populates="stock_lots")
    movements = relationship("StockMovement", back_populates="stock_lot", cascade="all, delete-orphan")

    item_id = synonym("id")
    drug_name = synonym("drug_name_snapshot")

    @hybrid_property
    def is_deleted(self) -> bool:
        return self.deleted_at is not None

    @is_deleted.expression
    def is_deleted(cls):
        return cls.deleted_at.is_not(None)

    def __init__(self, **kwargs):
        if "drug_name" in kwargs and "drug_name_snapshot" not in kwargs:
            kwargs["drug_name_snapshot"] = kwargs.pop("drug_name")
        if "item_id" in kwargs and "id" not in kwargs:
            kwargs["id"] = kwargs.pop("item_id")
        if "expiry_date" in kwargs and "expires_on" not in kwargs:
            kwargs["expires_on"] = kwargs.pop("expiry_date")
        if "unit" not in kwargs or not kwargs["unit"]:
            kwargs["unit"] = "viên"
        for legacy_key in ("quantity", "color_hex", "shape", "dosage", "notes"):
            kwargs.pop(legacy_key, None)
        super().__init__(**kwargs)

    @property
    def quantity(self) -> float:
        return sum(float(m.quantity_delta) for m in self.movements) if self.movements else 0.0


class StockMovement(Base):
    __tablename__ = "stock_movements"
    __table_args__ = table_schema_args("inventory")

    id = Column(uuid_type(), primary_key=True, default=generate_uuid)
    profile_id = Column(uuid_type(), nullable=True)
    stock_lot_id = Column(uuid_type(), ForeignKey(fk_ref("inventory.stock_lots.id")), nullable=False)
    movement_type = Column(String(20), nullable=False)  # receive, consume, restore, adjust, expire
    quantity_delta = Column(Numeric(12, 3), nullable=False)
    intake_event_id = Column(uuid_type(), nullable=True)
    recorded_by_user_id = Column(uuid_type(), nullable=True)
    device_id = Column(uuid_type(), nullable=True)
    mutation_id = Column(uuid_type(), nullable=True)
    reason = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)

    stock_lot = relationship("StockLot", back_populates="movements")


class CurrentStock(Base):
    """Database View: inventory.current_stock"""
    __tablename__ = "current_stock"
    __table_args__ = table_schema_args("inventory")

    stock_lot_id = Column(uuid_type(), primary_key=True)
    cabinet_id = Column(uuid_type(), nullable=False)
    profile_id = Column(uuid_type(), nullable=True)
    drug_id = Column(uuid_type(), nullable=True)
    drug_name_snapshot = Column(String(255), nullable=True)
    unit = Column(String(50), nullable=True)
    expires_on = Column(Date, nullable=True)
    quantity = Column(Numeric(12, 3), nullable=False, default=0)
    source_type = Column(String(20), nullable=False)
    prescription_item_id = Column(uuid_type(), nullable=True)
