"""
models.py — SQLAlchemy ORM models

Chỉ định nghĩa các bảng dùng cho chatbot phòng khám:
  DRUG, ACTIVE_INGREDIENT, DRUG_INGREDIENT, INDICATION,
  MEDICINE_CABINET, CABINET_ITEM

Tương thích với schema lớn của HealthCare app (Database.md).
Thay đổi so với schema gốc:
  - Thêm cột LotNumber vào CabinetItem để phân biệt nhiều lô thuốc.
  - CabinetType hỗ trợ thêm giá trị 'clinic'.
"""

from datetime import datetime
from sqlalchemy import (
    Integer, String, Text, Float, DateTime,
    ForeignKey, CheckConstraint
)
from sqlalchemy.orm import Mapped, mapped_column, relationship
from database import Base


class Drug(Base):
    """
    Bảng DRUG — thông tin thuốc.
    BrandName: tên thương mại (VD: Panadol, Amoxil)
    """
    __tablename__ = "DRUG"

    DrugID: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    BrandName: Mapped[str] = mapped_column(String(255), nullable=False)
    RegistrationNumber: Mapped[str | None] = mapped_column(String(100))
    Manufacturer: Mapped[str | None] = mapped_column(String(255))
    DosageForm: Mapped[str | None] = mapped_column(String(100))   # Viên nén, siro, tiêm...
    Unit: Mapped[str | None] = mapped_column(String(50))          # Viên, ml, gói...
    Description: Mapped[str | None] = mapped_column(Text)
    ImageURL: Mapped[str | None] = mapped_column(String(500))

    # Relationships
    ingredients: Mapped[list["DrugIngredient"]] = relationship(back_populates="drug")
    indications: Mapped[list["Indication"]] = relationship(back_populates="drug")
    cabinet_items: Mapped[list["CabinetItem"]] = relationship(back_populates="drug")


class ActiveIngredient(Base):
    """
    Bảng ACTIVE_INGREDIENT — hoạt chất.
    IngredientName: tên tiếng Việt (VD: Paracetamol)
    INNName: tên quốc tế INN (VD: Acetaminophen)
    """
    __tablename__ = "ACTIVE_INGREDIENT"

    IngredientID: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    IngredientName: Mapped[str] = mapped_column(String(255), nullable=False)
    INNName: Mapped[str | None] = mapped_column(String(255))
    Description: Mapped[str | None] = mapped_column(Text)

    # Relationships
    drug_links: Mapped[list["DrugIngredient"]] = relationship(back_populates="ingredient")


class DrugIngredient(Base):
    """Bảng liên kết DRUG ↔ ACTIVE_INGREDIENT (nhiều-nhiều)."""
    __tablename__ = "DRUG_INGREDIENT"

    DrugID: Mapped[int] = mapped_column(ForeignKey("DRUG.DrugID"), primary_key=True)
    IngredientID: Mapped[int] = mapped_column(ForeignKey("ACTIVE_INGREDIENT.IngredientID"), primary_key=True)
    Strength: Mapped[str | None] = mapped_column(String(100))   # VD: "500mg", "250mg/5ml"

    drug: Mapped["Drug"] = relationship(back_populates="ingredients")
    ingredient: Mapped["ActiveIngredient"] = relationship(back_populates="drug_links")


class Indication(Base):
    """
    Bảng INDICATION — công dụng / chỉ định của thuốc.
    Một thuốc có thể có nhiều dòng Indication.
    """
    __tablename__ = "INDICATION"

    IndicationID: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    DrugID: Mapped[int] = mapped_column(ForeignKey("DRUG.DrugID"), nullable=False)
    Content: Mapped[str] = mapped_column(Text, nullable=False)

    drug: Mapped["Drug"] = relationship(back_populates="indications")


class MedicineCabinet(Base):
    """
    Bảng MEDICINE_CABINET — tủ thuốc.
    Phòng khám có 1 dòng duy nhất với CabinetType = 'clinic'.
    """
    __tablename__ = "MEDICINE_CABINET"

    CabinetID: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    # 'personal' | 'family' | 'clinic' — thêm 'clinic' so với schema gốc
    CabinetType: Mapped[str] = mapped_column(
        String(20),
        CheckConstraint("CabinetType IN ('personal', 'family', 'clinic')", name="ck_cabinet_type"),
        nullable=False
    )
    OwnerUserID: Mapped[int | None] = mapped_column(Integer)    # NULL cho kho phòng khám
    OwnerFamilyID: Mapped[int | None] = mapped_column(Integer)  # NULL cho kho phòng khám
    CabinetName: Mapped[str] = mapped_column(String(255), nullable=False)
    CreatedAt: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    items: Mapped[list["CabinetItem"]] = relationship(back_populates="cabinet")


class CabinetItem(Base):
    """
    Bảng CABINET_ITEM — tồn kho từng lô thuốc trong tủ.
    LotNumber: cột mới thêm để phân biệt nhiều lô cùng 1 thuốc.
    Khi 1 thuốc có nhiều lô, ưu tiên báo lô có ExpiryDate gần nhất.
    """
    __tablename__ = "CABINET_ITEM"

    CabinetItemID: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    CabinetID: Mapped[int] = mapped_column(ForeignKey("MEDICINE_CABINET.CabinetID"), nullable=False)
    DrugID: Mapped[int | None] = mapped_column(ForeignKey("DRUG.DrugID"))
    DrugName: Mapped[str] = mapped_column(String(255), nullable=False)   # Tên hiển thị (fallback nếu DrugID null)
    Quantity: Mapped[float | None] = mapped_column(Float)
    Unit: Mapped[str | None] = mapped_column(String(50))
    ExpiryDate: Mapped[datetime | None] = mapped_column(DateTime)
    # LotNumber: cột bổ sung — phân biệt các lô thuốc cùng DrugID
    LotNumber: Mapped[str | None] = mapped_column(String(50))
    AddedByUserID: Mapped[int | None] = mapped_column(Integer)
    Notes: Mapped[str | None] = mapped_column(Text)
    UpdatedAt: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    cabinet: Mapped["MedicineCabinet"] = relationship(back_populates="items")
    drug: Mapped["Drug | None"] = relationship(back_populates="cabinet_items")
