-- A member lets a relative follow their own medicines; leaving the family ends it.
CREATE FUNCTION sharing.set_family_caregiver(p_family uuid, p_member uuid, p_enabled boolean)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog
AS $body$
DECLARE
    actor uuid := audit.context_uuid('app.user_id');
    target uuid;
    own_profile uuid;
BEGIN
    -- Same lock as removal/exit, so a grant cannot outlive a concurrent exit.
    PERFORM 1 FROM sharing.families WHERE id = p_family AND deleted_at IS NULL FOR UPDATE;
    IF NOT FOUND OR NOT EXISTS (SELECT 1 FROM sharing.family_members
        WHERE family_id = p_family AND user_id = actor AND left_at IS NULL) THEN RETURN false; END IF;
    SELECT user_id INTO target FROM sharing.family_members
        WHERE family_id = p_family AND id = p_member AND left_at IS NULL;
    SELECT id INTO own_profile FROM health.profiles
        WHERE owner_user_id = actor AND profile_type = 'self' AND deleted_at IS NULL;
    IF target IS NULL OR target = actor OR own_profile IS NULL THEN RETURN false; END IF;
    IF p_enabled THEN
        INSERT INTO sharing.caregiver_grants (profile_id, caregiver_user_id, can_manage, granted_by_user_id)
            VALUES (own_profile, target, false, actor)
            ON CONFLICT (profile_id, caregiver_user_id) WHERE revoked_at IS NULL DO NOTHING;
    ELSE
        UPDATE sharing.caregiver_grants SET revoked_at = clock_timestamp()
            WHERE profile_id = own_profile AND caregiver_user_id = target AND revoked_at IS NULL;
    END IF;
    RETURN true;
END
$body$;

CREATE FUNCTION sharing.revoke_orphaned_caregivers()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog
AS $body$
BEGIN
    UPDATE sharing.caregiver_grants g SET revoked_at = clock_timestamp()
    FROM health.profiles p
    WHERE p.id = g.profile_id AND g.revoked_at IS NULL
      AND NEW.user_id IN (g.caregiver_user_id, p.owner_user_id)
      AND NOT EXISTS (SELECT 1 FROM sharing.family_members a
          JOIN sharing.family_members b ON b.family_id = a.family_id
          WHERE a.user_id = p.owner_user_id AND b.user_id = g.caregiver_user_id
            AND a.left_at IS NULL AND b.left_at IS NULL);
    RETURN NULL;
END
$body$;

CREATE TRIGGER family_members_revoke_care AFTER UPDATE OF left_at ON sharing.family_members
    FOR EACH ROW WHEN (OLD.left_at IS NULL AND NEW.left_at IS NOT NULL)
    EXECUTE FUNCTION sharing.revoke_orphaned_caregivers();

REVOKE ALL ON FUNCTION sharing.set_family_caregiver(uuid, uuid, boolean),
    sharing.revoke_orphaned_caregivers() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION sharing.set_family_caregiver(uuid, uuid, boolean) TO meditwin_system_app;
