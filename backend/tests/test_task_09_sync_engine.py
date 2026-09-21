import uuid
from datetime import datetime
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.modules.identity.models import User, Device
from app.modules.inventory.models import Cabinet
from app.modules.sync.models import ChangeFeed, ClientMutation, Conflict
from app.modules.sync.service import pull_changes, apply_batch_mutations, resolve_conflict

@pytest.fixture
def db_session():
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(bind=engine)
    Session = sessionmaker(bind=engine)
    session = Session()
    yield session
    session.close()

def test_pull_changes_monotonic_cursor(db_session):
    profile_id = str(uuid.uuid4())
    # Add 3 change feed items
    f1 = ChangeFeed(
        server_seq=1,
        profile_id=profile_id,
        entity_type="inventory.cabinets",
        entity_id=str(uuid.uuid4()),
        operation="insert",
        row_version=1,
        payload={"name": "Cabinet 1"},
    )
    f2 = ChangeFeed(
        server_seq=2,
        profile_id=profile_id,
        entity_type="inventory.cabinets",
        entity_id=str(uuid.uuid4()),
        operation="update",
        row_version=2,
        payload={"name": "Cabinet 1 Updated"},
    )
    f3 = ChangeFeed(
        server_seq=3,
        profile_id=profile_id,
        entity_type="inventory.cabinets",
        entity_id=str(uuid.uuid4()),
        operation="delete",
        row_version=3,
        payload={},
    )
    db_session.add_all([f1, f2, f3])
    db_session.commit()

    # Pull with cursor=0, limit=2
    res1 = pull_changes(db_session, cursor=0, limit=2)
    assert len(res1["items"]) == 2
    assert res1["items"][0]["serverSeq"] == 1
    assert res1["items"][1]["serverSeq"] == 2
    assert res1["nextCursor"] == 2
    assert res1["hasMore"] is True

    # Pull with cursor=2, limit=2
    res2 = pull_changes(db_session, cursor=2, limit=2)
    assert len(res2["items"]) == 1
    assert res2["items"][0]["serverSeq"] == 3
    assert res2["nextCursor"] == 3
    assert res2["hasMore"] is False

    # Pull with cursor=3
    res3 = pull_changes(db_session, cursor=3, limit=2)
    assert len(res3["items"]) == 0
    assert res3["nextCursor"] == 3
    assert res3["hasMore"] is False

def test_apply_batch_mutations_idempotency(db_session):
    user_id = str(uuid.uuid4())
    device_id = str(uuid.uuid4())
    cab_id = str(uuid.uuid4())
    mut_id = "mut-client-001"

    mutation = {
        "mutationId": mut_id,
        "entityType": "inventory.cabinets",
        "entityId": cab_id,
        "operation": "insert",
        "patch": {
            "name": "Living Room Cabinet",
            "cabinet_type": "personal",
        },
    }

    # 1st send
    res1 = apply_batch_mutations(
        db=db_session,
        mutations=[mutation],
        actor_user_id=user_id,
        device_id=device_id,
    )
    assert len(res1) == 1
    assert res1[0]["status"] == "applied"
    assert res1[0]["resultVersion"] == 1

    cab = db_session.query(Cabinet).filter(Cabinet.id == cab_id).first()
    assert cab is not None
    assert cab.name == "Living Room Cabinet"

    # 2nd send with exact same mutationId & deviceId (Idempotent replay)
    res2 = apply_batch_mutations(
        db=db_session,
        mutations=[mutation],
        actor_user_id=user_id,
        device_id=device_id,
    )
    assert len(res2) == 1
    assert res2[0]["status"] == "applied"
    assert res2[0]["resultVersion"] == 1

    # Ensure only 1 cabinet in DB
    all_cabs = db_session.query(Cabinet).all()
    assert len(all_cabs) == 1

def test_apply_batch_mutations_occ_conflict_and_resolve(db_session):
    user_id = str(uuid.uuid4())
    device_id = str(uuid.uuid4())
    cab_id = str(uuid.uuid4())

    # Create initial cabinet with row_version = 1
    cab = Cabinet(id=cab_id, name="Initial Name", cabinet_type="personal", row_version=1)
    db_session.add(cab)
    db_session.commit()

    # Mutation 1: Update with correct base_version = 1 -> should succeed
    mut1 = {
        "mutationId": "mut-002",
        "entityType": "inventory.cabinets",
        "entityId": cab_id,
        "operation": "update",
        "baseVersion": 1,
        "patch": {"name": "First Update"},
    }
    res1 = apply_batch_mutations(
        db=db_session,
        mutations=[mut1],
        actor_user_id=user_id,
        device_id=device_id,
    )
    assert res1[0]["status"] == "applied"
    assert res1[0]["resultVersion"] == 2

    db_session.refresh(cab)
    assert cab.name == "First Update"
    assert cab.row_version == 2

    # Mutation 2: Another client/device updates with STALE base_version = 1 -> OCC Conflict!
    device_2 = str(uuid.uuid4())
    mut2 = {
        "mutationId": "mut-003",
        "entityType": "inventory.cabinets",
        "entityId": cab_id,
        "operation": "update",
        "baseVersion": 1,  # Stale! Server is at version 2
        "patch": {"name": "Conflicting Update from Offline Device"},
    }
    res2 = apply_batch_mutations(
        db=db_session,
        mutations=[mut2],
        actor_user_id=user_id,
        device_id=device_2,
    )
    assert res2[0]["status"] == "conflict"
    assert res2[0]["errorCode"] == "OCC_VERSION_MISMATCH"
    conflict_id = res2[0]["conflictId"]
    assert conflict_id is not None

    # Cabinet name should NOT be overwritten
    db_session.refresh(cab)
    assert cab.name == "First Update"
    assert cab.row_version == 2

    # Verify conflict record
    conflict = db_session.query(Conflict).filter(Conflict.id == conflict_id).first()
    assert conflict is not None
    assert conflict.base_version == 1
    assert conflict.server_version == 2
    assert conflict.resolution is None

    # Resolve conflict: Client wins
    resolved = resolve_conflict(
        db=db_session,
        conflict_id=conflict_id,
        resolution="client",
        resolved_by_user_id=user_id,
    )
    assert resolved is not None
    assert resolved.resolution == "client"

    db_session.refresh(cab)
    assert cab.name == "Conflicting Update from Offline Device"
    assert cab.row_version == 3
