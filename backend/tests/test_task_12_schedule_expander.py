import pytest
import uuid
from datetime import datetime, date, time, timedelta
from zoneinfo import ZoneInfo
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base
from app.modules.medication.models import ScheduleRule, ScheduleTime, DoseOccurrence
from app.modules.medication.schedule_service import VIETNAM_TZ
from app.workers.schedule_expander import run_schedule_expander


@pytest.fixture
def db_session():
    engine = create_engine(
        "sqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)
    Session = sessionmaker(bind=engine)
    session = Session()
    yield session
    session.close()


def test_schedule_expander_initial_run(db_session):
    today = datetime.now(VIETNAM_TZ).date()
    prof_id = str(uuid.uuid4())
    rule_id = str(uuid.uuid4())

    rule = ScheduleRule(
        id=rule_id,
        profile_id=prof_id,
        drug_name_snapshot="Paracetamol 500mg",
        dose_amount=1.0,
        dose_unit="viên",
        start_date=today,
        end_date=today + timedelta(days=30),
        recurrence_type="daily",
        meal_relation="after",
        status="active",
    )
    db_session.add(rule)

    t1 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=rule_id, local_time=time(8, 0))
    t2 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=rule_id, local_time=time(20, 0))
    db_session.add_all([t1, t2])
    db_session.commit()

    # Chạy worker cho 7 ngày tới (tính từ today đến today+7: 8 ngày * 2 cữ = 16 cữ)
    created_count = run_schedule_expander(db_session, start_date=today, days=7)
    assert created_count == 16

    total_occ = db_session.query(DoseOccurrence).filter(DoseOccurrence.schedule_id == rule_id).count()
    assert total_occ == 16


def test_schedule_expander_idempotency(db_session):
    today = datetime.now(VIETNAM_TZ).date()
    prof_id = str(uuid.uuid4())
    rule_id = str(uuid.uuid4())

    rule = ScheduleRule(
        id=rule_id,
        profile_id=prof_id,
        drug_name_snapshot="Vitamin C 1000mg",
        dose_amount=1.0,
        dose_unit="viên",
        start_date=today,
        recurrence_type="daily",
        status="active",
    )
    db_session.add(rule)

    t1 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=rule_id, local_time=time(9, 0))
    db_session.add(t1)
    db_session.commit()

    # Lần 1: Tạo 8 cữ (today + 7 days)
    count1 = run_schedule_expander(db_session, start_date=today, days=7)
    assert count1 == 8

    # Lần 2: Chạy lại ngay lập tức -> 0 cữ mới được tạo
    count2 = run_schedule_expander(db_session, start_date=today, days=7)
    assert count2 == 0

    # Lần 3: Chạy lại lần nữa -> vẫn 0
    count3 = run_schedule_expander(db_session, start_date=today, days=7)
    assert count3 == 0

    total_occ = db_session.query(DoseOccurrence).filter(DoseOccurrence.schedule_id == rule_id).count()
    assert total_occ == 8


def test_schedule_expander_inactive_and_expired_rules(db_session):
    today = datetime.now(VIETNAM_TZ).date()
    prof_id = str(uuid.uuid4())

    # Rule 1: Bị vô hiệu hóa (status = "paused")
    inactive_rule = ScheduleRule(
        id=str(uuid.uuid4()),
        profile_id=prof_id,
        drug_name_snapshot="Thuốc ngủ",
        dose_amount=1.0,
        dose_unit="viên",
        start_date=today,
        recurrence_type="daily",
        status="paused",
    )
    t1 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=inactive_rule.id, local_time=time(8, 0))

    # Rule 2: Đã hết hạn trong quá khứ
    expired_rule = ScheduleRule(
        id=str(uuid.uuid4()),
        profile_id=prof_id,
        drug_name_snapshot="Kháng sinh 7 ngày",
        dose_amount=1.0,
        dose_unit="viên",
        start_date=today - timedelta(days=20),
        end_date=today - timedelta(days=5),
        recurrence_type="daily",
        status="active",
    )
    t2 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=expired_rule.id, local_time=time(12, 0))

    db_session.add_all([inactive_rule, t1, expired_rule, t2])
    db_session.commit()

    created_count = run_schedule_expander(db_session, start_date=today, days=7)
    assert created_count == 0

    total_occ = db_session.query(DoseOccurrence).count()
    assert total_occ == 0


def test_schedule_expander_rolling_forward(db_session):
    today = datetime.now(VIETNAM_TZ).date()
    prof_id = str(uuid.uuid4())
    rule_id = str(uuid.uuid4())

    rule = ScheduleRule(
        id=rule_id,
        profile_id=prof_id,
        drug_name_snapshot="Omega 3",
        dose_amount=1.0,
        dose_unit="viên",
        start_date=today,
        recurrence_type="daily",
        status="active",
    )
    db_session.add(rule)

    t1 = ScheduleTime(id=str(uuid.uuid4()), profile_id=prof_id, schedule_id=rule_id, local_time=time(10, 0))
    db_session.add(t1)
    db_session.commit()

    # Hôm nay chạy mở rộng 7 ngày (8 cữ)
    c1 = run_schedule_expander(db_session, start_date=today, days=7)
    assert c1 == 8

    # 3 ngày sau, chạy mở rộng 7 ngày tiếp theo (start_date = today + 3, days = 7)
    # Khoảng mới là today + 3 đến today + 10.
    # Trong đó today + 3 đến today + 7 đã có (5 ngày).
    # Các ngày mới là today + 8, today + 9, today + 10 (3 ngày mới = 3 cữ)
    future_date = today + timedelta(days=3)
    c2 = run_schedule_expander(db_session, start_date=future_date, days=7)
    assert c2 == 3

    total_occ = db_session.query(DoseOccurrence).filter(DoseOccurrence.schedule_id == rule_id).count()
    assert total_occ == 11
