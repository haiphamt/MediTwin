from __future__ import annotations

from typing import Any, Dict, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, Header, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.schemas import CoreApiSchema, api_success, api_error
from app.modules.sync.service import pull_changes, apply_batch_mutations, resolve_conflict

router = APIRouter(prefix="/sync", tags=["Sync Engine"])


class MutationItemSchema(CoreApiSchema):
    mutation_id: str
    entity_type: str
    entity_id: str
    operation: str  # insert, update, delete
    base_version: Optional[int] = None
    patch: Dict[str, Any] = {}


class SyncBatchRequest(CoreApiSchema):
    device_id: str
    actor_user_id: Optional[str] = "default-user"
    mutations: List[Dict[str, Any]]


class ResolveConflictRequest(CoreApiSchema):
    resolution: str  # client, server, merged
    resolved_by_user_id: Optional[str] = "default-user"
    client_patch: Optional[Dict[str, Any]] = None
    # Support spec aliases
    chosen_source: Optional[str] = None
    resolved_payload: Optional[Dict[str, Any]] = None


@router.get("/pull")
def pull_sync_changes(
    cursor: int = Query(0, description="Monotonic sequence cursor server_seq"),
    limit: int = Query(100, ge=1, le=500),
    profile_id: Optional[str] = Query(None, alias="profileID"),
    db: Session = Depends(get_db),
):
    """Kéo dữ liệu thay đổi từ server theo Monotonic Sequence cursor server_seq."""
    result = pull_changes(
        db=db,
        cursor=cursor,
        limit=limit,
        profile_id=profile_id,
    )
    meta = {
        "cursor": result["nextCursor"],
        "hasMore": result["hasMore"],
    }
    return api_success(result["items"], meta=meta)


@router.post("/batch")
def sync_batch_mutations(
    payload: SyncBatchRequest,
    x_device_id: Optional[str] = Header(None, alias="X-Device-Id"),
    x_user_id: Optional[str] = Header(None, alias="X-User-Id"),
    db: Session = Depends(get_db),
):
    """Xử lý mảng mutation gửi lên từ client theo cơ chế Idempotent + OCC."""
    device_id = payload.device_id or x_device_id or "unknown-device"
    actor_id = payload.actor_user_id or x_user_id or "unknown-user"

    results = apply_batch_mutations(
        db=db,
        mutations=payload.mutations,
        actor_user_id=actor_id,
        device_id=device_id,
    )
    return api_success(results)


@router.post("/push")
def sync_push_alias(
    payload: Dict[str, Any],
    db: Session = Depends(get_db),
):
    """Alias tương thích với đặc tả 9.1 /sync/push."""
    device_id = payload.get("deviceID") or payload.get("deviceId") or "default-device"
    raw_changes = payload.get("changes") or []

    mutations = []
    for chg in raw_changes:
        mutations.append({
            "mutationId": chg.get("changeID") or chg.get("changeId"),
            "entityType": f"inventory.{chg.get('tableName')}" if "." not in chg.get("tableName", "") else chg.get("tableName"),
            "entityId": chg.get("recordID") or chg.get("recordId"),
            "operation": "update",
            "patch": {chg.get("fieldName"): chg.get("newValue")},
        })

    results = apply_batch_mutations(
        db=db,
        mutations=mutations,
        actor_user_id="default-user",
        device_id=device_id,
    )

    applied_ids = [r["mutationId"] for r in results if r["status"] == "applied"]
    conflicts = [r for r in results if r["status"] == "conflict"]

    return api_success({
        "appliedChangeIDs": applied_ids,
        "conflicts": conflicts,
    })


@router.post("/conflicts/{conflict_id}/resolve")
def resolve_conflict_endpoint(
    conflict_id: str,
    payload: ResolveConflictRequest,
    db: Session = Depends(get_db),
):
    resolution = payload.resolution or payload.chosen_source or "client"
    patch = payload.client_patch or payload.resolved_payload

    resolved = resolve_conflict(
        db=db,
        conflict_id=conflict_id,
        resolution=resolution,
        resolved_by_user_id=payload.resolved_by_user_id or "default-user",
        client_patch=patch,
    )
    if not resolved:
        raise HTTPException(status_code=404, detail="Conflict record not found")

    return api_success({
        "conflictID": resolved.id,
        "resolution": resolved.resolution,
        "resolvedAt": resolved.resolved_at.isoformat() if resolved.resolved_at else None,
    })
