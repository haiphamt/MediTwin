from __future__ import annotations

import logging
import json
from datetime import datetime, timezone, date, time
from decimal import Decimal
from typing import Any, Dict, List, Optional
from uuid import UUID

from sqlalchemy import text
from sqlalchemy.orm import Session

from app.modules.sync.models import ClientMutation, ChangeFeed, Conflict
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.medication.models import (
    Prescription, PrescriptionItem, ScheduleRule, ScheduleTime, DoseOccurrence, IntakeEvent
)
from app.modules.health.models import Profile, Allergy, ChronicCondition
from app.modules.sharing.models import Family, FamilyMember, CaregiverGrant, ProfileShare
from app.modules.identity.models import User, Device

logger = logging.getLogger(__name__)

# Registry mapping canonical entity_type strings to SQLAlchemy model classes
ENTITY_MODEL_REGISTRY: Dict[str, Any] = {
    "inventory.cabinets": Cabinet,
    "inventory.stock_lots": StockLot,
    "inventory.stock_movements": StockMovement,
    "medication.prescriptions": Prescription,
    "medication.prescription_items": PrescriptionItem,
    "medication.schedule_rules": ScheduleRule,
    "medication.schedule_times": ScheduleTime,
    "medication.dose_occurrences": DoseOccurrence,
    "medication.intake_events": IntakeEvent,
    "health.profiles": Profile,
    "health.allergies": Allergy,
    "health.chronic_conditions": ChronicCondition,
    "sharing.families": Family,
    "sharing.family_members": FamilyMember,
    "sharing.caregiver_grants": CaregiverGrant,
    "sharing.profile_shares": ProfileShare,
    "identity.users": User,
    "identity.devices": Device,
}


def entity_to_dict(instance: Any) -> Dict[str, Any]:
    """Convert a SQLAlchemy model instance to a JSON-serializable dictionary."""
    result: Dict[str, Any] = {}
    for col in instance.__table__.columns:
        val = getattr(instance, col.name)
        if isinstance(val, datetime):
            if val.tzinfo is None and col.type.timezone:
                val = val.replace(tzinfo=timezone.utc)
            result[col.name] = val.isoformat()
        elif isinstance(val, (date, time)):
            result[col.name] = val.isoformat()
        elif isinstance(val, Decimal):
            result[col.name] = float(val)
        elif isinstance(val, UUID):
            result[col.name] = str(val)
        else:
            result[col.name] = val
    return result


def pull_changes(
    db: Session,
    cursor: int = 0,
    limit: int = 100,
    profile_id: Optional[str] = None,
) -> Dict[str, Any]:
    """Pull changes from sync.change_feed ordered by server_seq ascending.
    
    In accordance with ADR-001 and DATABASE_DOCUMENTATION.md:
    Cursor is STRICTLY sync.change_feed.server_seq, NEVER timestamp.
    """
    query = db.query(ChangeFeed).filter(ChangeFeed.server_seq > cursor)
    if profile_id:
        query = query.filter(ChangeFeed.profile_id == profile_id)

    records = query.order_by(ChangeFeed.server_seq.asc()).limit(limit).all()

    items = []
    max_seq = cursor
    for rec in records:
        if rec.server_seq > max_seq:
            max_seq = rec.server_seq
        items.append({
            "serverSeq": rec.server_seq,
            "profileId": rec.profile_id,
            "familyId": rec.family_id,
            "entityType": rec.entity_type,
            "entityId": rec.entity_id,
            "operation": rec.operation,
            "rowVersion": rec.row_version,
            "payload": rec.payload,
            "changedAt": rec.changed_at.isoformat() if rec.changed_at else None,
        })

    has_more = len(records) == limit
    return {
        "items": items,
        "nextCursor": max_seq,
        "hasMore": has_more,
    }


def record_change_feed_if_sqlite(
    db: Session,
    entity_type: str,
    entity_id: str,
    operation: str,
    row_version: Optional[int],
    payload: Dict[str, Any],
    actor_user_id: Optional[str] = None,
    device_id: Optional[str] = None,
    request_id: Optional[str] = None,
    profile_id: Optional[str] = None,
) -> None:
    """Helper ghi sync.change_feed thủ công khi chạy trên SQLite (không có trigger)."""
    if db.get_bind().dialect.name == 'sqlite':
        feed_entry = ChangeFeed(
            profile_id=profile_id,
            entity_type=entity_type,
            entity_id=entity_id,
            operation=operation,
            row_version=row_version,
            payload=payload,
            changed_at=datetime.now(timezone.utc),
            actor_user_id=actor_user_id,
            device_id=device_id,
            request_id=request_id,
        )
        db.add(feed_entry)


def apply_batch_mutations(
    db: Session,
    mutations: List[Dict[str, Any]],
    actor_user_id: str,
    device_id: str,
    request_id: Optional[str] = None,
) -> List[Dict[str, Any]]:
    """Xử lý mảng mutation gửi lên từ Mobile Client theo cơ chế Idempotent + OCC.
    
    1. Idempotency Key: (device_id, mutation_id)
       - Nếu đã xử lý trước đó, trả lại kết quả cũ ngay lập tức.
    2. Optimistic Concurrency Control (OCC):
       - Đối với update/delete, so sánh base_version với entity.row_version.
       - Nếu lệch version -> Ghi conflict vào sync.conflicts, không đè dữ liệu.
    """
    results: List[Dict[str, Any]] = []

    for mut in mutations:
        mutation_id = str(mut.get("mutation_id") or mut.get("mutationId"))
        entity_type = mut.get("entity_type") or mut.get("entityType")
        entity_id = str(mut.get("entity_id") or mut.get("entityId"))
        operation = (mut.get("operation") or "update").lower()
        base_version = mut.get("base_version") if "base_version" in mut else mut.get("baseVersion")
        patch = mut.get("patch") or {}

        # 1. Idempotency Check
        existing_mut = (
            db.query(ClientMutation)
            .filter(
                ClientMutation.device_id == device_id,
                ClientMutation.mutation_id == mutation_id,
            )
            .first()
        )
        if existing_mut:
            # Đã tồn tại bản ghi mutation này
            conflict_rec = (
                db.query(Conflict)
                .filter(Conflict.client_mutation_id == existing_mut.id)
                .first()
            )
            results.append({
                "mutationId": mutation_id,
                "status": existing_mut.status,
                "resultVersion": existing_mut.result_version,
                "conflictId": conflict_rec.id if conflict_rec else None,
                "errorCode": existing_mut.error_code,
            })
            continue

        # 2. Tạo ClientMutation record với status 'received'
        client_mutation = ClientMutation(
            device_id=device_id,
            mutation_id=mutation_id,
            actor_user_id=actor_user_id,
            entity_type=entity_type,
            entity_id=entity_id,
            operation=operation,
            base_version=base_version,
            patch=json.loads(json.dumps(patch, default=lambda v: v.isoformat() if isinstance(v, (datetime, date, time)) else float(v) if isinstance(v, Decimal) else str(v))),
            occurred_at=datetime.utcnow(),
            status="received",
        )
        db.add(client_mutation)
        db.flush()

        model_class = ENTITY_MODEL_REGISTRY.get(entity_type)
        if not model_class:
            client_mutation.status = "rejected"
            client_mutation.error_code = f"UNKNOWN_ENTITY_TYPE_{entity_type}"
            results.append({
                "mutationId": mutation_id,
                "status": "rejected",
                "errorCode": client_mutation.error_code,
            })
            continue

        if operation == "insert":
            # Tạo mới bản ghi
            entity_data = dict(patch)
            entity_data["id"] = entity_id
            if hasattr(model_class, "row_version"):
                entity_data["row_version"] = 1

            if model_class is StockMovement and db.get_bind().dialect.name == 'postgresql':
                db.execute(text('''
                    SELECT inventory.record_personal_stock_movement(
                        CAST(:id AS uuid), CAST(:profile_id AS uuid), CAST(:stock_lot_id AS uuid),
                        :movement_type, CAST(:quantity_delta AS numeric), CAST(:mutation_id AS uuid),
                        :reason, CAST(:created_at AS timestamptz))
                '''), {name: entity_data.get(name) for name in (
                    'id', 'profile_id', 'stock_lot_id', 'movement_type', 'quantity_delta',
                    'mutation_id', 'reason', 'created_at',
                )})
            else:
                new_entity = model_class(**entity_data)
                db.add(new_entity)
                db.flush()
                record_change_feed_if_sqlite(
                    db=db, entity_type=entity_type, entity_id=entity_id, operation='insert',
                    row_version=1, payload=entity_to_dict(new_entity), actor_user_id=actor_user_id,
                    device_id=device_id, request_id=request_id, profile_id=getattr(new_entity, 'profile_id', None),
                )

            client_mutation.status = "applied"
            client_mutation.result_version = 1
            client_mutation.applied_at = datetime.utcnow()

            results.append({
                "mutationId": mutation_id,
                "status": "applied",
                "resultVersion": 1,
            })

        elif operation in ("update", "delete"):
            entity = db.query(model_class).filter(model_class.id == entity_id).first()
            if not entity:
                client_mutation.status = "rejected"
                client_mutation.error_code = "ENTITY_NOT_FOUND"
                results.append({
                    "mutationId": mutation_id,
                    "status": "rejected",
                    "errorCode": "ENTITY_NOT_FOUND",
                })
                continue

            current_version = getattr(entity, "row_version", 1)

            # OCC Check
            if base_version is not None and base_version != current_version:
                # Xung đột phiên bản (OCC Conflict)!
                client_mutation.status = "conflict"
                client_mutation.error_code = "OCC_VERSION_MISMATCH"

                conflict_record = Conflict(
                    client_mutation_id=client_mutation.id,
                    entity_type=entity_type,
                    entity_id=entity_id,
                    base_version=base_version,
                    server_version=current_version,
                    client_patch=patch,
                    server_record=entity_to_dict(entity),
                    resolution=None,
                    created_at=datetime.utcnow(),
                )
                db.add(conflict_record)
                db.flush()

                results.append({
                    "mutationId": mutation_id,
                    "status": "conflict",
                    "conflictId": conflict_record.id,
                    "baseVersion": base_version,
                    "serverVersion": current_version,
                    "errorCode": "OCC_VERSION_MISMATCH",
                })
                continue

            # Version khớp: Áp dụng thay đổi
            new_version = current_version + 1
            if operation == "update":
                for k, v in patch.items():
                    if hasattr(entity, k) and k not in ("id", "created_at"):
                        setattr(entity, k, v)
                if hasattr(entity, "row_version"):
                    entity.row_version = new_version
                if hasattr(entity, "updated_at"):
                    entity.updated_at = datetime.utcnow()
            else:  # delete
                if hasattr(entity, "deleted_at"):
                    entity.deleted_at = datetime.utcnow()
                    if hasattr(entity, "row_version"):
                        entity.row_version = new_version
                else:
                    db.delete(entity)

            client_mutation.status = "applied"
            client_mutation.result_version = new_version
            client_mutation.applied_at = datetime.utcnow()

            record_change_feed_if_sqlite(
                db=db,
                entity_type=entity_type,
                entity_id=entity_id,
                operation=operation,
                row_version=new_version,
                payload=entity_to_dict(entity) if operation == "update" else {"id": entity_id},
                actor_user_id=actor_user_id,
                device_id=device_id,
                request_id=request_id,
                profile_id=getattr(entity, "profile_id", None),
            )

            results.append({
                "mutationId": mutation_id,
                "status": "applied",
                "resultVersion": new_version,
            })

    db.commit()
    return results


def resolve_conflict(
    db: Session,
    conflict_id: str,
    resolution: str,  # 'client', 'server', 'merged'
    resolved_by_user_id: str,
    client_patch: Optional[Dict[str, Any]] = None,
) -> Optional[Conflict]:
    """Phân giải xung đột theo quyết định của Client hoặc Caregiver."""
    conflict = db.query(Conflict).filter(Conflict.id == conflict_id).first()
    if not conflict:
        return None

    if conflict.resolution is not None:
        # Đã phân giải trước đó
        return conflict

    if resolution in ("client", "merged"):
        model_class = ENTITY_MODEL_REGISTRY.get(conflict.entity_type)
        if model_class:
            entity = db.query(model_class).filter(model_class.id == conflict.entity_id).first()
            if entity:
                patch_to_apply = client_patch if client_patch is not None else conflict.client_patch
                for k, v in patch_to_apply.items():
                    if hasattr(entity, k) and k not in ("id", "created_at"):
                        setattr(entity, k, v)
                new_ver = (getattr(entity, "row_version", 1) or 1) + 1
                if hasattr(entity, "row_version"):
                    entity.row_version = new_ver
                if hasattr(entity, "updated_at"):
                    entity.updated_at = datetime.utcnow()

                record_change_feed_if_sqlite(
                    db=db,
                    entity_type=conflict.entity_type,
                    entity_id=conflict.entity_id,
                    operation="update",
                    row_version=new_ver,
                    payload=entity_to_dict(entity),
                    actor_user_id=resolved_by_user_id,
                    profile_id=getattr(entity, "profile_id", None),
                )

    conflict.resolution = resolution
    conflict.resolved_by_user_id = resolved_by_user_id
    conflict.resolved_at = datetime.utcnow()
    db.commit()
    db.refresh(conflict)
    return conflict
