Security update 2026-10-27: MediTwin accounts are the only user identity provider.
The Firebase session exchange has been removed; Firebase is FCM only. Existing
register/login/refresh/logout/me payload contracts remain. Push deviceId is the
current JWT sid; stable offline sync deviceId remains separate. Revoked sessions
cannot be reactivated through push registration. DELETE push-token disables push;
logout revokes the session and clears its push hash.

Staging/production require explicit JWT_SECRET (at least 48 random bytes), separate
TLS PostgreSQL credentials and authenticated TLS Redis with shared quotas and a
persistent Fernet key. Administrator access is disabled pending MFA review; external
AI is disabled pending server consent/vendor controls. See the repository security
audit and deployment runbook for unresolved blockers. The 32-byte local minimum
and older local commands below do not establish deployment readiness.

Authentication stores scrypt password hashes in `identity.auth_credentials` and
only SHA-256 hashes of random refresh tokens. Access JWTs use PyJWT with a fixed
HS256 algorithm, required expiry/issuer/type/subject/session claims, and live
database checks of account and device status. Refresh rotates on every use;
reusing a rotated token revokes all refresh/access tokens for that device.

Local setup (from `backend/`, with a new persistent `SYSTEM_DATABASE_URL`):

```text
python -m app.modules.auth.cli init-secret
python -m app.modules.auth.cli init-db
python -m app.modules.auth.cli create-admin --email YOUR_EMAIL
```

The administrator command prompts privately for a password. Automated setup may
provide `MEDITWIN_ADMIN_PASSWORD` in the process environment; never place a
password in command arguments, source code, logs, or a tracked file. Existing
accounts can receive the admin role using `grant-admin --email YOUR_EMAIL`,
without changing their password. Public registration allows patient/doctor only.
`init-db` inserts no rows and is only for SQLite. It creates missing tables but
does not upgrade existing SQLite tables; use a new real database or migrate an
existing database explicitly. Production PostgreSQL uses the Alembic migrations.

Production must supply `JWT_SECRET` from its secret store (at least 32 random
bytes), serve API and clients over HTTPS, and keep private key files outside
tracked files. Local `init-secret` creates a new key once in the ignored
`backend/.env.jwt-key` file; it never replaces an existing key. Restrict the key
file and database to the server account. Losing/changing the signing key
invalidates existing access tokens. Set positive `JWT_ACCESS_MINUTES` and
`AUTH_REFRESH_DAYS` values (defaults: 15 minutes and 30 days).

PostgreSQL authentication needs an identity lookup **before** a user is known.
The ordinary `meditwin_system_app` connection has RLS and cannot perform this
lookup without actor context. Migration `system_0004` adds the narrow server-only
`meditwin_system_auth` NOLOGIN role with explicit policies for registration,
credentials, devices, refresh tokens, and doctor-verification status. Create a
separate database login, grant it that role, and configure `AUTH_DATABASE_URL`
with those credentials. Never expose this connection to a client or grant it
to the ordinary app login. Alternatively, a trusted database owner connection
works locally, but is broader than needed. Admin provisioning commands use
`SYSTEM_DATABASE_URL` and must run as a privileged deployment operator; the
auth role deliberately cannot register an admin or change an account role.

API prefix `/api/v1/auth`: `register`/`login` return access/refresh tokens and the
current database user; `refresh` rotates the refresh token; `logout` revokes its
device session; `me` accepts `Authorization: Bearer ACCESS_TOKEN`. Email/password
login failures lock an account for 15 minutes after five attempts. Deploy an
edge rate limiter as well to limit attacks across many unknown email addresses.
This scope does not include email verification or a password-reset mail service.
