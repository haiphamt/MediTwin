import uuid
from datetime import datetime, date
from sqlalchemy import Column, String, Integer, DateTime, Date, Boolean, ForeignKey, Text
from sqlalchemy.orm import relationship
from app.core.database import Base


def generate_uuid() -> str:
    return str(uuid.uuid4())


class Family(Base):
    """Bảng Gia Đình (Ánh xạ FAMILY trong CSDL.md)"""
    __tablename__ = "families"

    family_id = Column(String(36), primary_key=True, default=generate_uuid)
    family_name = Column(String(100), nullable=False)
    created_by_user_id = Column(String(36), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    members = relationship("FamilyMember", back_populates="family", cascade="all, delete-orphan")


class FamilyMember(Base):
    """Bảng Thành Viên Gia Đình (Ánh xạ FAMILY_MEMBER trong CSDL.md)"""
    __tablename__ = "family_members"

    family_id = Column(String(36), ForeignKey("families.family_id", ondelete="CASCADE"), primary_key=True)
    user_id = Column(String(36), primary_key=True)
    role_in_family = Column(String(50), nullable=False, default="MEMBER")  # OWNER, ADMIN, MEMBER
    joined_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    family = relationship("Family", back_populates="members")


class ProfileShare(Base):
    """
    Bảng Lời Mời & Chia Sẻ Tủ Thuốc Cá Nhân (Ánh xạ PROFILE_SHARE trong CSDL.md)
    Yêu cầu đồng ý 2 bên (PENDING -> ACCEPTED/REJECTED), chọn lọc tủ thuốc cụ thể.
    """
    __tablename__ = "profile_shares"

    share_id = Column(String(36), primary_key=True, default=generate_uuid)
    cabinet_id = Column(String(36), ForeignKey("medicine_cabinets.cabinet_id", ondelete="CASCADE"), nullable=True)
    grantor_user_id = Column(String(36), nullable=False)   # Người sở hữu gửi lời mời chia sẻ
    grantee_user_id = Column(String(36), nullable=False)   # Người thân được chọn lọc để chia sẻ
    status = Column(String(20), nullable=False, default="PENDING")  # PENDING, ACCEPTED, REJECTED, REVOKED
    can_manage = Column(Boolean, nullable=False, default=False)     # False: VIEW_ONLY, True: CanManage
    view_schedules = Column(Boolean, nullable=False, default=True)
    notify_missed_dose = Column(Boolean, nullable=False, default=True) # Thông báo cho người thân khi chưa/quên uống thuốc
    granted_at = Column(DateTime, default=datetime.utcnow)
    accepted_at = Column(DateTime, nullable=True)
    rejected_at = Column(DateTime, nullable=True)
    revoked_at = Column(DateTime, nullable=True)


class MedicineCabinet(Base):
    """
    Bảng Tủ Thuốc (Ánh xạ MEDICINE_CABINET trong CSDL.md)
    CabinetType: 'PERSONAL' hoặc 'FAMILY'
    """
    __tablename__ = "medicine_cabinets"

    cabinet_id = Column(String(36), primary_key=True, default=generate_uuid)
    cabinet_type = Column(String(20), nullable=False, default="PERSONAL")
    owner_user_id = Column(String(36), nullable=True)
    owner_family_id = Column(String(36), nullable=True)
    cabinet_name = Column(String(100), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    items = relationship("CabinetItem", back_populates="cabinet", cascade="all, delete-orphan")


class CabinetItem(Base):
    """
    Bảng Thuốc Trong Tủ (Ánh xạ CABINET_ITEM trong CSDL.md & MediTwinUI Spec)
    Type: 'PRESCRIPTION', 'OTC', 'CUSTOM'
    """
    __tablename__ = "cabinet_items"

    cabinet_item_id = Column(String(36), primary_key=True, default=generate_uuid)
    cabinet_id = Column(String(36), ForeignKey("medicine_cabinets.cabinet_id", ondelete="CASCADE"), nullable=False)
    drug_id = Column(String(36), nullable=True)
    drug_name = Column(String(255), nullable=False)
    type = Column(String(20), nullable=False, default="OTC")  # PRESCRIPTION, OTC, CUSTOM
    prescription_id = Column(String(36), nullable=True)
    quantity = Column(Integer, nullable=False, default=0)
    unit = Column(String(50), nullable=False, default="viên")
    dosage = Column(String(100), nullable=True)
    shape = Column(String(50), nullable=True, default="pill")  # pill, capsule, liquid, other
    color_hex = Column(String(10), nullable=True, default="#5B8DEF")
    photo_url = Column(Text, nullable=True)
    expiry_date = Column(Date, nullable=True)
    min_quantity_warning = Column(Integer, nullable=False, default=5)
    added_by_user_id = Column(String(36), nullable=True)
    notes = Column(Text, nullable=True)
    is_deleted = Column(Boolean, nullable=False, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    cabinet = relationship("MedicineCabinet", back_populates="items")
    transactions = relationship("CabinetItemTransaction", back_populates="item", cascade="all, delete-orphan")


class CabinetItemTransaction(Base):
    """
    Nhật ký biến động kho (Audit Log cho từng thao tác tăng/giảm/trừ kho)
    ActionType: 'MANUAL_ADD', 'STEPPER_ADJUST', 'QUICK_ADD_BOTSHEET', 'INTAKE_AUTO_DEDUCT', 'OCR_IMPORT', 'EXPIRED_DISCARD'
    """
    __tablename__ = "cabinet_item_transactions"

    transaction_id = Column(String(36), primary_key=True, default=generate_uuid)
    item_id = Column(String(36), ForeignKey("cabinet_items.cabinet_item_id", ondelete="CASCADE"), nullable=False)
    action_type = Column(String(30), nullable=False)
    quantity_change = Column(Integer, nullable=False)  # Ví dụ: +10, -1, -2
    quantity_after = Column(Integer, nullable=False)   # Số lượng tồn kho sau khi thực hiện
    performed_by_user_id = Column(String(36), nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    item = relationship("CabinetItem", back_populates="transactions")
