import uuid
from datetime import datetime, date, timedelta
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.modules.identity.models import User
from app.modules.health.models import Profile
from app.modules.medication.models import ScheduleRule, DoseOccurrence
from app.modules.sharing.models import CaregiverGrant
from app.modules.notification.models import NotificationOutbox
from app.workers.scheduler_jobs import (
    scan_secondary_reminders,
    finalize_daily_missed_doses,
    scan_caregiver_alerts,
    _MEMORY_COOLDOWNS,
)

@pytest.fixture
def db_session():
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(bind=engine)
    Session = sessionmaker(bind=engine)
    session = Session()

    # Clear memory cooldowns between tests
    _MEMORY_COOLDOWNS.clear()

    yield session
    session.close()

def test_job1_secondary_reminders_max_3_attempts(db_session, monkeypatch):
    # Setup test user and profile
    user_id = str(uuid.uuid4())
    prof_id = str(uuid.uuid4())
    user = User(id=user_id, email="patient1@example.com", display_name="Patient One")
    prof = Profile(id=prof_id, owner_user_id=user_id, display_name="Test Patient")
    db_session.add_all([user, prof])
    caregiver = User(id=str(uuid.uuid4()), email="retry-cg@example.com", display_name="Caregiver")
    db_session.add(caregiver)
    db_session.add(CaregiverGrant(profile_id=prof_id, caregiver_user_id=caregiver.id, granted_by_user_id=user_id))
    monkeypatch.setattr("app.workers.scheduler_jobs.runtime_store.reminders_enabled", lambda *args: True)

    # Schedule rule
    rule_id = str(uuid.uuid4())
    rule = ScheduleRule(
        id=rule_id,
        profile_id=prof_id,
        drug_name_snapshot="Paracetamol 500mg",
        dose_amount=1.0,
        dose_unit="vien",
        recurrence_type="daily",
        start_date=date.today(),
    )
    db_session.add(rule)

    now = datetime(2026, 10, 14, 3, 0)
    # Dose scheduled 25 mins ago (overdue > 20m)
    occ_id = str(uuid.uuid4())
    occ = DoseOccurrence(
        id=occ_id,
        profile_id=prof_id,
        schedule_id=rule_id,
        scheduled_for=now - timedelta(minutes=25),
        status="scheduled",
        snooze_count=0,
    )
    db_session.add(occ)
    db_session.commit()

    # 1st run -> sends attempt 1
    count1 = scan_secondary_reminders(db_session, now_dt=now)
    assert count1 == 1
    db_session.refresh(occ)
    assert occ.snooze_count == 1

    outbox1 = db_session.query(NotificationOutbox).filter(NotificationOutbox.profile_id == prof_id).all()
    assert len(outbox1) == 1
    assert "Lần 1" in outbox1[0].payload["title"]

    # 2nd run
    assert scan_secondary_reminders(db_session, now_dt=now) == 0
    count2 = scan_secondary_reminders(db_session, now_dt=now + timedelta(minutes=20))
    assert count2 == 1
    db_session.refresh(occ)
    assert occ.snooze_count == 2

    # 3rd run
    count3 = scan_secondary_reminders(db_session, now_dt=now + timedelta(minutes=40))
    assert count3 == 1
    db_session.refresh(occ)
    assert occ.snooze_count == 3

    # 4th run -> exceeds max attempts (3), should NOT send
    count4 = scan_secondary_reminders(db_session, now_dt=now + timedelta(minutes=60))
    assert count4 == 0
    db_session.refresh(occ)
    assert occ.snooze_count == 3

def test_job2_finalize_daily_missed_doses(db_session):
    prof_id = str(uuid.uuid4())
    rule_id = str(uuid.uuid4())
    now = datetime.utcnow()

    # Create 2 scheduled doses today and 1 already taken
    occ1 = DoseOccurrence(
        id=str(uuid.uuid4()),
        profile_id=prof_id,
        schedule_id=rule_id,
        scheduled_for=now - timedelta(hours=2),
        status="scheduled",
    )
    occ2 = DoseOccurrence(
        id=str(uuid.uuid4()),
        profile_id=prof_id,
        schedule_id=rule_id,
        scheduled_for=now - timedelta(hours=5),
        status="scheduled",
    )
    occ3 = DoseOccurrence(
        id=str(uuid.uuid4()),
        profile_id=prof_id,
        schedule_id=rule_id,
        scheduled_for=now - timedelta(hours=8),
        status="taken",
    )
    db_session.add_all([occ1, occ2, occ3])
    db_session.commit()

    # Finalize
    count = finalize_daily_missed_doses(db_session, target_date=now.date())
    assert count == 2

    db_session.refresh(occ1)
    db_session.refresh(occ2)
    db_session.refresh(occ3)

    assert occ1.status == "missed"
    assert occ2.status == "missed"
    assert occ3.status == "taken"

def test_job3_caregiver_alerts_and_cooldown(db_session):
    caregiver_user_id = str(uuid.uuid4())
    patient_user_id = str(uuid.uuid4())
    patient_prof_id = str(uuid.uuid4())

    cg_user = User(id=caregiver_user_id, email="caregiver@example.com", display_name="Caregiver User")
    pt_user = User(id=patient_user_id, email="patient@example.com", display_name="Patient User")
    pt_prof = Profile(id=patient_prof_id, owner_user_id=patient_user_id, display_name="Grandpa Joe")
    db_session.add_all([cg_user, pt_user, pt_prof])

    # Caregiver grant with can_manage=True
    grant = CaregiverGrant(
        profile_id=patient_prof_id,
        caregiver_user_id=caregiver_user_id,
        granted_by_user_id=patient_user_id,
        can_manage=True,
    )
    db_session.add(grant)

    # 2 consecutive missed doses
    now = datetime.utcnow()
    occ_missed_1 = DoseOccurrence(
        id=str(uuid.uuid4()),
        profile_id=patient_prof_id,
        schedule_id=str(uuid.uuid4()),
        scheduled_for=now - timedelta(hours=1),
        status="missed",
    )
    occ_missed_2 = DoseOccurrence(
        id=str(uuid.uuid4()),
        profile_id=patient_prof_id,
        schedule_id=str(uuid.uuid4()),
        scheduled_for=now - timedelta(hours=5),
        status="missed",
    )
    db_session.add_all([occ_missed_1, occ_missed_2])
    db_session.commit()

    # Run caregiver alert scan -> should alert caregiver
    alerts_sent = scan_caregiver_alerts(db_session)
    assert alerts_sent == 1

    outbox = db_session.query(NotificationOutbox).filter(
        NotificationOutbox.recipient_user_id == caregiver_user_id
    ).all()
    assert len(outbox) == 1
    assert "CẢNH BÁO KHẨN CẤP" in outbox[0].payload["title"]
    assert "Grandpa Joe" in outbox[0].payload["body"]

    # Second scan immediately -> cooldown is active, should NOT send again
    alerts_second = scan_caregiver_alerts(db_session)
    assert alerts_second == 0
