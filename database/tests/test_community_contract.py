"""Run against system_0005 as a deployment/test owner with RUN_POSTGRES_TESTS=1.

All scenario rows are transaction-scoped and rolled back; no seed is required.
The connection must be allowed to SET ROLE meditwin_system_app.
"""
import os
import unittest
import uuid


@unittest.skipUnless(os.getenv("RUN_POSTGRES_TESTS") == "1", "Requires upgraded PostgreSQL system database")
class CommunityPostgreSQLContract(unittest.TestCase):
    def connect(self):
        import psycopg
        return psycopg.connect(os.getenv("SYSTEM_DB_TEST_URL", "postgresql://meditwin:meditwin_dev@localhost:55432/meditwin_system"))

    def test_schema_rls_and_mutation_guards_are_installed(self):
        with self.connect() as db:
            tables = db.execute("SELECT c.relname, c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='community' AND c.relkind='r'").fetchall()
            self.assertEqual(9, len(tables))
            self.assertTrue(all(row[1] for row in tables))
            # Verification writes are available, constrained by self/admin RLS.
            self.assertTrue(db.execute("SELECT has_table_privilege('meditwin_system_app','community.doctor_verifications','UPDATE')").fetchone()[0])
            self.assertFalse(db.execute("SELECT has_column_privilege('meditwin_system_app','identity.users','role','UPDATE')").fetchone()[0])
            self.assertFalse(db.execute("SELECT has_column_privilege('meditwin_system_app','identity.users','status','UPDATE')").fetchone()[0])
            self.assertTrue(db.execute("SELECT has_column_privilege('meditwin_system_app','identity.users','display_name','UPDATE')").fetchone()[0])
            self.assertFalse(db.execute("SELECT has_table_privilege('meditwin_system_app','identity.auth_credentials','SELECT')").fetchone()[0])
            self.assertFalse(db.execute("SELECT has_column_privilege('meditwin_system_app','community.consultation_messages','content','UPDATE')").fetchone()[0])
            pending_indices = db.execute("SELECT pg_get_expr(indpred,indrelid) FROM pg_index WHERE indexrelid IN ('community.uq_forum_post_report'::regclass,'community.uq_forum_comment_report'::regclass)").fetchall()
            self.assertEqual(2, len(pending_indices))
            self.assertTrue(all("pending" in row[0] for row in pending_indices))
            result_columns = db.execute("SELECT pg_get_function_result('community.public_user_profiles()'::regprocedure)").fetchone()[0]
            self.assertNotIn("email", result_columns)
            self.assertNotIn("license_number", result_columns)

    def test_participant_privacy_pending_flow_and_soft_delete(self):
        import psycopg
        db = self.connect()
        patient, doctor, outsider, conversation, post, message, topic = [uuid.uuid4() for _ in range(7)]
        try:
            for user_id, role in [(patient, "patient"), (doctor, "doctor"), (outsider, "patient")]:
                db.execute("INSERT INTO identity.users(id,email,display_name,role) VALUES (%s,%s,%s,%s)", (user_id, f"{user_id}@example.test", role, role))
            db.execute("INSERT INTO community.doctor_verifications(doctor_user_id,license_number,hospital_name,specialty,status,verified_at) VALUES (%s,%s,'Test','Test','verified',clock_timestamp())", (doctor, f"CONTRACT-{doctor}"))
            db.execute("INSERT INTO community.forum_topics(id,name) VALUES (%s,%s)", (topic, f"Contract topic {topic}"))
            db.execute("SET LOCAL ROLE meditwin_system_app")
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(doctor),))
            db.execute("INSERT INTO community.consultation_conversations(id,patient_user_id,doctor_user_id,initiated_by_user_id,status,source_type) VALUES (%s,%s,%s,%s,'pending','direct_request')", (conversation, patient, doctor, doctor))
            db.execute("INSERT INTO community.consultation_messages(id,conversation_id,sender_user_id,content) VALUES (%s,%s,%s,'Hello')", (message, conversation, doctor))
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("INSERT INTO community.consultation_messages(conversation_id,sender_user_id,content) VALUES (%s,%s,'Blocked until accepted')", (conversation, doctor))
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("UPDATE community.consultation_conversations SET status='active' WHERE id=%s", (conversation,))
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(outsider),))
            self.assertEqual(0, db.execute("SELECT count(*) FROM community.consultation_messages WHERE conversation_id=%s", (conversation,)).fetchone()[0])
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(patient),))
            db.execute("UPDATE community.consultation_conversations SET status='active' WHERE id=%s", (conversation,))
            db.execute("UPDATE community.consultation_messages SET read_at=clock_timestamp() WHERE id=%s", (message,))
            self.assertIsNotNone(db.execute("SELECT read_at FROM community.consultation_messages WHERE id=%s", (message,)).fetchone()[0])
            db.execute("INSERT INTO community.forum_posts(id,topic_id,author_user_id,title,content) VALUES (%s,%s,%s,'Test','Test')", (post, topic, patient))
            db.execute("UPDATE community.forum_posts SET status='deleted',deleted_at=clock_timestamp() WHERE id=%s", (post,))
            self.assertEqual("deleted", db.execute("SELECT status FROM community.forum_posts WHERE id=%s", (post,)).fetchone()[0])
        finally:
            db.rollback()
            db.close()

    def test_admin_moderation_verification_and_privilege_boundaries(self):
        import psycopg
        db = self.connect()
        patient, doctor, admin, topic, evidence, verification, post, comment, post_report, comment_report = [uuid.uuid4() for _ in range(10)]
        try:
            for user_id, role in ((patient, "patient"), (doctor, "doctor"), (admin, "admin")):
                db.execute("INSERT INTO identity.users(id,email,display_name,role) VALUES (%s,%s,%s,%s)", (user_id, f"{user_id}@example.test", role, role))
            db.execute("SET LOCAL ROLE meditwin_system_app")
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(patient),))
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("UPDATE identity.users SET role='admin' WHERE id=%s", (patient,))
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("SELECT password_hash FROM identity.auth_credentials")
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("INSERT INTO community.forum_topics(name) VALUES (%s)", (f"Forbidden {topic}",))

            db.execute("SELECT set_config('app.user_id',%s,true)", (str(admin),))
            db.execute("INSERT INTO community.forum_topics(id,name) VALUES (%s,%s)", (topic, f"Admin topic {topic}"))
            db.execute("UPDATE community.forum_topics SET is_active=false WHERE id=%s", (topic,))
            self.assertFalse(db.execute("SELECT is_active FROM community.forum_topics WHERE id=%s", (topic,)).fetchone()[0])
            db.execute("UPDATE community.forum_topics SET is_active=true WHERE id=%s", (topic,))

            db.execute("SELECT set_config('app.user_id',%s,true)", (str(doctor),))
            db.execute("INSERT INTO community.verification_evidence(id,user_id,storage_key,mime_type,size) VALUES (%s,%s,%s,'image/png',100)", (evidence, doctor, f"{evidence.hex}.png"))
            db.execute("INSERT INTO community.doctor_verifications(id,doctor_user_id,license_number,hospital_name,specialty,evidence_id) VALUES (%s,%s,%s,'Test hospital','General',%s)", (verification, doctor, f"CONTRACT-{doctor}", evidence))
            with self.assertRaises(psycopg.Error), db.transaction():
                db.execute("UPDATE community.doctor_verifications SET status='verified',verified_at=clock_timestamp() WHERE id=%s", (verification,))
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(admin),))
            db.execute("UPDATE community.doctor_verifications SET status='verified',verified_at=clock_timestamp() WHERE id=%s", (verification,))
            self.assertEqual("verified", db.execute("SELECT status FROM community.doctor_verifications WHERE id=%s", (verification,)).fetchone()[0])

            db.execute("SELECT set_config('app.user_id',%s,true)", (str(patient),))
            self.assertEqual(0, db.execute("SELECT count(*) FROM community.verification_evidence WHERE id=%s", (evidence,)).fetchone()[0])
            db.execute("INSERT INTO community.forum_posts(id,topic_id,author_user_id,title,content) VALUES (%s,%s,%s,'Question','Content')", (post, topic, patient))
            db.execute("INSERT INTO community.forum_comments(id,post_id,author_user_id,content) VALUES (%s,%s,%s,'Comment')", (comment, post, patient))
            db.execute("INSERT INTO community.forum_reports(id,post_id,reporter_user_id,reason) VALUES (%s,%s,%s,'Review post')", (post_report, post, patient))
            db.execute("INSERT INTO community.forum_reports(id,post_id,comment_id,reporter_user_id,reason) VALUES (%s,%s,%s,%s,'Review comment')", (comment_report, post, comment, patient))
            self.assertEqual(2, db.execute("SELECT count(*) FROM community.forum_reports WHERE post_id=%s", (post,)).fetchone()[0])

            db.execute("SELECT set_config('app.user_id',%s,true)", (str(admin),))
            db.execute("UPDATE community.forum_comments SET status='hidden' WHERE id=%s", (comment,))
            db.execute("UPDATE community.forum_posts SET status='hidden' WHERE id=%s", (post,))
            db.execute("UPDATE community.forum_reports SET status='resolved',resolved_at=clock_timestamp(),resolved_by_user_id=%s,resolution_note='Hidden after review' WHERE id IN (%s,%s)", (admin, post_report, comment_report))
            self.assertEqual(2, db.execute("SELECT count(*) FROM community.forum_reports WHERE post_id=%s AND status='resolved' AND resolved_by_user_id=%s", (post, admin)).fetchone()[0])
            db.execute("SELECT set_config('app.user_id',%s,true)", (str(patient),))
            self.assertEqual(0, db.execute("UPDATE community.forum_posts SET status='published' WHERE id=%s RETURNING id", (post,)).rowcount)
            self.assertEqual(0, db.execute("UPDATE community.forum_comments SET status='published' WHERE id=%s RETURNING id", (comment,)).rowcount)
        finally:
            db.rollback()
            db.close()
