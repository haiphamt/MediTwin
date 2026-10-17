-- Community data lives in the system database; no medical/profile permissions are widened.
CREATE SCHEMA community;

CREATE TABLE community.doctor_verifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    doctor_user_id uuid NOT NULL UNIQUE REFERENCES identity.users(id),
    license_number text NOT NULL CHECK (btrim(license_number) <> ''),
    hospital_name text NOT NULL,
    specialty text NOT NULL,
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','verified','rejected','suspended')),
    verified_at timestamptz,
    reject_reason text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (status <> 'verified' OR verified_at IS NOT NULL),
    CHECK (status <> 'rejected' OR btrim(coalesce(reject_reason, '')) <> '')
);

CREATE TABLE community.forum_topics (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL UNIQUE CHECK (btrim(name) <> ''),
    description text,
    icon text NOT NULL DEFAULT 'forum',
    sort_order integer NOT NULL DEFAULT 0
);

CREATE TABLE community.forum_posts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    topic_id uuid NOT NULL REFERENCES community.forum_topics(id),
    author_user_id uuid NOT NULL REFERENCES identity.users(id),
    title text NOT NULL CHECK (length(btrim(title)) BETWEEN 1 AND 200),
    content text NOT NULL CHECK (length(btrim(content)) BETWEEN 1 AND 10000),
    status text NOT NULL DEFAULT 'published' CHECK (status IN ('published','hidden','deleted')),
    deleted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK ((status = 'deleted') = (deleted_at IS NOT NULL))
);
CREATE INDEX idx_forum_posts_feed ON community.forum_posts(topic_id, created_at DESC) WHERE deleted_at IS NULL AND status = 'published';
CREATE INDEX idx_forum_posts_author ON community.forum_posts(author_user_id, created_at DESC);

CREATE TABLE community.forum_comments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id uuid NOT NULL REFERENCES community.forum_posts(id),
    author_user_id uuid NOT NULL REFERENCES identity.users(id),
    parent_comment_id uuid REFERENCES community.forum_comments(id),
    content text NOT NULL CHECK (length(btrim(content)) BETWEEN 1 AND 10000),
    deleted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE INDEX idx_forum_comments_post ON community.forum_comments(post_id, created_at) WHERE deleted_at IS NULL;

CREATE TABLE community.forum_likes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id uuid NOT NULL REFERENCES community.forum_posts(id),
    user_id uuid NOT NULL REFERENCES identity.users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (post_id, user_id)
);

CREATE TABLE community.forum_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id uuid NOT NULL REFERENCES community.forum_posts(id),
    reporter_user_id uuid NOT NULL REFERENCES identity.users(id),
    reason text NOT NULL CHECK (length(btrim(reason)) BETWEEN 3 AND 1000),
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','resolved','dismissed')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (post_id, reporter_user_id)
);

CREATE TABLE community.consultation_conversations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_user_id uuid NOT NULL REFERENCES identity.users(id),
    doctor_user_id uuid NOT NULL REFERENCES identity.users(id),
    initiated_by_user_id uuid NOT NULL REFERENCES identity.users(id),
    status text NOT NULL CHECK (status IN ('pending','active','rejected','closed')),
    source_type text NOT NULL CHECK (source_type IN ('forum','direct_request')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (patient_user_id, doctor_user_id),
    CHECK (patient_user_id <> doctor_user_id),
    CHECK (initiated_by_user_id IN (patient_user_id, doctor_user_id))
);
CREATE INDEX idx_consultation_patient ON community.consultation_conversations(patient_user_id, updated_at DESC);
CREATE INDEX idx_consultation_doctor ON community.consultation_conversations(doctor_user_id, updated_at DESC);

CREATE TABLE community.consultation_messages (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    conversation_id uuid NOT NULL REFERENCES community.consultation_conversations(id),
    sender_user_id uuid NOT NULL REFERENCES identity.users(id),
    content text NOT NULL DEFAULT '' CHECK (length(content) <= 10000),
    attachment_type text CHECK (attachment_type = 'prescription_card'),
    attachment_id uuid REFERENCES medication.prescriptions(id),
    attachment_snapshot jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    read_at timestamptz,
    CHECK (btrim(content) <> '' OR attachment_id IS NOT NULL),
    CHECK ((attachment_id IS NULL AND attachment_type IS NULL AND attachment_snapshot IS NULL)
        OR (attachment_id IS NOT NULL AND attachment_type = 'prescription_card' AND jsonb_typeof(attachment_snapshot) = 'object')),
    CHECK (read_at IS NULL OR read_at >= created_at)
);
CREATE INDEX idx_consultation_messages_history ON community.consultation_messages(conversation_id, created_at DESC);
CREATE INDEX idx_consultation_messages_unread ON community.consultation_messages(conversation_id, sender_user_id) WHERE read_at IS NULL;

CREATE FUNCTION community.active_actor() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT EXISTS (SELECT 1 FROM identity.users WHERE id = audit.context_uuid('app.user_id') AND status = 'active' AND deleted_at IS NULL)
$$;
CREATE FUNCTION community.verified_doctor(doctor_id uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT EXISTS (SELECT 1 FROM identity.users u JOIN community.doctor_verifications v ON v.doctor_user_id = u.id
        WHERE u.id = doctor_id AND u.role = 'doctor' AND u.status = 'active' AND u.deleted_at IS NULL AND v.status = 'verified')
$$;
CREATE FUNCTION community.can_write_forum() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT community.active_actor() AND EXISTS (SELECT 1 FROM identity.users u WHERE u.id = audit.context_uuid('app.user_id')
        AND (u.role <> 'doctor' OR community.verified_doctor(u.id)))
$$;

-- A minimal directory replaces broad SELECT policies on identity.users. No email,
-- medical profile, birth date, certificate or license number is exposed.
CREATE FUNCTION community.public_user_profiles()
RETURNS TABLE(id text, display_name text, role text, status text, is_verified_doctor boolean, specialty text, hospital_name text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT u.id::text, u.display_name, u.role, u.status,
        community.verified_doctor(u.id), v.specialty, v.hospital_name
    FROM identity.users u LEFT JOIN community.doctor_verifications v ON v.doctor_user_id = u.id
    WHERE community.active_actor() AND u.deleted_at IS NULL
$$;

CREATE FUNCTION community.can_read_conversation(conversation_id uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT community.active_actor() AND EXISTS (
        SELECT 1 FROM community.consultation_conversations c JOIN identity.users p ON p.id = c.patient_user_id
        WHERE c.id = conversation_id AND audit.context_uuid('app.user_id') IN (c.patient_user_id, c.doctor_user_id)
          AND p.status = 'active' AND p.deleted_at IS NULL AND community.verified_doctor(c.doctor_user_id))
$$;

CREATE FUNCTION community.guard_conversation() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NOT EXISTS (SELECT 1 FROM identity.users WHERE id = NEW.patient_user_id AND role = 'patient' AND status = 'active' AND deleted_at IS NULL)
            OR NOT community.verified_doctor(NEW.doctor_user_id) THEN
            RAISE EXCEPTION 'Invalid patient/verified doctor pair' USING ERRCODE = '42501';
        END IF;
        IF NOT ((NEW.initiated_by_user_id = NEW.patient_user_id AND NEW.source_type = 'forum' AND NEW.status = 'active')
            OR (NEW.initiated_by_user_id = NEW.doctor_user_id AND NEW.source_type = 'direct_request' AND NEW.status = 'pending')) THEN
            RAISE EXCEPTION 'Invalid initial consultation state' USING ERRCODE = '23514';
        END IF;
    ELSE
        IF (NEW.patient_user_id, NEW.doctor_user_id, NEW.initiated_by_user_id, NEW.source_type)
            IS DISTINCT FROM (OLD.patient_user_id, OLD.doctor_user_id, OLD.initiated_by_user_id, OLD.source_type) THEN
            RAISE EXCEPTION 'Consultation participants are immutable' USING ERRCODE = '42501';
        END IF;
        IF NEW.status <> OLD.status AND NOT (OLD.status = 'pending' AND NEW.status IN ('active','rejected')
            AND audit.context_uuid('app.user_id') = OLD.patient_user_id) THEN
            RAISE EXCEPTION 'Only patient may respond to a pending request' USING ERRCODE = '42501';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_consultation_state BEFORE INSERT OR UPDATE ON community.consultation_conversations
    FOR EACH ROW EXECUTE FUNCTION community.guard_conversation();

CREATE FUNCTION community.guard_message() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE c community.consultation_conversations%ROWTYPE;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF (NEW.id, NEW.conversation_id, NEW.sender_user_id, NEW.content, NEW.attachment_type, NEW.attachment_id, NEW.attachment_snapshot, NEW.created_at)
            IS DISTINCT FROM (OLD.id, OLD.conversation_id, OLD.sender_user_id, OLD.content, OLD.attachment_type, OLD.attachment_id, OLD.attachment_snapshot, OLD.created_at) THEN
            RAISE EXCEPTION 'Sent messages are immutable' USING ERRCODE = '42501';
        END IF;
        RETURN NEW;
    END IF;
    SELECT * INTO c FROM community.consultation_conversations WHERE id = NEW.conversation_id FOR UPDATE;
    IF NOT FOUND OR NEW.sender_user_id NOT IN (c.patient_user_id, c.doctor_user_id) THEN
        RAISE EXCEPTION 'Sender is not a participant' USING ERRCODE = '42501';
    END IF;
    IF c.status <> 'active' AND NOT (c.status = 'pending' AND NEW.sender_user_id = c.doctor_user_id
        AND NOT EXISTS (SELECT 1 FROM community.consultation_messages WHERE conversation_id = c.id)) THEN
        RAISE EXCEPTION 'Consultation is not active' USING ERRCODE = '42501';
    END IF;
    IF NEW.attachment_id IS NOT NULL AND (NEW.sender_user_id <> c.patient_user_id OR NOT EXISTS (
        SELECT 1 FROM medication.prescriptions rx JOIN health.profiles p ON p.id = rx.profile_id
        WHERE rx.id = NEW.attachment_id AND rx.deleted_at IS NULL AND p.deleted_at IS NULL AND p.owner_user_id = NEW.sender_user_id)) THEN
        RAISE EXCEPTION 'Only patient-owned prescriptions may be shared' USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_consultation_message_guard BEFORE INSERT OR UPDATE ON community.consultation_messages
    FOR EACH ROW EXECUTE FUNCTION community.guard_message();

CREATE FUNCTION community.guard_comment_parent() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    IF NEW.parent_comment_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM community.forum_comments WHERE id = NEW.parent_comment_id AND post_id = NEW.post_id AND deleted_at IS NULL) THEN
        RAISE EXCEPTION 'Parent comment must belong to same post' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_forum_comment_parent BEFORE INSERT ON community.forum_comments FOR EACH ROW EXECUTE FUNCTION community.guard_comment_parent();

DO $triggers$
DECLARE target text;
BEGIN
    FOREACH target IN ARRAY ARRAY['doctor_verifications','forum_posts','forum_comments','forum_reports','consultation_conversations'] LOOP
        EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON community.%I FOR EACH ROW EXECUTE FUNCTION maintenance.touch_row()', 'trg_' || target || '_touch', target);
    END LOOP;
    FOREACH target IN ARRAY ARRAY['doctor_verifications','forum_topics','forum_posts','forum_comments','forum_likes','forum_reports','consultation_conversations','consultation_messages'] LOOP
        EXECUTE format('CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON community.%I FOR EACH ROW EXECUTE FUNCTION audit.capture_row()', 'trg_' || target || '_audit', target);
        EXECUTE format('ALTER TABLE community.%I ENABLE ROW LEVEL SECURITY', target);
    END LOOP;
END $triggers$;

CREATE POLICY topics_read ON community.forum_topics FOR SELECT TO meditwin_system_app USING (community.active_actor());
CREATE POLICY verification_read ON community.doctor_verifications FOR SELECT TO meditwin_system_app
    USING (community.active_actor() AND (status = 'verified' OR doctor_user_id = audit.context_uuid('app.user_id')));
-- The owner remains selectable during an UPDATE that soft-deletes the row.
CREATE POLICY posts_read ON community.forum_posts FOR SELECT TO meditwin_system_app USING (community.active_actor() AND ((status = 'published' AND deleted_at IS NULL) OR author_user_id = audit.context_uuid('app.user_id')));
CREATE POLICY posts_insert ON community.forum_posts FOR INSERT TO meditwin_system_app WITH CHECK (community.can_write_forum() AND author_user_id = audit.context_uuid('app.user_id'));
CREATE POLICY posts_update_own ON community.forum_posts FOR UPDATE TO meditwin_system_app USING (community.active_actor() AND author_user_id = audit.context_uuid('app.user_id')) WITH CHECK (author_user_id = audit.context_uuid('app.user_id'));
CREATE POLICY comments_read ON community.forum_comments FOR SELECT TO meditwin_system_app USING (community.active_actor() AND deleted_at IS NULL AND EXISTS (SELECT 1 FROM community.forum_posts WHERE id = post_id));
CREATE POLICY comments_insert ON community.forum_comments FOR INSERT TO meditwin_system_app WITH CHECK (community.can_write_forum() AND author_user_id = audit.context_uuid('app.user_id') AND EXISTS (SELECT 1 FROM community.forum_posts WHERE id = post_id));
CREATE POLICY likes_read ON community.forum_likes FOR SELECT TO meditwin_system_app USING (community.active_actor());
CREATE POLICY likes_insert ON community.forum_likes FOR INSERT TO meditwin_system_app WITH CHECK (community.active_actor() AND user_id = audit.context_uuid('app.user_id') AND EXISTS (SELECT 1 FROM community.forum_posts WHERE id = post_id));
CREATE POLICY likes_delete ON community.forum_likes FOR DELETE TO meditwin_system_app USING (community.active_actor() AND user_id = audit.context_uuid('app.user_id'));
CREATE POLICY reports_read_own ON community.forum_reports FOR SELECT TO meditwin_system_app USING (community.active_actor() AND reporter_user_id = audit.context_uuid('app.user_id'));
CREATE POLICY reports_insert ON community.forum_reports FOR INSERT TO meditwin_system_app WITH CHECK (community.active_actor() AND reporter_user_id = audit.context_uuid('app.user_id') AND EXISTS (SELECT 1 FROM community.forum_posts WHERE id = post_id));
CREATE POLICY conversations_read ON community.consultation_conversations FOR SELECT TO meditwin_system_app USING (community.can_read_conversation(id));
CREATE POLICY conversations_insert ON community.consultation_conversations FOR INSERT TO meditwin_system_app
    WITH CHECK (community.active_actor() AND initiated_by_user_id = audit.context_uuid('app.user_id') AND initiated_by_user_id IN (patient_user_id,doctor_user_id));
CREATE POLICY conversations_update ON community.consultation_conversations FOR UPDATE TO meditwin_system_app USING (community.can_read_conversation(id)) WITH CHECK (community.can_read_conversation(id));
CREATE POLICY messages_read ON community.consultation_messages FOR SELECT TO meditwin_system_app USING (community.can_read_conversation(conversation_id));
CREATE POLICY messages_insert ON community.consultation_messages FOR INSERT TO meditwin_system_app WITH CHECK (community.can_read_conversation(conversation_id) AND sender_user_id = audit.context_uuid('app.user_id'));
CREATE POLICY messages_mark_read ON community.consultation_messages FOR UPDATE TO meditwin_system_app USING (community.can_read_conversation(conversation_id) AND sender_user_id <> audit.context_uuid('app.user_id')) WITH CHECK (community.can_read_conversation(conversation_id) AND sender_user_id <> audit.context_uuid('app.user_id'));

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA community FROM PUBLIC;
GRANT USAGE ON SCHEMA community TO meditwin_system_app, meditwin_system_worker;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA community TO meditwin_system_app, meditwin_system_worker;
GRANT SELECT ON ALL TABLES IN SCHEMA community TO meditwin_system_app;
GRANT INSERT ON community.forum_posts, community.forum_comments, community.forum_likes, community.forum_reports,
    community.consultation_conversations, community.consultation_messages TO meditwin_system_app;
GRANT UPDATE(status, deleted_at, updated_at) ON community.forum_posts TO meditwin_system_app;
GRANT UPDATE(status, updated_at) ON community.consultation_conversations TO meditwin_system_app;
GRANT UPDATE(read_at) ON community.consultation_messages TO meditwin_system_app;
GRANT DELETE ON community.forum_likes TO meditwin_system_app;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA community TO meditwin_system_worker;
