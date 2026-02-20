-- Sahha RLS policies
-- Run these statements in the Supabase SQL editor (make sure you're in the correct DB/schema).
-- NOTE: Review before applying in production.

-- List of tables:
-- sahha_responses
-- sahha_score
-- sahha_biomarkers
-- sahha_archetypes
-- sahha_demographic
-- sahha_device_information
-- sahha_insight_trend
-- sahha_insight_comparison
-- sahha_fetch_logs

-- For each table we enable RLS and grant owner policies (SELECT/INSERT/UPDATE/DELETE) where user_id = auth.uid().

DO $$
DECLARE
  tbl text;
  tables text[] := ARRAY[
    'sahha_responses',
    'sahha_score',
    'sahha_biomarkers',
    'sahha_archetypes',
    'sahha_demographic',
    'sahha_device_information',
    'sahha_insight_trend',
    'sahha_insight_comparison',
    'sahha_fetch_logs'
  ];
BEGIN
  FOREACH tbl IN ARRAY tables LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY;', tbl);

    -- CREATE POLICY IF NOT EXISTS is not supported in Postgres; check first
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname = current_schema()
        AND p.tablename = tbl
        AND p.policyname = 'allow_owner_select'
    ) THEN
      -- assume user_id is UUID; compare using auth.uid()::uuid
      EXECUTE format('CREATE POLICY allow_owner_select ON %I FOR SELECT USING (user_id = auth.uid()::uuid);', tbl);
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname = current_schema()
        AND p.tablename = tbl
        AND p.policyname = 'allow_owner_insert'
    ) THEN
      EXECUTE format('CREATE POLICY allow_owner_insert ON %I FOR INSERT WITH CHECK (user_id = auth.uid()::uuid);', tbl);
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname = current_schema()
        AND p.tablename = tbl
        AND p.policyname = 'allow_owner_update'
    ) THEN
      EXECUTE format('CREATE POLICY allow_owner_update ON %I FOR UPDATE USING (user_id = auth.uid()::uuid) WITH CHECK (user_id = auth.uid()::uuid);', tbl);
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname = current_schema()
        AND p.tablename = tbl
        AND p.policyname = 'allow_owner_delete'
    ) THEN
      EXECUTE format('CREATE POLICY allow_owner_delete ON %I FOR DELETE USING (user_id = auth.uid()::uuid);', tbl);
    END IF;
  END LOOP;
END$$;

-- If you only need INSERT and SELECT for now, you can drop the UPDATE/DELETE policies.
-- Development shortcut (not recommended in production):
-- ALTER TABLE sahha_score DISABLE ROW LEVEL SECURITY;

-- After applying the policies, re-run the app's Sahha fetch. Inserts should succeed and the Home screen will update.
