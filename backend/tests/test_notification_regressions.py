from datetime import datetime, timedelta, timezone, date
from unittest.mock import patch
from uuid import uuid4

import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.database import Base
from app.core.fcm import FCMClient, fcm_client
from app.modules.health.models import Profile
from app.modules.identity.models import User, Device
from app.modules.medication.models import DoseOccurrence, ScheduleRule
from app.modules.sharing.models import CaregiverGrant, ProfileShare, Family, FamilyMember
from app.modules.notification.models import NotificationOutbox
from app.modules.notification.policy import caregiver_recipients
from app.workers.outbox_consumer import enqueue_notification, process_outbox_batch
from app.workers.scheduler_jobs import scan_caregiver_alerts, scan_due_dependent_reminders, finalize_daily_missed_doses


@pytest.fixture
def fixture():
    engine = create_engine('sqlite:///:memory:')
    Base.metadata.create_all(engine)
    db = sessionmaker(bind=engine)()
    patient = User(id=str(uuid4()), email='patient@example.test', display_name='QA patient')
    first = User(id=str(uuid4()), email='cg1@example.test', display_name='QA caregiver')
    second = User(id=str(uuid4()), email='cg2@example.test', display_name='QA caregiver')
    profile = Profile(id=str(uuid4()), owner_user_id=patient.id, display_name='QA patient')
    rule = ScheduleRule(id=str(uuid4()), profile_id=profile.id, drug_name_snapshot='QA medicine',
                        dose_amount=1, dose_unit='viên', recurrence_type='daily', start_date=date(2026, 10, 1))
    db.add_all([patient, first, second, profile, rule])
    db.add_all([CaregiverGrant(profile_id=profile.id, caregiver_user_id=u.id, granted_by_user_id=patient.id) for u in [first, second]])
    db.commit()
    with patch('app.workers.outbox_consumer.runtime_store.resolve_token', side_effect=lambda digest: f'token:{digest}'):
        yield db, patient, first, second, profile, rule
    db.close()
    engine.dispose()


def add_dose(db, profile, rule, when, status='missed'):
    dose = DoseOccurrence(id=str(uuid4()), profile_id=profile.id, schedule_id=rule.id, scheduled_for=when, status=status)
    db.add(dose)
    db.commit()
    return dose


def test_missing_firebase_never_reports_success():
    client = FCMClient(credentials_path='nonexistent-firebase-qa.json')
    with pytest.raises(RuntimeError, match='not configured'):
        client.send_push_notification(['token'], 'QA', 'QA')


def test_fcm_data_only_preserves_recipient_guard():
    # Android must call the app's recipient guard before showing any message.
    # Even android.notification (without a top-level notification) bypasses it.
    from types import SimpleNamespace
    client = FCMClient(credentials_path='nonexistent-firebase-qa.json')
    client._initialized = True
    client._app = object()
    response = SimpleNamespace(success_count=1, failure_count=0, responses=[])
    with patch('firebase_admin.messaging.send_each_for_multicast', return_value=response) as send:
        client.send_push_notification(['qa-token'], 'QA title', 'QA body', {'recipientUserId': 'qa-user'})
    message = send.call_args.args[0]
    assert message.notification is None
    assert message.android.notification is None
    assert message.android.priority == 'high'
    assert message.data == {'title': 'QA title', 'body': 'QA body', 'recipientUserId': 'qa-user'}


def test_duplicate_installation_token_receives_once(fixture):
    db, patient, *_ = fixture
    for _ in range(2):
        db.add(Device(id=str(uuid4()), user_id=patient.id, platform='android', push_token_hash='same-installation'))
    item = enqueue_notification(db, patient.id, 'test', 'deduplicated-installation', {'title': 'QA'})
    db.commit()
    with patch.object(fcm_client, 'send_push_notification', return_value={'success_count': 1, 'failure_count': 0}) as send:
        assert process_outbox_batch(db) == 1
        assert send.call_count == 1
    assert item.sent_at is not None


def test_no_device_keeps_outbox_pending(fixture):
    db, patient, *_ = fixture
    item = enqueue_notification(db, patient.id, 'test', 'no-device', {'title': 'QA'})
    db.commit()
    assert process_outbox_batch(db) == 0
    assert item.sent_at is None and item.attempts == 1


def test_fcm_failure_result_is_not_marked_sent(fixture):
    db, patient, *_ = fixture
    db.add(Device(id=str(uuid4()), user_id=patient.id, platform='android', push_token_hash='hash'))
    item = enqueue_notification(db, patient.id, 'test', 'fcm-fail', {'title': 'QA'})
    db.commit()
    with patch.object(fcm_client, 'send_push_notification', return_value={'success_count': 0, 'failure_count': 1}):
        assert process_outbox_batch(db) == 0
    assert item.sent_at is None and 'rejected' in item.last_error


def test_partial_delivery_retries_only_failed_device(fixture):
    db, patient, *_ = fixture
    for digest in ['one', 'two']:
        db.add(Device(id=str(uuid4()), user_id=patient.id, platform='android', push_token_hash=digest))
    item = enqueue_notification(db, patient.id, 'test', 'partial', {'title': 'QA'})
    db.commit()
    with patch.object(fcm_client, 'send_push_notification', side_effect=[{'success_count': 1, 'failure_count': 0}, RuntimeError('network')]):
        assert process_outbox_batch(db) == 0
    assert len(item.payload['deliveredDeviceIds']) == 1
    item.available_at = datetime.now(timezone.utc) - timedelta(seconds=1)
    db.commit()
    with patch.object(fcm_client, 'send_push_notification', return_value={'success_count': 1, 'failure_count': 0}) as send:
        assert process_outbox_batch(db) == 1
        assert send.call_count == 1


def test_all_caregivers_receive_even_when_future_doses_exist(fixture):
    db, _, first, second, profile, rule = fixture
    now = datetime(2026, 10, 14, 8, tzinfo=timezone.utc)
    add_dose(db, profile, rule, now - timedelta(hours=5))
    add_dose(db, profile, rule, now - timedelta(hours=1))
    add_dose(db, profile, rule, now + timedelta(days=1), 'scheduled')
    assert scan_caregiver_alerts(db, now_dt=now) == 2
    items = db.query(NotificationOutbox).all()
    assert {i.recipient_user_id for i in items} == {first.id, second.id}
    assert len({i.deduplication_key for i in items}) == 2
    assert scan_caregiver_alerts(db, now_dt=now + timedelta(hours=1)) == 0
    # Persistent database cooldown still works after process restart.
    from app.workers.scheduler_jobs import _MEMORY_COOLDOWNS
    _MEMORY_COOLDOWNS.clear()
    assert scan_caregiver_alerts(db, now_dt=now + timedelta(hours=2)) == 0


def test_expired_share_and_revoked_grant_do_not_receive(fixture):
    db, patient, first, second, profile, _ = fixture
    for grant in db.query(CaregiverGrant).all(): grant.revoked_at = datetime.now(timezone.utc)
    db.add(ProfileShare(profile_id=profile.id, grantee_user_id=first.id,
        can_manage=True, can_view=True, created_by_user_id=patient.id,
        expires_at=datetime.now(timezone.utc) - timedelta(seconds=1)))
    db.commit()
    assert caregiver_recipients(db, profile.id) == set()


def test_family_manager_receives_but_ordinary_member_does_not(fixture):
    db, patient, first, second, profile, _ = fixture
    for grant in db.query(CaregiverGrant).all(): grant.revoked_at = datetime.now(timezone.utc)
    family = Family(id=str(uuid4()), name='QA family', created_by_user_id=patient.id)
    db.add(family)
    db.add_all([FamilyMember(family_id=family.id, user_id=first.id, member_role='manager'),
                FamilyMember(family_id=family.id, user_id=second.id, member_role='member')])
    profile.family_id = family.id
    db.commit()
    assert caregiver_recipients(db, profile.id) == {first.id}


def test_queued_alert_cancelled_after_access_revoked(fixture):
    db, _, first, _, profile, _ = fixture
    item = enqueue_notification(db, first.id, 'caregiver_alert', 'revoked', {'title': 'QA'}, profile_id=profile.id)
    db.add(Device(id=str(uuid4()), user_id=first.id, platform='android', push_token_hash='hash'))
    db.query(CaregiverGrant).filter(CaregiverGrant.caregiver_user_id == first.id).first().revoked_at = datetime.now(timezone.utc)
    db.commit()
    with patch.object(fcm_client, 'send_push_notification') as send:
        assert process_outbox_batch(db) == 0
        send.assert_not_called()
    assert item.sent_at is None and item.attempts == 5


def test_same_time_two_medicines_is_one_slot_not_two(fixture):
    db, _, _, _, profile, rule = fixture
    now = datetime.now(timezone.utc)
    add_dose(db, profile, rule, now - timedelta(hours=1))
    other = ScheduleRule(id=str(uuid4()), profile_id=profile.id, drug_name_snapshot='Other QA medicine',
                        dose_amount=1, dose_unit='viên', recurrence_type='daily', start_date=date.today())
    db.add(other); db.commit()
    add_dose(db, profile, other, now - timedelta(hours=1))
    assert scan_caregiver_alerts(db, now_dt=now) == 0


def test_dependent_reminders_default_off_and_emergency_independent(fixture):
    db, _, first, _, profile, rule = fixture
    now = datetime(2026, 10, 14, 8, tzinfo=timezone.utc)
    add_dose(db, profile, rule, now, 'scheduled')
    with patch('app.workers.scheduler_jobs.runtime_store.reminders_enabled', return_value=False):
        assert scan_due_dependent_reminders(db, now_dt=now) == 0
    with patch('app.workers.scheduler_jobs.runtime_store.reminders_enabled', side_effect=lambda u, p: u == first.id):
        assert scan_due_dependent_reminders(db, now_dt=now) == 1
        assert scan_due_dependent_reminders(db, now_dt=now) == 0


def test_day_close_uses_schedule_timezone(fixture):
    db, _, _, _, profile, rule = fixture
    rule.timezone = 'Asia/Ho_Chi_Minh'
    db.commit()
    dose = add_dose(db, profile, rule, datetime(2026, 10, 14, 15, tzinfo=timezone.utc), 'scheduled')
    assert finalize_daily_missed_doses(db, now_dt=datetime(2026, 10, 14, 16, 58, tzinfo=timezone.utc)) == 0
    assert finalize_daily_missed_doses(db, now_dt=datetime(2026, 10, 14, 16, 59, tzinfo=timezone.utc)) == 1
    assert dose.status == 'missed'


def test_new_pending_dose_does_not_hide_previous_missed_pair(fixture):
    db, _, _, _, profile, rule = fixture
    now = datetime(2026, 10, 14, 8, tzinfo=timezone.utc)
    add_dose(db, profile, rule, now - timedelta(days=2))
    add_dose(db, profile, rule, now - timedelta(days=1))
    add_dose(db, profile, rule, now - timedelta(minutes=5), 'scheduled')
    assert scan_caregiver_alerts(db, now_dt=now) == 2


def test_obsolete_fcm_installation_is_revoked(fixture):
    db, patient, *_ = fixture
    stale = Device(id=str(uuid4()), user_id=patient.id, platform='android', push_token_hash='stale')
    active = Device(id=str(uuid4()), user_id=patient.id, platform='android', push_token_hash='active')
    db.add_all([stale, active])
    item = enqueue_notification(db, patient.id, 'test', 'stale-token', {'title': 'QA'})
    db.commit()
    with patch.object(fcm_client, 'send_push_notification', side_effect=[
        {'success_count': 0, 'failure_count': 1, 'invalid_token_indices': [0]},
        {'success_count': 1, 'failure_count': 0}]):
        assert process_outbox_batch(db) == 1
    assert stale.revoked_at and stale.push_token_hash is None
    assert item.sent_at and active.revoked_at is None
