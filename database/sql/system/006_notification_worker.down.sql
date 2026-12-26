DROP FUNCTION inventory.record_personal_stock_movement(uuid, uuid, uuid, text, numeric, uuid, text, timestamptz);
DROP POLICY notification_test_enqueue ON notification.outbox;

DROP POLICY notification_worker_outbox ON notification.outbox;
DROP POLICY notification_worker_doses ON medication.dose_occurrences;
DROP POLICY notification_worker_read ON medication.schedule_times;
DROP POLICY notification_worker_read ON medication.schedule_rules;
DROP POLICY notification_worker_read ON sharing.profile_shares;
DROP POLICY notification_worker_read ON sharing.caregiver_grants;
DROP POLICY notification_worker_read ON sharing.family_members;
DROP POLICY notification_worker_read ON sharing.families;
DROP POLICY notification_worker_read ON health.profiles;
DROP POLICY notification_worker_devices ON identity.devices;
DROP POLICY notification_worker_read ON identity.users;

REVOKE UPDATE (payload, attempts, available_at, sent_at, last_error) ON notification.outbox FROM meditwin_notification_worker;
REVOKE UPDATE (status, snooze_count, last_snoozed_at, updated_at) ON medication.dose_occurrences FROM meditwin_notification_worker;
REVOKE UPDATE (push_token_hash, revoked_at, updated_at) ON identity.devices FROM meditwin_notification_worker;
REVOKE INSERT ON medication.dose_occurrences, notification.outbox FROM meditwin_notification_worker;
REVOKE SELECT ON identity.users, identity.devices, health.profiles,
    sharing.families, sharing.family_members, sharing.caregiver_grants, sharing.profile_shares,
    medication.schedule_rules, medication.schedule_times, medication.dose_occurrences,
    notification.outbox FROM meditwin_notification_worker;
REVOKE USAGE ON SCHEMA identity, sharing, health, medication, notification FROM meditwin_notification_worker;
