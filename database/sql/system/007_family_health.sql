ALTER TABLE health.profiles
    ADD COLUMN height_cm numeric(5,2) CHECK (height_cm > 0 AND height_cm <= 300),
    ADD COLUMN weight_kg numeric(6,2) CHECK (weight_kg > 0 AND weight_kg <= 700);

CREATE TABLE health.vaccinations (
    id uuid PRIMARY KEY,
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    name text NOT NULL CHECK (btrim(name) <> ''),
    vaccination_date date NOT NULL,
    dose text NOT NULL CHECK (btrim(dose) <> ''),
    location text,
    batch text,
    doctor text,
    reactions text,
    is_scheduled boolean NOT NULL,
    deleted_at timestamptz
);

CREATE TABLE health.lab_results (
    id uuid PRIMARY KEY,
    profile_id uuid NOT NULL REFERENCES health.profiles(id),
    title text NOT NULL CHECK (btrim(title) <> ''),
    test_date date NOT NULL,
    summary text NOT NULL,
    status text NOT NULL CHECK (status IN ('normal', 'abnormal', 'unspecified')),
    doctor_name text,
    lab_center text,
    deleted_at timestamptz
);

CREATE INDEX vaccinations_profile_date ON health.vaccinations(profile_id, vaccination_date) WHERE deleted_at IS NULL;
CREATE INDEX lab_results_profile_date ON health.lab_results(profile_id, test_date) WHERE deleted_at IS NULL;

DO $policies$
DECLARE target text;
BEGIN
    FOREACH target IN ARRAY ARRAY['vaccinations', 'lab_results'] LOOP
        EXECUTE format('ALTER TABLE health.%I ENABLE ROW LEVEL SECURITY', target);
        EXECUTE format('GRANT SELECT, INSERT, UPDATE ON health.%I TO meditwin_system_app', target);
        EXECUTE format($policy$
            CREATE POLICY record_owner ON health.%I TO meditwin_system_app USING (
                EXISTS (SELECT 1 FROM health.profiles p WHERE p.id = profile_id
                    AND p.owner_user_id = audit.context_uuid('app.user_id')
                    AND p.profile_type = 'self' AND p.deleted_at IS NULL)
            )
        $policy$, target);
    END LOOP;
END
$policies$;

CREATE FUNCTION sharing.family_member_names(p_family uuid)
RETURNS TABLE (member_id uuid, display_name text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog
AS $body$
    SELECT fm.id, u.display_name FROM sharing.family_members fm
    JOIN identity.users u ON u.id = fm.user_id
    WHERE fm.family_id = p_family
          AND u.status = 'active' AND u.deleted_at IS NULL
          AND sharing.can_access_family(p_family, false)
$body$;

CREATE FUNCTION sharing.accept_family_invitation(p_digest text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog
AS $body$
DECLARE
    actor uuid := audit.context_uuid('app.user_id');
    invitation sharing.family_invitations%ROWTYPE;
BEGIN
    SELECT i.* INTO invitation FROM sharing.family_invitations i
    JOIN identity.users u ON u.id = actor AND u.status = 'active' AND u.deleted_at IS NULL
    WHERE i.invite_code_hash = p_digest AND lower(i.invitee_email) = lower(u.email)
    FOR UPDATE OF i;
    IF NOT FOUND THEN RETURN NULL; END IF;

    PERFORM 1 FROM sharing.families WHERE id = invitation.family_id AND deleted_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RETURN NULL; END IF;

    IF invitation.status = 'accepted' AND invitation.accepted_by_user_id = actor AND EXISTS (
        SELECT 1 FROM sharing.family_members WHERE family_id = invitation.family_id
        AND user_id = actor AND left_at IS NULL
    ) THEN RETURN invitation.family_id; END IF;
    IF invitation.status <> 'pending' OR invitation.expires_at <= clock_timestamp() THEN RETURN NULL; END IF;

    INSERT INTO sharing.family_members (family_id, user_id, member_role)
        VALUES (invitation.family_id, actor, 'member')
        ON CONFLICT (family_id, user_id) WHERE left_at IS NULL DO NOTHING;
    UPDATE sharing.family_invitations SET status = 'accepted', accepted_by_user_id = actor,
        accepted_at = clock_timestamp() WHERE id = invitation.id;
    RETURN invitation.family_id;
END
$body$;

CREATE FUNCTION sharing.exit_family(p_family uuid, p_disband boolean)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog
AS $body$
DECLARE
    actor uuid := audit.context_uuid('app.user_id');
    owner_id uuid;
BEGIN
    SELECT created_by_user_id INTO owner_id FROM sharing.families
        WHERE id = p_family AND deleted_at IS NULL FOR UPDATE;
    IF NOT FOUND OR actor IS NULL THEN RETURN false; END IF;
    IF p_disband THEN
        IF actor <> owner_id THEN RETURN false; END IF;
        UPDATE sharing.families SET deleted_at = clock_timestamp() WHERE id = p_family;
        UPDATE sharing.family_members SET left_at = clock_timestamp() WHERE family_id = p_family AND left_at IS NULL;
        UPDATE inventory.cabinets SET deleted_at = clock_timestamp() WHERE family_id = p_family AND deleted_at IS NULL;
        UPDATE sharing.profile_shares SET revoked_at = clock_timestamp() WHERE grantee_family_id = p_family AND revoked_at IS NULL;
    ELSE
        IF actor = owner_id THEN RETURN false; END IF;
        UPDATE sharing.family_members SET left_at = clock_timestamp()
            WHERE family_id = p_family AND user_id = actor AND left_at IS NULL;
        IF NOT FOUND THEN RETURN false; END IF;
    END IF;
    RETURN true;
END
$body$;

CREATE FUNCTION inventory.record_family_movement(p_lot uuid, p_delta numeric, p_reason text)
RETURNS numeric LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog
AS $body$
DECLARE
    actor uuid := audit.context_uuid('app.user_id');
    device uuid := audit.context_uuid('app.device_id');
    balance numeric;
BEGIN
    PERFORM 1 FROM inventory.stock_lots l JOIN inventory.cabinets c ON c.id = l.cabinet_id
        JOIN sharing.families f ON f.id = c.family_id
        JOIN sharing.family_members fm ON fm.family_id = f.id AND fm.user_id = actor AND fm.left_at IS NULL
        WHERE l.id = p_lot AND l.deleted_at IS NULL AND c.cabinet_type = 'family'
        AND c.deleted_at IS NULL AND f.deleted_at IS NULL FOR UPDATE OF l;
    IF NOT FOUND OR NOT EXISTS (SELECT 1 FROM identity.devices d
        WHERE d.id = device AND d.user_id = actor AND d.revoked_at IS NULL) THEN
        RAISE EXCEPTION 'Family stock access denied' USING ERRCODE = '42501';
    END IF;
    SELECT coalesce(sum(quantity_delta), 0) INTO balance FROM inventory.stock_movements WHERE stock_lot_id = p_lot;
    IF p_delta IS NULL OR NOT (abs(p_delta) BETWEEN 0.001 AND 999999999.999)
        OR balance + round(p_delta, 3) NOT BETWEEN 0 AND 999999999.999 THEN
        RAISE EXCEPTION 'Invalid family stock quantity' USING ERRCODE = '23514';
    END IF;
    INSERT INTO inventory.stock_movements
        (stock_lot_id, movement_type, quantity_delta, recorded_by_user_id, device_id, reason)
        VALUES (p_lot, 'adjust', p_delta, actor, device, p_reason);
    RETURN balance + round(p_delta, 3);
END
$body$;

REVOKE ALL ON FUNCTION sharing.family_member_names(uuid), sharing.accept_family_invitation(text),
    sharing.exit_family(uuid, boolean), inventory.record_family_movement(uuid, numeric, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION sharing.family_member_names(uuid), sharing.accept_family_invitation(text),
    sharing.exit_family(uuid, boolean), inventory.record_family_movement(uuid, numeric, text) TO meditwin_system_app;
