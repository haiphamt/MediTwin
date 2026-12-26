DROP FUNCTION inventory.record_family_movement(uuid, numeric, text);
DROP FUNCTION sharing.exit_family(uuid, boolean);
DROP FUNCTION sharing.accept_family_invitation(text);
DROP FUNCTION sharing.family_member_names(uuid);
DROP TABLE health.lab_results;
DROP TABLE health.vaccinations;
ALTER TABLE health.profiles DROP COLUMN height_cm, DROP COLUMN weight_kg;
