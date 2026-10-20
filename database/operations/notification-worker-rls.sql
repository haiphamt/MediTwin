-- Permission repair only: existing worker grants currently have no RLS policy.
-- No tables, columns, types, application-user policies or medical history are changed.
-- Run by the database operator after reviewing workflow.md's DDL restriction.
BEGIN;
DO $worker_policies$
DECLARE target record;
BEGIN
    FOR target IN
        SELECT n.nspname AS schema_name, c.relname AS table_name
        FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE c.relkind = 'r' AND c.relrowsecurity
          AND n.nspname IN ('identity', 'sharing', 'health', 'medication', 'inventory', 'notification', 'sync')
    LOOP
        IF NOT EXISTS (
            SELECT 1 FROM pg_policies WHERE schemaname = target.schema_name
              AND tablename = target.table_name AND policyname = 'system_worker_access'
        ) THEN
            EXECUTE format('CREATE POLICY system_worker_access ON %I.%I FOR ALL TO meditwin_system_worker USING (true) WITH CHECK (true)', target.schema_name, target.table_name);
        END IF;
    END LOOP;
END
$worker_policies$;
COMMIT;
