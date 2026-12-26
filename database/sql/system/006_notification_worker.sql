DO $roles$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_notification_worker') THEN
        CREATE ROLE meditwin_notification_worker NOLOGIN;
    END IF;
END
$roles$;

GRANT USAGE ON SCHEMA identity, sharing, health, medication, notification TO meditwin_notification_worker;
GRANT SELECT ON identity.users, identity.devices, health.profiles,
    sharing.families, sharing.family_members, sharing.caregiver_grants, sharing.profile_shares,
    medication.schedule_rules, medication.schedule_times, medication.dose_occurrences,
    notification.outbox TO meditwin_notification_worker;
GRANT INSERT ON medication.dose_occurrences, notification.outbox TO meditwin_notification_worker;
GRANT UPDATE (push_token_hash, revoked_at, updated_at) ON identity.devices TO meditwin_notification_worker;
GRANT UPDATE (status, snooze_count, last_snoozed_at, updated_at) ON medication.dose_occurrences TO meditwin_notification_worker;
GRANT UPDATE (payload, attempts, available_at, sent_at, last_error) ON notification.outbox TO meditwin_notification_worker;

CREATE POLICY notification_worker_read ON identity.users FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_devices ON identity.devices TO meditwin_notification_worker USING (true) WITH CHECK (true);
CREATE POLICY notification_worker_read ON health.profiles FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON sharing.families FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON sharing.family_members FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON sharing.caregiver_grants FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON sharing.profile_shares FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON medication.schedule_rules FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_read ON medication.schedule_times FOR SELECT TO meditwin_notification_worker USING (true);
CREATE POLICY notification_worker_doses ON medication.dose_occurrences TO meditwin_notification_worker USING (true) WITH CHECK (true);
CREATE POLICY notification_worker_outbox ON notification.outbox TO meditwin_notification_worker USING (true) WITH CHECK (true);

CREATE POLICY notification_test_enqueue ON notification.outbox FOR INSERT TO meditwin_system_app
WITH CHECK (
    recipient_user_id = audit.context_uuid('app.user_id')
    AND notification_type = 'connection_test' AND attempts = 0 AND sent_at IS NULL
    AND EXISTS (
        SELECT 1 FROM health.profiles p WHERE p.id = profile_id
        AND p.owner_user_id = recipient_user_id AND p.profile_type = 'self' AND p.deleted_at IS NULL
    )
);

CREATE FUNCTION inventory.record_personal_stock_movement(
    p_id uuid, p_profile_id uuid, p_lot_id uuid, p_type text, p_delta numeric,
    p_mutation_id uuid, p_reason text, p_created_at timestamptz
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $body$
DECLARE
    actor uuid := audit.context_uuid('app.user_id');
    device uuid := audit.context_uuid('app.device_id');
    balance numeric;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM identity.devices d WHERE d.id = device AND d.user_id = actor AND d.revoked_at IS NULL) THEN
        RAISE EXCEPTION 'Active device required' USING ERRCODE = '42501';
    END IF;

    PERFORM 1 FROM inventory.stock_lots l
        JOIN inventory.cabinets c ON c.id = l.cabinet_id
        JOIN health.profiles p ON p.id = l.profile_id AND p.id = c.profile_id
        WHERE l.id = p_lot_id AND p.id = p_profile_id AND p.owner_user_id = actor
        AND p.profile_type = 'self' AND p.deleted_at IS NULL AND c.cabinet_type = 'personal'
        AND c.deleted_at IS NULL AND l.deleted_at IS NULL
        FOR UPDATE OF l;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Active personal stock lot required' USING ERRCODE = '42501';
    END IF;

    SELECT coalesce(sum(quantity_delta), 0) INTO balance FROM inventory.stock_movements WHERE stock_lot_id = p_lot_id;
    IF balance + round(p_delta, 3) < 0 THEN
        RAISE EXCEPTION 'Stock cannot become negative' USING ERRCODE = '23514';
    END IF;

    INSERT INTO inventory.stock_movements
        (id, profile_id, stock_lot_id, movement_type, quantity_delta, recorded_by_user_id, device_id,
         mutation_id, reason, created_at)
        VALUES (p_id, p_profile_id, p_lot_id, p_type, p_delta, actor, device,
                p_mutation_id, p_reason, coalesce(p_created_at, clock_timestamp()));
END
$body$;

REVOKE ALL ON FUNCTION inventory.record_personal_stock_movement(uuid, uuid, uuid, text, numeric, uuid, text, timestamptz) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION inventory.record_personal_stock_movement(uuid, uuid, uuid, text, numeric, uuid, text, timestamptz) TO meditwin_system_app;
