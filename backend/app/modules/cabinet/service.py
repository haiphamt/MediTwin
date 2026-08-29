from typing import List, Tuple, Optional
from datetime import datetime
from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.modules.cabinet.repository import CabinetRepository
from app.modules.cabinet.models import CabinetItem, MedicineCabinet, ProfileShare
from app.modules.cabinet.schemas import (
    MedicineCabinetCreate, CabinetItemCreate, CabinetItemUpdate,
    QuantityAdjustRequest, AutoDeductRequest, PrescriptionImportRequest,
    CabinetAlertsResponse, ProfileShareInviteRequest, ProfileShareResponse, SharedCabinetResponse,
    MissedDoseAlertItem
)


class CabinetService:
    def __init__(self, db: Session):
        self.repo = CabinetRepository(db)

    # --- PROFILE SHARE INVITATION & CONSENT ---
    def send_share_invitation(self, share_in: ProfileShareInviteRequest) -> ProfileShare:
        """
        Gửi lời mời chia sẻ Tủ thuốc cá nhân tới 1 người thân cụ thể.
        Chế độ mặc định là PENDING - Cần người nhận bấm Đồng ý (ACCEPT) mới kích hoạt.
        """
        return self.repo.create_share_invite(share_in)

    def respond_to_share_invitation(self, share_id: str, action: str) -> ProfileShare:
        """
        Người thân tiếp nhận Lời mời chia sẻ và bấm Đồng ý ('ACCEPT') hoặc Từ chối ('REJECT').
        """
        if action.upper() not in ["ACCEPT", "REJECT"]:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Hành động không hợp lệ. Chỉ chấp nhận 'ACCEPT' hoặc 'REJECT'."
            )
        share = self.repo.respond_to_share_invite(share_id, action)
        if not share:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Bản ghi lời mời chia sẻ với ID '{share_id}' không tồn tại."
            )
        return share

    def list_pending_invitations(self, user_id: str) -> List[ProfileShareResponse]:
        """Lấy danh sách các Lời mời chia sẻ đang chờ người dùng này Đồng ý."""
        shares = self.repo.get_pending_invites_for_user(user_id)
        return [ProfileShareResponse.model_validate(s) for s in shares]

    def list_shared_cabinets(self, user_id: str) -> List[SharedCabinetResponse]:
        """Lấy danh sách các Tủ thuốc cá nhân của người thân ĐÃ ĐƯỢC CHẤP NHẬN chia sẻ."""
        shares = self.repo.get_accepted_shares_by_grantee(user_id)
        cabinets = self.repo.list_shared_cabinets(user_id)
        
        result = []
        share_map = {s.grantor_user_id: s for s in shares}
        for cab in cabinets:
            share = share_map.get(cab.owner_user_id)
            if share:
                perm = "CAN_MANAGE" if share.can_manage else "VIEW_ONLY"
                result.append(SharedCabinetResponse(
                    cabinet_id=cab.cabinet_id,
                    cabinet_name=cab.cabinet_name,
                    owner_user_id=cab.owner_user_id,
                    permission=perm,
                    status=share.status,
                    notify_missed_dose=share.notify_missed_dose,
                    share_id=share.share_id,
                    granted_at=share.granted_at
                ))
        return result

    def get_missed_dose_alerts_for_caregiver(self, caregiver_user_id: str) -> List[MissedDoseAlertItem]:
        """
        Quét danh sách người thân đã đồng ý chia sẻ và bật 'notify_missed_dose = True'.
        Phát cảnh báo cho Người Thân khi bệnh nhân CHƯA UỐNG / Quên uống thuốc đúng giờ!
        """
        accepted_shares = self.repo.get_accepted_shares_by_grantee(caregiver_user_id)
        alerts = []

        for share in accepted_shares:
            if not share.notify_missed_dose:
                continue

            # Check tủ thuốc của grantor
            grantor_id = share.grantor_user_id
            cabinets = self.repo.list_cabinets(user_id=grantor_id)
            for cab in cabinets:
                items = self.repo.list_items(cab.cabinet_id)
                for item in items:
                    # Nếu thuốc là PRESCRIPTION và chưa thấy giao dịch uống hôm nay -> phát cảnh báo
                    txs = self.repo.list_transactions(item.cabinet_item_id)
                    today_intakes = [
                        t for t in txs 
                        if t.action_type == "INTAKE_AUTO_DEDUCT" and t.created_at.date() == datetime.utcnow().date()
                    ]
                    if item.type == "PRESCRIPTION" and not today_intakes:
                        alerts.append(MissedDoseAlertItem(
                            share_id=share.share_id,
                            patient_user_id=grantor_id,
                            patient_name=f"Người thân (Mã ID: {grantor_id})",
                            drug_name=item.drug_name,
                            scheduled_time="08:00 Sáng",
                            status="MISSED",
                            alert_message=f"🚨 CẢNH BÁO: Người thân ({grantor_id}) CHƯA UỐNG THUỐC '{item.drug_name}' theo lịch. Hãy nhắc người thân nhé!"
                        ))
        return alerts

    def revoke_share(self, share_id: str) -> bool:
        """Thu hồi quyền chia sẻ Tủ thuốc."""
        success = self.repo.revoke_share(share_id)
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Bản ghi chia sẻ với ID '{share_id}' không tồn tại."
            )
        return True

    # --- CABINET CRUD ---
    def create_cabinet(self, cabinet_in: MedicineCabinetCreate) -> MedicineCabinet:
        return self.repo.create_cabinet(cabinet_in)

    def get_cabinet(self, cabinet_id: str) -> MedicineCabinet:
        cabinet = self.repo.get_cabinet(cabinet_id)
        if not cabinet:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Tủ thuốc với ID '{cabinet_id}' không tồn tại."
            )
        return cabinet

    def list_cabinets(self, user_id: Optional[str] = None, family_id: Optional[str] = None) -> List[MedicineCabinet]:
        return self.repo.list_cabinets(user_id=user_id, family_id=family_id)

    def add_item_to_cabinet(self, cabinet_id: str, item_in: CabinetItemCreate) -> CabinetItem:
        # Check cabinet exists
        self.get_cabinet(cabinet_id)
        return self.repo.create_item(cabinet_id, item_in)

    def get_item(self, item_id: str) -> CabinetItem:
        item = self.repo.get_item(item_id)
        if not item:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Món thuốc với ID '{item_id}' không tồn tại trong tủ."
            )
        return item

    def list_cabinet_items(
        self,
        cabinet_id: str,
        item_type: Optional[str] = None,
        search_query: Optional[str] = None
    ) -> List[CabinetItem]:
        self.get_cabinet(cabinet_id)
        return self.repo.list_items(cabinet_id, item_type=item_type, search_query=search_query)

    def update_item(self, item_id: str, item_in: CabinetItemUpdate) -> CabinetItem:
        updated = self.repo.update_item(item_id, item_in)
        if not updated:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Món thuốc với ID '{item_id}' không tồn tại."
            )
        return updated

    def delete_item(self, item_id: str) -> bool:
        success = self.repo.delete_item(item_id)
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Món thuốc với ID '{item_id}' không tồn tại."
            )
        return True

    def adjust_item_quantity(self, item_id: str, req: QuantityAdjustRequest) -> CabinetItem:
        item = self.get_item(item_id)
        new_quantity = item.quantity + req.delta
        if new_quantity < 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Số lượng tồn kho không thể giảm xuống dưới 0 (Tồn hiện tại: {item.quantity}, Yêu cầu trừ: {abs(req.delta)})."
            )

        item.quantity = new_quantity
        item.updated_at = datetime.utcnow()
        self.repo.db.commit()
        self.repo.db.refresh(item)

        action_type = "STEPPER_ADJUST" if abs(req.delta) == 1 else "QUICK_ADD_BOTSHEET"
        if req.delta < 0:
            action_type = "MANUAL_DEDUCT"

        self.repo.create_transaction(
            item_id=item.cabinet_item_id,
            action_type=action_type,
            quantity_change=req.delta,
            quantity_after=new_quantity,
            performed_by_user_id=req.performed_by_user_id,
            notes=req.notes or f"Điều chỉnh số lượng kho {req.delta:+d}"
        )
        return item

    def auto_deduct_item_quantity(self, item_id: str, req: AutoDeductRequest) -> CabinetItem:
        item = self.get_item(item_id)
        new_quantity = max(0, item.quantity - req.dose_amount)
        actual_deducted = item.quantity - new_quantity

        item.quantity = new_quantity
        item.updated_at = datetime.utcnow()
        self.repo.db.commit()
        self.repo.db.refresh(item)

        self.repo.create_transaction(
            item_id=item.cabinet_item_id,
            action_type="INTAKE_AUTO_DEDUCT",
            quantity_change=-actual_deducted,
            quantity_after=new_quantity,
            performed_by_user_id=req.performed_by_user_id,
            notes=req.notes or f"Tự động trừ {req.dose_amount} {item.unit} sau khi xác nhận uống thuốc"
        )
        return item

    def import_prescription(self, req: PrescriptionImportRequest) -> List[CabinetItem]:
        self.get_cabinet(req.cabinet_id)
        imported_items = []

        for p_item in req.items:
            item_in = CabinetItemCreate(
                drug_name=p_item.drug_name,
                drug_id=p_item.drug_id,
                type="PRESCRIPTION",
                prescription_id=req.prescription_id,
                quantity=p_item.quantity,
                unit=p_item.unit,
                dosage=p_item.dosage,
                expiry_date=p_item.expiry_date,
                added_by_user_id=req.added_by_user_id,
                notes=f"Nạp tự động từ Đơn thuốc ID: {req.prescription_id}"
            )
            created = self.repo.create_item(req.cabinet_id, item_in)
            imported_items.append(created)

        return imported_items

    def get_cabinet_alerts(self, cabinet_id: str) -> CabinetAlertsResponse:
        self.get_cabinet(cabinet_id)
        low_stock = self.repo.get_low_stock_items(cabinet_id)
        expiring_soon = self.repo.get_expiring_soon_items(cabinet_id, days_threshold=30)
        expired = self.repo.get_expired_items(cabinet_id)

        return CabinetAlertsResponse(
            cabinet_id=cabinet_id,
            low_stock_items=low_stock,
            expiring_soon_items=expiring_soon,
            expired_items=expired
        )
