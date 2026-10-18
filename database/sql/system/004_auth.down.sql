DROP POLICY verification_auth_read ON community.doctor_verifications;
DROP POLICY refresh_auth ON identity.refresh_tokens;
DROP POLICY devices_auth ON identity.devices;
DROP POLICY users_auth_register ON identity.users;
DROP POLICY users_auth_read ON identity.users;
DROP TABLE identity.auth_credentials;
REVOKE SELECT ON community.doctor_verifications FROM meditwin_system_auth;
REVOKE SELECT, INSERT, UPDATE ON identity.devices, identity.refresh_tokens FROM meditwin_system_auth;
REVOKE SELECT, INSERT ON identity.users FROM meditwin_system_auth;
REVOKE USAGE ON SCHEMA identity, community FROM meditwin_system_auth;
-- Keep the role: a deployment may still have a login granted its membership.
