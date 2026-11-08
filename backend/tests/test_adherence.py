from datetime import date, datetime, time, timedelta, timezone
from types import SimpleNamespace
from uuid import uuid4
from zoneinfo import ZoneInfo

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from app.main import app
from app.modules.health.models import Profile
from app.modules.identity.firebase_auth import authenticated_user
from app.modules.medication.adherence import adherence_summary
from app.modules.medication.models import DoseOccurrence, IntakeEvent, ScheduleRule

NOW = datetime(2026, 11, 3, 5, tzinfo=timezone.utc)  # noon in Vietnam


@pytest.fixture
def context():
    engine = create_engine('sqlite://', connect_args={'check_same_thread': False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine)
    user, profile, rule = [str(uuid4()) for _ in range(3)]
    with factory() as db:
        db.add(Profile(id=profile, owner_user_id=user, display_name='QA'))
        db.add(ScheduleRule(id=rule, profile_id=profile, drug_name_snapshot='QA', dose_amount=1,
            dose_unit='pill', recurrence_type='daily', start_date=date(2026, 10, 1)))
        db.commit()
    def database():
        with factory() as db:
            yield db
    app.dependency_overrides[get_db] = database
    app.dependency_overrides[authenticated_user] = lambda: SimpleNamespace(id=user)
    yield SimpleNamespace(factory=factory, profile=profile, rule=rule, user=user, client=TestClient(app))
    app.dependency_overrides.clear()
    engine.dispose()


def dose(ctx, day, *, taken=True, hour=1, status=None, event_type=None, deleted=False):
    due = NOW.replace(hour=hour) + timedelta(days=day)
    oid = str(uuid4())
    with ctx.factory() as db:
        db.add(DoseOccurrence(id=oid, profile_id=ctx.profile, schedule_id=ctx.rule,
            scheduled_for=due, status=status or ('taken' if taken else 'scheduled'),
            deleted_at=NOW if deleted else None))
        if taken or event_type:
            db.add(IntakeEvent(id=str(uuid4()), profile_id=ctx.profile, occurrence_id=oid,
                event_type=event_type or 'taken', actual_at=due,
                recorded_by_user_id=ctx.user, mutation_id=str(uuid4()), created_at=due))
        db.commit()
    return oid


def summary(ctx):
    with ctx.factory() as db:
        return adherence_summary(db, ctx.profile, now=NOW)


def test_empty_has_zero_streak_and_no_fabricated_adherence(context):
    result = summary(context)
    assert (result['currentStreak'], result['longestStreak']) == (0, 0)
    assert len(result['days']) == 30
    assert all(day['adherenceRate'] is None for day in result['days'])


def test_full_days_count_once_and_future_doses_do_not_lower_rate(context):
    dose(context, -2)
    dose(context, -1)
    dose(context, 0)
    dose(context, 0, taken=False, hour=13)
    result = summary(context)
    assert result['currentStreak'] == 2
    assert result['days'][-1] == {'date': '2026-11-03', 'scheduledCount': 2,
        'dueCount': 1, 'takenCount': 1, 'missedCount': 0, 'completed': False, 'adherenceRate': 1.0}


def test_missed_past_day_breaks_chain_and_today_can_restart(context):
    dose(context, -3)
    dose(context, -2)
    dose(context, -1, taken=False)
    dose(context, 0, event_type='taken_late')
    result = summary(context)
    assert (result['currentStreak'], result['longestStreak']) == (1, 2)


def test_rest_days_are_neutral_cancelled_deleted_and_future_excluded(context):
    dose(context, -4)
    dose(context, -3, taken=False, status='cancelled')
    dose(context, -2, taken=False, deleted=True)
    dose(context, 0)
    dose(context, 1)
    assert summary(context)['currentStreak'] == 2


def test_status_alone_cannot_earn_credit_and_duplicate_events_count_once(context):
    oid = dose(context, 0)
    with context.factory() as db:
        db.add(IntakeEvent(id=str(uuid4()), profile_id=context.profile, occurrence_id=oid,
            event_type='taken', actual_at=NOW - timedelta(hours=1),
            recorded_by_user_id=context.user, mutation_id=str(uuid4()), created_at=NOW))
        db.commit()
    assert summary(context)['days'][-1]['takenCount'] == 1
    dose(context, 0, taken=False, status='taken')
    assert summary(context)['currentStreak'] == 0


def test_void_and_skipped_latest_events_override_prior_credit(context):
    dose(context, -1)
    oid = dose(context, 0)
    with context.factory() as db:
        db.add(IntakeEvent(id=str(uuid4()), profile_id=context.profile, occurrence_id=oid,
            event_type='void', recorded_by_user_id=context.user,
            mutation_id=str(uuid4()), created_at=NOW))
        db.commit()
    assert summary(context)['currentStreak'] == 1  # Today is still open.
    dose(context, 0, taken=False, event_type='skipped')
    result = summary(context)
    assert result['currentStreak'] == 0
    assert result['hasMissedDoseToday'] is True


def test_timezone_midnight_and_historical_archived_rule(context):
    # 18:00 UTC Nov 2 belongs to Nov 3 in Vietnam, independent of server timezone.
    dose(context, -1, hour=18)
    with context.factory() as db:
        db.get(ScheduleRule, context.rule).deleted_at = NOW
        db.commit()
    result = summary(context)
    assert result['days'][-1]['takenCount'] == 1
    assert result['currentStreak'] == 1


def test_http_owned_profile_invalid_zone_and_cross_account(context):
    response = context.client.get('/api/v1/medications/adherence', params={'profileID': context.profile})
    assert response.status_code == 200, response.text
    assert response.json()['data']['currentStreak'] == 0
    for route in ('adherence', 'today'):
        assert context.client.get(f'/api/v1/medications/{route}',
            params={'profileID': str(uuid4())}).status_code == 403
        assert context.client.get(f'/api/v1/medications/{route}',
            params={'profileID': context.profile, 'timezone': 'invalid/zone'}).status_code == 422


def test_http_requires_real_authentication(context):
    del app.dependency_overrides[authenticated_user]
    assert context.client.get('/api/v1/medications/adherence',
        params={'profileID': context.profile}).status_code == 401


def test_web_schedule_intake_persists_and_replay_does_not_double_count(context):
    local = datetime.now(ZoneInfo('Asia/Ho_Chi_Minh'))
    rule, slot, device = [str(uuid4()) for _ in range(3)]
    def mutation(kind, entity_id, patch):
        return {'mutationId': str(uuid4()), 'entityType': kind, 'entityId': entity_id,
            'operation': 'insert', 'baseVersion': 0, 'patch': {'profile_id': context.profile, **patch}}
    response = context.client.post('/api/v1/sync/batch', json={'deviceId': device, 'mutations': [
        mutation('medication.schedule_rules', rule, {'drug_name_snapshot': 'QA medicine',
            'dose_amount': 1, 'dose_unit': 'pill', 'recurrence_type': 'daily',
            'start_date': local.date().isoformat(), 'timezone': 'Asia/Ho_Chi_Minh'}),
        mutation('medication.schedule_times', slot, {'schedule_id': rule,
            'local_time': local.strftime('%H:%M')}),
    ]})
    assert response.status_code == 200, response.text
    assert all(r['status'] == 'applied' for r in response.json()['data'])
    today = context.client.get('/api/v1/medications/today', params={'profileID': context.profile})
    assert today.status_code == 200, today.text
    occurrence = today.json()['data'][0]
    assert occurrence['isTaken'] is False
    command = mutation('medication.record_intake', occurrence['id'],
        {'occurrence_id': occurrence['id'], 'action': 'taken'})
    payload = {'deviceId': device, 'mutations': [command]}
    for _ in range(2):
        intake = context.client.post('/api/v1/sync/batch', json=payload)
        assert intake.status_code == 200, intake.text
        assert intake.json()['data'][0]['status'] == 'applied', intake.text
    result = context.client.get('/api/v1/medications/adherence',
        params={'profileID': context.profile}).json()['data']
    assert result['currentStreak'] == 1
    assert result['days'][-1]['takenCount'] == 1
    assert context.client.get('/api/v1/medications/today',
        params={'profileID': context.profile}).json()['data'][0]['isTaken'] is True
