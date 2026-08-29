from typing import List, Optional, Tuple
from datetime import date, datetime, timedelta
from sqlalchemy.orm import Session
from sqlalchemy import select, update, and_, or_

from app.modules.cabinet.models import MedicineCabinet, CabinetItem, CabinetItemTransaction, ProfileShare, FamilyMember
from app.modules.cabinet.schemas import MedicineCabinetCreate, CabinetItemCreate, CabinetItemUpdate, ProfileShareInviteRequest


class CabinetRepository:
    def __init__(self, db: Session):
        self.db = db

    # --- PROFILE SHARE INVITATION & CONSENT ---
    def create_share_invite(self, share_in: ProfileShareInviteRequest) -> ProfileShare:
        share = ProfileShare(
            grantor_user_id=share_in.grantor_user_id,
            grantee_user_id=share_in.grantee_user_id,
            cabinet_id=share_in.cabinet_id,
            can_manage=share_in.can_manage,
            view_schedules=share_in.view_schedules,
            notify_missed_dose=share_in.notify_missed_dose,
            status="PENDING"  # Khởi tạo là PENDING, chờ người nhận Chấp nhận!
        )
        self.db.add(share)
        self.db.commit()
        self.db.refresh(share)
        return share

    def respond_to_share_invite(self, share_id: str, action: str) -> Optional[ProfileShare]:
        share = self.db.query(ProfileShare).filter(ProfileShare.share_id == share_id).first()
        if not share:
            return None
        
        now = datetime.utcnow()
        if action.upper() == "ACCEPT":
            share.status = "ACCEPTED"
            share.accepted_at = now
        elif action.upper() == "REJECT":
            share.status = "REJECTED"
            share.rejected_at = now
        
        self.db.commit()
        self.db.refresh(share)
        return share

    def get_pending_invites_for_user(self, grantee_user_id: str) -> List[ProfileShare]:
        """Lấy danh sách các Lời mời chia sẻ đang chờ người dùng này Phê duyệt (PENDING)."""
        return self.db.query(ProfileShare).filter(
            ProfileShare.grantee_user_id == grantee_user_id,
            ProfileShare.status == "PENDING"
        ).all()

    def get_accepted_shares_by_grantee(self, grantee_user_id: str) -> List[ProfileShare]:
        """Chỉ lấy các chia sẻ ĐÃ ĐƯỢC CHẤP NHẬN (ACCEPTED) và chưa bị thu hồi!"""
        return self.db.query(ProfileShare).filter(
            ProfileShare.grantee_user_id == grantee_user_id,
            ProfileShare.status == "ACCEPTED",
            ProfileShare.revoked_at.is_(None)
        ).all()

    def revoke_share(self, share_id: str) -> bool:
        share = self.db.query(ProfileShare).filter(ProfileShare.share_id == share_id).first()
        if not share:
            return False
        share.status = "REVOKED"
        share.revoked_at = datetime.utcnow()
        self.db.commit()
        return True

    def check_user_permission(self, cabinet_id: str, user_id: str) -> Tuple[bool, bool]:
        """
        Kiểm tra quyền của user với cabinet_id:
        Trả về (has_access: bool, can_manage: bool)
        """
        cabinet = self.get_cabinet(cabinet_id)
        if not cabinet:
            return False, False

        # 1. Owner của tủ
        if cabinet.owner_user_id == user_id:
            return True, True

        # 2. Thành viên của Family sở hữu tủ gia đình
        if cabinet.owner_family_id:
            member = self.db.query(FamilyMember).filter(
                FamilyMember.family_id == cabinet.owner_family_id,
                FamilyMember.user_id == user_id
            ).first()
            if member:
                return True, True

        # 3. Check ProfileShare đã ĐỒNG Ý (ACCEPTED)
        if cabinet.owner_user_id:
            share = self.db.query(ProfileShare).filter(
                ProfileShare.grantor_user_id == cabinet.owner_user_id,
                ProfileShare.grantee_user_id == user_id,
                ProfileShare.status == "ACCEPTED",
                ProfileShare.revoked_at.is_(None)
            ).first()
            if share:
                return True, share.can_manage

        return False, False

    # --- CABINET CRUD ---
    def create_cabinet(self, cabinet_in: MedicineCabinetCreate) -> MedicineCabinet:
        cabinet = MedicineCabinet(
            cabinet_type=cabinet_in.cabinet_type,
            cabinet_name=cabinet_in.cabinet_name,
            owner_user_id=cabinet_in.owner_user_id,
            owner_family_id=cabinet_in.owner_family_id,
        )
        self.db.add(cabinet)
        self.db.commit()
        self.db.refresh(cabinet)
        return cabinet

    def get_cabinet(self, cabinet_id: str) -> Optional[MedicineCabinet]:
        return self.db.query(MedicineCabinet).filter(MedicineCabinet.cabinet_id == cabinet_id).first()

    def list_cabinets(self, user_id: Optional[str] = None, family_id: Optional[str] = None) -> List[MedicineCabinet]:
        query = self.db.query(MedicineCabinet)
        conditions = []
        if user_id:
            conditions.append(MedicineCabinet.owner_user_id == user_id)
        if family_id:
            conditions.append(MedicineCabinet.owner_family_id == family_id)
        if conditions:
            query = query.filter(or_(*conditions))
        return query.all()

    def list_shared_cabinets(self, grantee_user_id: str) -> List[MedicineCabinet]:
        # CHỈ LẤY CÁC TỦ THUỐC ĐÃ ĐƯỢC ĐỒNG Ý CHẤP NHẬN (ACCEPTED)
        shares = self.get_accepted_shares_by_grantee(grantee_user_id)
        grantor_ids = [s.grantor_user_id for s in shares]
        if not grantor_ids:
            return []
        return self.db.query(MedicineCabinet).filter(
            MedicineCabinet.owner_user_id.in_(grantor_ids),
            MedicineCabinet.cabinet_type == "PERSONAL"
        ).all()

    # --- CABINET ITEM CRUD ---
    def create_item(self, cabinet_id: str, item_in: CabinetItemCreate) -> CabinetItem:
        item = CabinetItem(
            cabinet_id=cabinet_id,
            drug_name=item_in.drug_name,
            type=item_in.type,
            drug_id=item_in.drug_id,
            prescription_id=item_in.prescription_id,
            quantity=item_in.quantity,
            unit=item_in.unit,
            dosage=item_in.dosage,
            shape=item_in.shape,
            color_hex=item_in.color_hex,
            photo_url=item_in.photo_url,
            expiry_date=item_in.expiry_date,
            min_quantity_warning=item_in.min_quantity_warning,
            added_by_user_id=item_in.added_by_user_id,
            notes=item_in.notes,
        )
        self.db.add(item)
        self.db.commit()
        self.db.refresh(item)

        # Log initial creation transaction
        if item_in.quantity > 0:
            self.create_transaction(
                item_id=item.cabinet_item_id,
                action_type="MANUAL_ADD",
                quantity_change=item_in.quantity,
                quantity_after=item_in.quantity,
                performed_by_user_id=item_in.added_by_user_id,
                notes="Khởi tạo thuốc vào tủ"
            )

        return item

    def get_item(self, item_id: str) -> Optional[CabinetItem]:
        return self.db.query(CabinetItem).filter(
            CabinetItem.cabinet_item_id == item_id,
            CabinetItem.is_deleted == False
        ).first()

    def list_items(
        self,
        cabinet_id: str,
        item_type: Optional[str] = None,
        search_query: Optional[str] = None
    ) -> List[CabinetItem]:
        query = self.db.query(CabinetItem).filter(
            CabinetItem.cabinet_id == cabinet_id,
            CabinetItem.is_deleted == False
        )
        if item_type:
            query = query.filter(CabinetItem.type == item_type)
        if search_query:
            query = query.filter(CabinetItem.drug_name.ilike(f"%{search_query}%"))
        return query.order_by(CabinetItem.created_at.desc()).all()

    def update_item(self, item_id: str, item_in: CabinetItemUpdate) -> Optional[CabinetItem]:
        item = self.get_item(item_id)
        if not item:
            return None

        update_data = item_in.model_dump(exclude_unset=True)
        for field, value in update_data.items():
            setattr(item, field, value)

        item.updated_at = datetime.utcnow()
        self.db.commit()
        self.db.refresh(item)
        return item

    def delete_item(self, item_id: str) -> bool:
        item = self.get_item(item_id)
        if not item:
            return False
        item.is_deleted = True
        item.updated_at = datetime.utcnow()
        self.db.commit()
        return True

    # --- TRANSACTION & AUDIT LOG ---
    def create_transaction(
        self,
        item_id: str,
        action_type: str,
        quantity_change: int,
        quantity_after: int,
        performed_by_user_id: Optional[str] = None,
        notes: Optional[str] = None
    ) -> CabinetItemTransaction:
        tx = CabinetItemTransaction(
            item_id=item_id,
            action_type=action_type,
            quantity_change=quantity_change,
            quantity_after=quantity_after,
            performed_by_user_id=performed_by_user_id,
            notes=notes
        )
        self.db.add(tx)
        self.db.commit()
        self.db.refresh(tx)
        return tx

    def list_transactions(self, item_id: str) -> List[CabinetItemTransaction]:
        return self.db.query(CabinetItemTransaction).filter(
            CabinetItemTransaction.item_id == item_id
        ).order_by(CabinetItemTransaction.created_at.desc()).all()

    # --- ALERTS & CHECKS ---
    def get_low_stock_items(self, cabinet_id: str) -> List[CabinetItem]:
        return self.db.query(CabinetItem).filter(
            CabinetItem.cabinet_id == cabinet_id,
            CabinetItem.is_deleted == False,
            CabinetItem.quantity <= CabinetItem.min_quantity_warning
        ).all()

    def get_expiring_soon_items(self, cabinet_id: str, days_threshold: int = 30) -> List[CabinetItem]:
        today = date.today()
        threshold_date = today + timedelta(days=days_threshold)
        return self.db.query(CabinetItem).filter(
            CabinetItem.cabinet_id == cabinet_id,
            CabinetItem.is_deleted == False,
            CabinetItem.expiry_date.isnot(None),
            CabinetItem.expiry_date >= today,
            CabinetItem.expiry_date <= threshold_date
        ).all()

    def get_expired_items(self, cabinet_id: str) -> List[CabinetItem]:
        today = date.today()
        return self.db.query(CabinetItem).filter(
            CabinetItem.cabinet_id == cabinet_id,
            CabinetItem.is_deleted == False,
            CabinetItem.expiry_date.isnot(None),
            CabinetItem.expiry_date < today
        ).all()
