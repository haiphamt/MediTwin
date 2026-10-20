"""Run with: python -m app.workers.run_notifications [--once]."""
import argparse
import logging
import time

from app.core.session_context import system_session_scope, set_transaction_context
from app.workers.schedule_expander import run_schedule_expander
from app.workers.scheduler_jobs import finalize_daily_missed_doses, scan_caregiver_alerts, scan_due_dependent_reminders, scan_secondary_reminders
from app.workers.outbox_consumer import process_outbox_batch


def tick():
    # Each job owns commits. Create a fresh worker transaction so RLS context is
    # re-established after every commit rather than leaking a pooled DB role.
    for job in [run_schedule_expander, finalize_daily_missed_doses,
                scan_due_dependent_reminders, scan_secondary_reminders,
                scan_caregiver_alerts, process_outbox_batch]:
        with system_session_scope(role='worker') as db:
            job(db)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--once', action='store_true')
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO)
    while True:
        try:
            tick()
        except Exception:
            logging.exception('Notification worker failed; will retry next tick')
            if args.once: raise
        if args.once: break
        time.sleep(15)


if __name__ == '__main__':
    main()
