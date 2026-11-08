"""Run with: python -m app.workers.run_notifications [--once]."""
import argparse
import logging
import time

from app.core.session_context import system_session_scope, set_transaction_context
from app.workers.schedule_expander import run_schedule_expander
from app.workers.scheduler_jobs import finalize_daily_missed_doses, scan_caregiver_alerts, scan_due_dependent_reminders, scan_secondary_reminders
from app.workers.outbox_consumer import process_outbox_batch
from app.core.session_context import worker_session_factory
from sqlalchemy import text
from app.core.config import settings


def tick():
    # A separate connection holds a session advisory lock across job commits.
    # Competing schedulers skip the tick; a crash releases the PostgreSQL lock.
    factory = worker_session_factory()
    with factory() as lock_session, lock_session.get_bind().connect() as leader:
        if leader.dialect.name == 'postgresql':
            if not leader.scalar(text('SELECT pg_try_advisory_lock(7142652601)')):
                return
        try:
            _run_jobs()
        finally:
            if leader.dialect.name == 'postgresql':
                leader.execute(text('SELECT pg_advisory_unlock(7142652601)'))


def _run_jobs():
    # Each job owns commits. Create a fresh worker transaction so RLS context is
    # re-established after every commit rather than leaking a pooled DB role.
    for job in [run_schedule_expander, finalize_daily_missed_doses,
                scan_due_dependent_reminders, scan_secondary_reminders,
                scan_caregiver_alerts, process_outbox_batch]:
        with system_session_scope(role='worker') as db:
            job(db)
    logging.info('Notification worker tick complete')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--once', action='store_true')
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO)
    if settings.APP_ENV in {'production', 'staging'}:
        from app.core.fcm import fcm_client
        if settings.SERVICE_ROLE != 'worker' or not fcm_client._initialized:
            raise RuntimeError('Worker role and valid FCM credentials are required')
    while True:
        try:
            tick()
        except Exception as exc:
            logging.error('Notification worker failed error_type=%s; will retry next tick', type(exc).__name__)
            if args.once:
                raise SystemExit('Worker tick failed; see sanitized logs') from None
        if args.once: break
        time.sleep(15)


if __name__ == '__main__':
    main()
