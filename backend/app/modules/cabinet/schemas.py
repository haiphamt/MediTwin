from datetime import datetime, date
from typing import Optional, List
from pydantic import BaseModel, Field


# --- FAMILY & PROFILE SHARE SCHEMAS ---
class ProfileShareInviteRequest(BaseModel):
    grantor_user_id: str = Field(..., description="ID người chủ sở hữu tủ thuốc cá nhân gửi lời mời")
    grantee_user_id: str = Field(..., description="ID người thân cụ thể được chọn lọc để gửi lời mời chia sẻ")
    cabinet_id: Optional[str] = Field(None, description="ID tủ thuốc cá nhân cụ thể được chọn để chia sẻ")
    can_manage: bool = Field(False, description="False: VIEW_ONLY (Chỉ xem), True: CanManage (Được thêm/sửa/trừ kho)")
    view_schedules: bool = Field(True, description="Cho phép xem lịch uống thuốc")
    notify_missed_dose: bool = Field(True, description="Gửi thông báo nhắc nhở cho người thân khi CHƯA/QUÊN UỐNG THUỐC")


class ProfileShareRespondRequest(BaseModel):
    response: str = Field(..., example="ACCEPT", description="'ACCEPT' (Chấp nhận lời mời) hoặc 'REJECT' (Từ chối)")


class ProfileShareResponse(BaseModel):
    share_id: str
    cabinet_id: Optional[str] = None
    grantor_user_id: str
    grantee_user_id: str
    status: str = Field(..., example="PENDING", description="'PENDING', 'ACCEPTED', 'REJECTED', 'REVOKED'")
    can_manage: bool
    view_schedules: bool
    notify_missed_dose: bool
    granted_at: datetime
    accepted_at: Optional[datetime] = None
    rejected_at: Optional[datetime] = None
    revoked_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class SharedCabinetResponse(BaseModel):
    cabinet_id: str
    cabinet_name: str
    owner_user_id: str
    permission: str = Field(..., example="VIEW_ONLY", description="'VIEW_ONLY' hoặc 'CAN_MANAGE'")
    status: str = Field("ACCEPTED", example="ACCEPTED")
    notify_missed_dose: bool = Field(True, description="Bật/Tắt nhận thông báo khi người thân quên uống thuốc")
    share_id: str
    granted_at: datetime


# --- MISSED DOSE ALERT SCHEMA ---
class MissedDoseAlertItem(BaseModel):
    share_id: str
    patient_user_id: str
    patient_name: str
    drug_name: str
    scheduled_time: str
    status: str = Field("MISSED", example="MISSED", description="Trạng thái: 'MISSED' (Quên uống) hoặc 'PENDING_OVERDUE' (Quá giờ chưa uống)")
    alert_message: str = Field(..., example="Bố (User A) chưa uống thuốc 'Amlodipin 5mg' lịch 08:00 sáng. Hãy nhắc Bố uống nhé!")


# --- CABINET SCHEMAS ---
class MedicineCabinetBase(BaseModel):
    cabinet_type: str = Field("PERSONAL", description="'PERSONAL' hoặc 'FAMILY'")
    cabinet_name: str = Field(..., example="Tủ thuốc Gia Đình")
    owner_user_id: Optional[str] = None
    owner_family_id: Optional[str] = None


class MedicineCabinetCreate(MedicineCabinetBase):
    pass


class MedicineCabinetResponse(MedicineCabinetBase):
    cabinet_id: str
    created_at: datetime

    class Config:
        from_attributes = True


# --- CABINET ITEM SCHEMAS ---
class CabinetItemBase(BaseModel):
    drug_name: str = Field(..., example="Panadol Extra 500mg")
    type: str = Field("OTC", description="'PRESCRIPTION', 'OTC', hoặc 'CUSTOM'")
    drug_id: Optional[str] = None
    prescription_id: Optional[str] = None
    quantity: int = Field(0, ge=0, description="Số lượng tồn kho hiện tại")
    unit: str = Field("viên", example="viên")
    dosage: Optional[str] = Field(None, example="500mg")
    shape: Optional[str] = Field("pill", example="pill")
    color_hex: Optional[str] = Field("#5B8DEF", example="#5B8DEF")
    photo_url: Optional[str] = None
    expiry_date: Optional[date] = None
    min_quantity_warning: int = Field(5, ge=0, description="Ngưỡng bắt đầu cảnh báo sắp hết")
    notes: Optional[str] = None


class CabinetItemCreate(CabinetItemBase):
    added_by_user_id: Optional[str] = None


class CabinetItemUpdate(BaseModel):
    drug_name: Optional[str] = None
    type: Optional[str] = None
    quantity: Optional[int] = Field(None, ge=0)
    unit: Optional[str] = None
    dosage: Optional[str] = None
    shape: Optional[str] = None
    color_hex: Optional[str] = None
    photo_url: Optional[str] = None
    expiry_date: Optional[date] = None
    min_quantity_warning: Optional[int] = Field(None, ge=0)
    notes: Optional[str] = None


class CabinetItemResponse(CabinetItemBase):
    cabinet_item_id: str
    cabinet_id: str
    added_by_user_id: Optional[str] = None
    is_deleted: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# --- STEPPER & QUICK ADD QUANTITY SCHEMAS ---
class QuantityAdjustRequest(BaseModel):
    delta: int = Field(..., example=1, description="Số lượng cộng/trừ (+1, -1, +5, +10...)")
    performed_by_user_id: Optional[str] = None
    notes: Optional[str] = Field(None, example="Thêm nhanh từ Bottom Sheet")


# --- AUTO DEDUCT ON INTAKE CONFIRMATION ---
class AutoDeductRequest(BaseModel):
    dose_amount: int = Field(..., gt=0, example=1, description="Số lượng thuốc vừa uống")
    schedule_time_id: Optional[str] = None
    performed_by_user_id: Optional[str] = None
    notes: Optional[str] = Field("Tự động trừ kho khi bấm Đã uống thuốc", example="Xác nhận lịch nhắc 08:00")


# --- OCR PRESCRIPTION IMPORT SCHEMAS ---
class PrescriptionImportItem(BaseModel):
    drug_name: str
    drug_id: Optional[str] = None
    quantity: int = Field(..., gt=0)
    unit: str = "viên"
    dosage: Optional[str] = None
    expiry_date: Optional[date] = None


class PrescriptionImportRequest(BaseModel):
    prescription_id: str
    cabinet_id: str
    items: List[PrescriptionImportItem]
    added_by_user_id: Optional[str] = None


# --- TRANSACTION / AUDIT LOG SCHEMAS ---
class TransactionResponse(BaseModel):
    transaction_id: str
    item_id: str
    action_type: str
    quantity_change: int
    quantity_after: int
    performed_by_user_id: Optional[str] = None
    notes: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True


# --- ALERTS RESPONSE SCHEMA ---
class CabinetAlertsResponse(BaseModel):
    cabinet_id: str
    low_stock_items: List[CabinetItemResponse]
    expiring_soon_items: List[CabinetItemResponse]  # Trong vòng 30 ngày
    expired_items: List[CabinetItemResponse]        # Đã quá hạn dùng
