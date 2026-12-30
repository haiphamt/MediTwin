DROP TRIGGER family_members_revoke_care ON sharing.family_members;
DROP FUNCTION sharing.revoke_orphaned_caregivers();
DROP FUNCTION sharing.set_family_caregiver(uuid, uuid, boolean);
