-- Only a server-side authentication connection may read password hashes.
-- Grant this NOLOGIN role to a dedicated login and configure AUTH_DATABASE_URL.
DO $roles$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'meditwin_system_auth') THEN
        CREATE ROLE meditwin_system_auth NOLOGIN;
    END IF;
END
$roles$;

CREATE TABLE identity.auth_credentials (
    user_id uuid PRIMARY KEY REFERENCES identity.users(id),
    password_hash text NOT NULL,
    failed_attempts integer NOT NULL DEFAULT 0 CHECK (failed_attempts >= 0),
    locked_until timestamptz
);
ALTER TABLE identity.auth_credentials ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON identity.auth_credentials FROM PUBLIC, meditwin_system_app;

GRANT USAGE ON SCHEMA identity, community TO meditwin_system_auth;
GRANT SELECT, INSERT ON identity.users TO meditwin_system_auth;
GRANT SELECT, INSERT, UPDATE ON identity.auth_credentials, identity.devices, identity.refresh_tokens TO meditwin_system_auth;
GRANT SELECT ON community.doctor_verifications TO meditwin_system_auth;

CREATE POLICY credentials_auth ON identity.auth_credentials TO meditwin_system_auth USING (true) WITH CHECK (true);
CREATE POLICY users_auth_read ON identity.users FOR SELECT TO meditwin_system_auth USING (true);
CREATE POLICY users_auth_register ON identity.users FOR INSERT TO meditwin_system_auth
    WITH CHECK (role IN ('patient', 'doctor') AND status = 'active' AND deleted_at IS NULL);
CREATE POLICY devices_auth ON identity.devices TO meditwin_system_auth USING (true) WITH CHECK (true);
CREATE POLICY refresh_auth ON identity.refresh_tokens TO meditwin_system_auth USING (true) WITH CHECK (true);
CREATE POLICY verification_auth_read ON community.doctor_verifications FOR SELECT TO meditwin_system_auth USING (true);
