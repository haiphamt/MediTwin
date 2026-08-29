from typing import List, Optional
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.cabinet.service import CabinetService
from app.modules.cabinet.schemas import (
    MedicineCabinetCreate, MedicineCabinetResponse,
    CabinetItemCreate, CabinetItemUpdate, CabinetItemResponse,
    QuantityAdjustRequest, AutoDeductRequest, PrescriptionImportRequest,
    TransactionResponse, CabinetAlertsResponse, ProfileShareInviteRequest,
    ProfileShareRespondRequest, ProfileShareResponse, SharedCabinetResponse,
    MissedDoseAlertItem
)

router = APIRouter(prefix="/cabinets", tags=["Cabinet Engine - Tủ Thuốc Gia Đình"])


# --- FAMILY SHARING, CONSENT & MISSED DOSE NOTIFICATIONS ---
@router.post("/shares/invite", response_model=ProfileShareResponse, status_code=status.HTTP_201_CREATED, summary="Gửi Lời mời Chia sẻ Tủ thuốc cá nhân cho người thân")
def send_share_invitation(share_in: ProfileShareInviteRequest, db: Session = Depends(get_db)):
    """
    **Quy trình Phê duyệt Chia sẻ Cụ thể & Chọn lọc:**
    - Người dùng gửi Lời mời chia sẻ tủ thuốc cá nhân cho 1 người thân cụ thể.
    - `notify_missed_dose = True`: Cho phép phát thông báo nhắc nhở người thân khi người dùng quên/chưa uống thuốc.
    - Lời mời được khởi tạo ở trạng thái `PENDING` (Chờ đối phương chấp nhận).
    """
    service = CabinetService(db)
    return service.send_share_invitation(share_in)


@router.post("/shares/{share_id}/respond", response_model=ProfileShareResponse, summary="Phê duyệt (Đồng ý / Từ chối) Lời mời chia sẻ")
def respond_to_share_invitation(share_id: str, req: ProfileShareRespondRequest, db: Session = Depends(get_db)):
    """
    **Phê duyệt từ Người Nhận Chia Sẻ:**
    - Gửi `{"response": "ACCEPT"}` để Đồng ý nhận chia sẻ tủ thuốc.
    - Gửi `{"response": "REJECT"}` để Từ chối nhận chia sẻ tủ thuốc.
    """
    service = CabinetService(db)
    return service.respond_to_share_invitation(share_id, req.response)


@router.get("/shares/pending", response_model=List[ProfileShareResponse], summary="Xem danh sách Lời mời chia sẻ đang chờ Đồng ý")
def list_pending_invitations(
    user_id: str = Query(..., description="ID của người dùng hiện tại"),
    db: Session = Depends(get_db)
):
    """Lấy danh sách các Lời mời chia sẻ tủ thuốc đang ở trạng thái `PENDING` (Chờ phê duyệt)."""
    service = CabinetService(db)
    return service.list_pending_invitations(user_id)


@router.get("/shared-with-me", response_model=List[SharedCabinetResponse], summary="Lấy danh sách Tủ thuốc đã ĐƯỢC ĐỒNG Ý chia sẻ")
def list_shared_cabinets(
    user_id: str = Query(..., description="ID của người dùng hiện tại"),
    db: Session = Depends(get_db)
):
    """Lấy danh sách các tủ thuốc cá nhân của người thân ĐÃ ĐƯỢC CHẤP NHẬN (`ACCEPTED`) chia sẻ."""
    service = CabinetService(db)
    return service.list_shared_cabinets(user_id)


@router.get("/shared/missed-doses", response_model=List[MissedDoseAlertItem], summary="Cảnh báo Người thân CHƯA / QUÊN UỐNG THUỐC")
def get_missed_dose_alerts(
    caregiver_user_id: str = Query(..., description="ID người thân nhận cảnh báo nhắc nhở"),
    db: Session = Depends(get_db)
):
    """
    **Thông báo Nhắc Nhở Gia Đình:**
    - Quét danh sách người thân đã đồng ý chia sẻ tủ thuốc và bật tính năng nhận cảnh báo (`notify_missed_dose = True`).
    - Nếu người thân **CHƯA UỐNG THUỐC / Bỏ lỡ lịch uống trong ngày**, hệ thống tự động trả về Cảnh báo để người thân nhắc nhở nhau!
    """
    service = CabinetService(db)
    return service.get_missed_dose_alerts_for_caregiver(caregiver_user_id)


@router.delete("/shares/{share_id}", status_code=status.HTTP_204_NO_CONTENT, summary="Thu hồi quyền chia sẻ Tủ thuốc")
def revoke_share(share_id: str, db: Session = Depends(get_db)):
    """Thu hồi quyền chia sẻ tủ thuốc cá nhân với thành viên gia đình."""
    service = CabinetService(db)
    service.revoke_share(share_id)
    return None


# --- CABINET ENDPOINTS ---
@router.post("", response_model=MedicineCabinetResponse, status_code=status.HTTP_201_CREATED, summary="Tạo Tủ thuốc mới")
def create_cabinet(cabinet_in: MedicineCabinetCreate, db: Session = Depends(get_db)):
    """Tạo Tủ thuốc mới (Cá nhân hoặc Gia đình)."""
    service = CabinetService(db)
    return service.create_cabinet(cabinet_in)


@router.get("", response_model=List[MedicineCabinetResponse], summary="Lấy danh sách Tủ thuốc")
def list_cabinets(
    user_id: Optional[str] = Query(None, description="Lọc theo Owner User ID"),
    family_id: Optional[str] = Query(None, description="Lọc theo Owner Family ID"),
    db: Session = Depends(get_db)
):
    """Lấy danh sách Tủ thuốc mà người dùng có quyền truy cập."""
    service = CabinetService(db)
    return service.list_cabinets(user_id=user_id, family_id=family_id)


@router.get("/{cabinet_id}", response_model=MedicineCabinetResponse, summary="Xem chi tiết Tủ thuốc")
def get_cabinet(cabinet_id: str, db: Session = Depends(get_db)):
    service = CabinetService(db)
    return service.get_cabinet(cabinet_id)


# --- CABINET ITEM ENDPOINTS ---
@router.get("/{cabinet_id}/items", response_model=List[CabinetItemResponse], summary="Lấy danh sách thuốc trong tủ")
def list_cabinet_items(
    cabinet_id: str,
    item_type: Optional[str] = Query(None, description="Lọc theo loại: 'PRESCRIPTION', 'OTC', 'CUSTOM'"),
    search: Optional[str] = Query(None, description="Tìm kiếm theo tên thuốc"),
    db: Session = Depends(get_db)
):
    """Lấy danh sách các món thuốc đang có trong tủ."""
    service = CabinetService(db)
    return service.list_cabinet_items(cabinet_id, item_type=item_type, search_query=search)


@router.post("/{cabinet_id}/items", response_model=CabinetItemResponse, status_code=status.HTTP_201_CREATED, summary="Thêm thuốc mới vào tủ")
def add_item_to_cabinet(
    cabinet_id: str,
    item_in: CabinetItemCreate,
    db: Session = Depends(get_db)
):
    """Thêm một món thuốc mới vào Tủ thuốc (Hỗ trợ nhập thủ công, custom photo/color/shape)."""
    service = CabinetService(db)
    return service.add_item_to_cabinet(cabinet_id, item_in)


@router.get("/items/{item_id}", response_model=CabinetItemResponse, summary="Xem chi tiết món thuốc")
def get_cabinet_item(item_id: str, db: Session = Depends(get_db)):
    service = CabinetService(db)
    return service.get_item(item_id)


@router.put("/items/{item_id}", response_model=CabinetItemResponse, summary="Cập nhật thông tin món thuốc")
def update_cabinet_item(item_id: str, item_in: CabinetItemUpdate, db: Session = Depends(get_db)):
    """Cập nhật thông tin chi tiết món thuốc."""
    service = CabinetService(db)
    return service.update_item(item_id, item_in)


@router.delete("/items/{item_id}", status_code=status.HTTP_204_NO_CONTENT, summary="Xóa món thuốc khỏi tủ")
def delete_cabinet_item(item_id: str, db: Session = Depends(get_db)):
    """Đánh dấu xóa món thuốc khỏi tủ (Soft delete)."""
    service = CabinetService(db)
    service.delete_item(item_id)
    return None


# --- CORE LOGIC: STEPPER & AUTO-DEDUCT & OCR IMPORT ---
@router.patch("/items/{item_id}/quantity", response_model=CabinetItemResponse, summary="Tăng/Giảm tồn kho nhanh (Stepper & Bottom Sheet)")
def adjust_item_quantity(item_id: str, req: QuantityAdjustRequest, db: Session = Depends(get_db)):
    """
    Tăng hoặc giảm nhanh số lượng tồn kho của món thuốc:
    - Bấm Stepper `[-] [+]` trên thẻ thuốc (+1 hoặc -1 viên).
    - Bấm chip chọn nhanh trên Bottom Sheet (+5, +10, +20 viên).
    """
    service = CabinetService(db)
    return service.adjust_item_quantity(item_id, req)


@router.post("/items/{item_id}/auto-deduct", response_model=CabinetItemResponse, summary="Tự động trừ kho khi xác nhận uống thuốc")
def auto_deduct_item_quantity(item_id: str, req: AutoDeductRequest, db: Session = Depends(get_db)):
    """
    Nghiệp vụ tự động trừ tồn kho khi người dùng bấm nút **'Đã uống thuốc'** trên màn hình Lịch nhắc.
    """
    service = CabinetService(db)
    return service.auto_deduct_item_quantity(item_id, req)


@router.post("/import-prescription", response_model=List[CabinetItemResponse], status_code=status.HTTP_201_CREATED, summary="Nạp thuốc từ Đơn thuốc OCR")
def import_prescription(req: PrescriptionImportRequest, db: Session = Depends(get_db)):
    """
    Nạp nhanh danh sách thuốc từ Đơn thuốc đã được bóc tách OCR và duyệt bởi người dùng.
    """
    service = CabinetService(db)
    return service.import_prescription(req)


# --- AUDIT LOG & ALERTS ---
@router.get("/items/{item_id}/transactions", response_model=List[TransactionResponse], summary="Xem nhật ký biến động kho")
def list_item_transactions(item_id: str, db: Session = Depends(get_db)):
    """Xem lịch sử tăng/giảm/trừ kho của món thuốc này."""
    service = CabinetService(db)
    service.get_item(item_id)
    return service.repo.list_transactions(item_id)


@router.get("/{cabinet_id}/alerts", response_model=CabinetAlertsResponse, summary="Lấy danh sách Cảnh báo Hạn dùng & Tồn kho")
def get_cabinet_alerts(cabinet_id: str, db: Session = Depends(get_db)):
    """
    Lấy danh sách các thuốc:
    - Thuốc sắp hết tồn kho (`quantity <= min_quantity_warning`).
    - Thuốc sắp hết hạn (trong vòng 30 ngày).
    - Thuốc đã quá hạn sử dụng.
    """
    service = CabinetService(db)
    return service.get_cabinet_alerts(cabinet_id)
