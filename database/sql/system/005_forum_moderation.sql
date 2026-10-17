ALTER TABLE community.forum_topics ADD COLUMN is_active boolean NOT NULL DEFAULT true;
ALTER TABLE community.forum_comments ADD COLUMN status text NOT NULL DEFAULT 'published'
    CHECK (status IN ('published','hidden','deleted'));
UPDATE community.forum_comments SET status='deleted' WHERE deleted_at IS NOT NULL;
ALTER TABLE community.forum_comments ADD CONSTRAINT comment_deleted_state CHECK ((status='deleted')=(deleted_at IS NOT NULL));

CREATE TABLE community.verification_evidence (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES identity.users(id),
    storage_key text NOT NULL UNIQUE CHECK (storage_key ~ '^[a-f0-9]{32}\.(png|jpg)$'),
    mime_type text NOT NULL CHECK (mime_type IN ('image/png','image/jpeg')),
    size integer NOT NULL CHECK (size BETWEEN 1 AND 5242880),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
ALTER TABLE community.verification_evidence ENABLE ROW LEVEL SECURITY;
CREATE TRIGGER trg_verification_evidence_audit AFTER INSERT OR UPDATE OR DELETE ON community.verification_evidence
    FOR EACH ROW EXECUTE FUNCTION audit.capture_row();
ALTER TABLE community.doctor_verifications ADD COLUMN evidence_id uuid REFERENCES community.verification_evidence(id);
CREATE UNIQUE INDEX uq_verified_license ON community.doctor_verifications(lower(btrim(license_number))) WHERE status='verified';

ALTER TABLE community.forum_reports DROP CONSTRAINT forum_reports_post_id_reporter_user_id_key;
ALTER TABLE community.forum_reports ADD COLUMN comment_id uuid REFERENCES community.forum_comments(id);
ALTER TABLE community.forum_reports ADD COLUMN resolved_at timestamptz;
ALTER TABLE community.forum_reports ADD COLUMN resolved_by_user_id uuid REFERENCES identity.users(id);
ALTER TABLE community.forum_reports ADD COLUMN resolution_note text;
ALTER TABLE community.forum_reports ADD COLUMN resolution_snapshot jsonb;
ALTER TABLE community.forum_reports ADD CONSTRAINT report_snapshot_closed
    CHECK (resolution_snapshot IS NULL OR status IN ('resolved','dismissed'));
ALTER TABLE community.forum_reports ADD CONSTRAINT report_resolution_state CHECK (
    (status='pending' AND resolved_at IS NULL AND resolved_by_user_id IS NULL AND resolution_note IS NULL)
    OR (status IN ('resolved','dismissed') AND resolved_at IS NOT NULL AND resolved_by_user_id IS NOT NULL AND length(btrim(resolution_note)) BETWEEN 3 AND 1000));
CREATE UNIQUE INDEX uq_forum_post_report ON community.forum_reports(post_id,reporter_user_id) WHERE comment_id IS NULL AND status='pending';
CREATE UNIQUE INDEX uq_forum_comment_report ON community.forum_reports(comment_id,reporter_user_id) WHERE comment_id IS NOT NULL AND status='pending';
CREATE INDEX idx_forum_reports_pending ON community.forum_reports(status,created_at DESC);

CREATE FUNCTION community.is_admin() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog AS $$
    SELECT EXISTS(SELECT 1 FROM identity.users WHERE id=audit.context_uuid('app.user_id') AND role='admin' AND status='active' AND deleted_at IS NULL)
$$;
REVOKE ALL ON FUNCTION community.is_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION community.is_admin() TO meditwin_system_app,meditwin_system_worker;

CREATE POLICY users_admin_read ON identity.users FOR SELECT TO meditwin_system_app USING (community.is_admin());
CREATE POLICY topics_admin_insert ON community.forum_topics FOR INSERT TO meditwin_system_app WITH CHECK(community.is_admin());
CREATE POLICY topics_admin_update ON community.forum_topics FOR UPDATE TO meditwin_system_app USING(community.is_admin()) WITH CHECK(community.is_admin());
CREATE POLICY posts_admin_read ON community.forum_posts FOR SELECT TO meditwin_system_app USING(community.is_admin());
CREATE POLICY posts_admin_update ON community.forum_posts FOR UPDATE TO meditwin_system_app USING(community.is_admin()) WITH CHECK(community.is_admin());
DROP POLICY posts_update_own ON community.forum_posts;
CREATE POLICY posts_update_own ON community.forum_posts FOR UPDATE TO meditwin_system_app
    USING(community.can_write_forum() AND author_user_id=audit.context_uuid('app.user_id') AND status='published')
    WITH CHECK(author_user_id=audit.context_uuid('app.user_id') AND status IN ('published','deleted'));
DROP POLICY comments_read ON community.forum_comments;
CREATE POLICY comments_read ON community.forum_comments FOR SELECT TO meditwin_system_app
    USING(community.active_actor() AND ((status='published' AND deleted_at IS NULL) OR author_user_id=audit.context_uuid('app.user_id'))
          AND EXISTS(SELECT 1 FROM community.forum_posts WHERE id=post_id));
CREATE POLICY comments_admin_read ON community.forum_comments FOR SELECT TO meditwin_system_app USING(community.is_admin());
CREATE POLICY comments_own_update ON community.forum_comments FOR UPDATE TO meditwin_system_app
    USING(community.can_write_forum() AND author_user_id=audit.context_uuid('app.user_id') AND status='published')
    WITH CHECK(author_user_id=audit.context_uuid('app.user_id') AND status IN ('published','deleted'));
CREATE POLICY comments_admin_update ON community.forum_comments FOR UPDATE TO meditwin_system_app USING(community.is_admin()) WITH CHECK(community.is_admin());
CREATE POLICY reports_admin_read ON community.forum_reports FOR SELECT TO meditwin_system_app USING(community.is_admin());
CREATE POLICY reports_admin_update ON community.forum_reports FOR UPDATE TO meditwin_system_app USING(community.is_admin()) WITH CHECK(community.is_admin());
CREATE POLICY evidence_own_read ON community.verification_evidence FOR SELECT TO meditwin_system_app USING(community.active_actor() AND user_id=audit.context_uuid('app.user_id'));
CREATE POLICY evidence_admin_read ON community.verification_evidence FOR SELECT TO meditwin_system_app USING(community.is_admin());
CREATE POLICY evidence_insert ON community.verification_evidence FOR INSERT TO meditwin_system_app
    WITH CHECK(user_id=audit.context_uuid('app.user_id') AND EXISTS(SELECT 1 FROM identity.users WHERE id=user_id AND role='doctor' AND status='active'));
CREATE POLICY verifications_admin_read ON community.doctor_verifications FOR SELECT TO meditwin_system_app USING(community.is_admin());
CREATE POLICY verifications_self_insert ON community.doctor_verifications FOR INSERT TO meditwin_system_app
    WITH CHECK(community.active_actor() AND doctor_user_id=audit.context_uuid('app.user_id') AND status='pending' AND verified_at IS NULL
        AND reject_reason IS NULL AND EXISTS(SELECT 1 FROM identity.users WHERE id=doctor_user_id AND role='doctor')
        AND EXISTS(SELECT 1 FROM community.verification_evidence WHERE id=evidence_id AND user_id=doctor_user_id));
CREATE POLICY verifications_self_update ON community.doctor_verifications FOR UPDATE TO meditwin_system_app
    USING(community.active_actor() AND doctor_user_id=audit.context_uuid('app.user_id') AND status IN ('pending','rejected'))
    WITH CHECK(doctor_user_id=audit.context_uuid('app.user_id') AND status='pending' AND verified_at IS NULL AND reject_reason IS NULL
        AND EXISTS(SELECT 1 FROM community.verification_evidence WHERE id=evidence_id AND user_id=doctor_user_id));
CREATE POLICY verifications_admin_update ON community.doctor_verifications FOR UPDATE TO meditwin_system_app USING(community.is_admin()) WITH CHECK(community.is_admin());

CREATE FUNCTION community.guard_report() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog AS $$
BEGIN
    IF TG_OP='INSERT' THEN
        IF NEW.status<>'pending' OR NEW.resolved_at IS NOT NULL OR NEW.resolved_by_user_id IS NOT NULL OR NEW.resolution_note IS NOT NULL THEN
            RAISE EXCEPTION 'New reports must be pending' USING ERRCODE='42501';
        END IF;
        IF NEW.comment_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM community.forum_comments WHERE id=NEW.comment_id AND post_id=NEW.post_id AND status='published') THEN
            RAISE EXCEPTION 'Comment must belong to reported post' USING ERRCODE='23514';
        END IF;
    ELSE
        IF NOT community.is_admin() OR OLD.status<>'pending' OR NEW.status NOT IN ('resolved','dismissed')
            OR NEW.resolved_by_user_id IS DISTINCT FROM nullif(current_setting('app.user_id',true),'')::uuid
            OR (NEW.id,NEW.post_id,NEW.comment_id,NEW.reporter_user_id,NEW.reason,NEW.created_at)
               IS DISTINCT FROM (OLD.id,OLD.post_id,OLD.comment_id,OLD.reporter_user_id,OLD.reason,OLD.created_at) THEN
            RAISE EXCEPTION 'Only an administrator can decide a pending report' USING ERRCODE='42501';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_forum_report_guard BEFORE INSERT OR UPDATE ON community.forum_reports FOR EACH ROW EXECUTE FUNCTION community.guard_report();

GRANT SELECT,INSERT ON community.verification_evidence TO meditwin_system_app;
GRANT SELECT,INSERT,UPDATE ON community.verification_evidence TO meditwin_system_worker;
GRANT INSERT,UPDATE ON community.forum_topics TO meditwin_system_app;
GRANT UPDATE(title,content,topic_id) ON community.forum_posts TO meditwin_system_app;
GRANT UPDATE(content,status,deleted_at,updated_at) ON community.forum_comments TO meditwin_system_app;
GRANT UPDATE(status,resolved_at,resolved_by_user_id,resolution_note,resolution_snapshot,updated_at) ON community.forum_reports TO meditwin_system_app;
GRANT INSERT,UPDATE ON community.doctor_verifications TO meditwin_system_app;
REVOKE ALL ON FUNCTION community.guard_report() FROM PUBLIC;

-- The original users_update_own policy constrains the row, not the columns.
-- Never let an app actor grant itself admin or reactivate a suspended account.
REVOKE UPDATE ON identity.users FROM meditwin_system_app;
GRANT UPDATE(display_name,timezone,updated_at) ON identity.users TO meditwin_system_app;

CREATE OR REPLACE FUNCTION community.guard_conversation() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
BEGIN
    IF TG_OP='INSERT' THEN
        IF NOT EXISTS(SELECT 1 FROM identity.users WHERE id=NEW.patient_user_id AND role='patient' AND status='active' AND deleted_at IS NULL)
            OR NOT community.verified_doctor(NEW.doctor_user_id) THEN
            RAISE EXCEPTION 'Invalid patient/verified doctor pair' USING ERRCODE='42501';
        END IF;
        IF NOT ((NEW.initiated_by_user_id=NEW.patient_user_id AND NEW.source_type='forum' AND NEW.status='active')
            OR (NEW.initiated_by_user_id=NEW.doctor_user_id AND NEW.source_type='direct_request' AND NEW.status='pending')) THEN
            RAISE EXCEPTION 'Invalid initial consultation state' USING ERRCODE='23514';
        END IF;
    ELSE
        IF (NEW.patient_user_id,NEW.doctor_user_id,NEW.initiated_by_user_id,NEW.source_type)
            IS DISTINCT FROM (OLD.patient_user_id,OLD.doctor_user_id,OLD.initiated_by_user_id,OLD.source_type) THEN
            RAISE EXCEPTION 'Consultation participants are immutable' USING ERRCODE='42501';
        END IF;
        IF NEW.status<>OLD.status AND NOT (audit.context_uuid('app.user_id')=OLD.patient_user_id AND
            ((OLD.status='pending' AND NEW.status IN ('active','rejected')) OR (OLD.status IN ('rejected','closed') AND NEW.status='active'))) THEN
            RAISE EXCEPTION 'Only patient may consent or respond to a pending request' USING ERRCODE='42501';
        END IF;
    END IF;
    RETURN NEW;
END $$;
