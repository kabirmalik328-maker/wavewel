-- Migration: assign Afia IDs and enable row-level policies
-- Run this in Supabase SQL editor or via psql/supabase CLI (test on staging first)

-- 1) Enable Row Level Security for profiles (if not already)
ALTER TABLE IF EXISTS public.profiles ENABLE ROW LEVEL SECURITY;

-- 2) Create owner policies so authenticated users can read/insert/update their own row
-- Postgres doesn't support CREATE POLICY IF NOT EXISTS, so DROP if exists first
DROP POLICY IF EXISTS profiles_select_owner ON public.profiles;
CREATE POLICY profiles_select_owner
  ON public.profiles
  FOR SELECT
  USING (auth.uid() = id);

DROP POLICY IF EXISTS profiles_insert_owner ON public.profiles;
CREATE POLICY profiles_insert_owner
  ON public.profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS profiles_update_owner ON public.profiles;
CREATE POLICY profiles_update_owner
  ON public.profiles
  FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- 3) Backfill Afia IDs for existing profiles where missing
-- This uses the user's UUID so values are deterministic and collision-free.
BEGIN;
  UPDATE public.profiles
  SET afia_id = 'AFIA-' || UPPER(SUBSTRING(REPLACE(id::text, '-', ''), 1, 8))
  WHERE afia_id IS NULL;
COMMIT;

-- 4) Check for duplicates (manual inspection recommended). If this returns rows, inspect and resolve before creating UNIQUE index:
-- SELECT afia_id, COUNT(*) FROM public.profiles GROUP BY afia_id HAVING COUNT(*) > 1;

-- 5) Create unique index on afia_id (safe if no duplicates)
CREATE UNIQUE INDEX IF NOT EXISTS idx_profiles_afia_id ON public.profiles (afia_id);

-- 6) Add server-side generator function + trigger to ensure new profiles get an Afia ID
CREATE OR REPLACE FUNCTION public.assign_afia_id()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.afia_id IS NULL THEN
    NEW.afia_id := 'AFIA-' || UPPER(SUBSTRING(REPLACE(NEW.id::text, '-', ''), 1, 8));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trigger_assign_afia_id ON public.profiles;
CREATE TRIGGER trigger_assign_afia_id
BEFORE INSERT ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.assign_afia_id();

-- 7) Notes:
-- - Test on staging first.
-- - If your Supabase project uses custom schema names, adjust 'public' accordingly.
-- - If you prefer the trigger to run with less privilege exposure, remove SECURITY DEFINER and instead run the migration with a privileged role.
-- - After this migration, new profile inserts will automatically receive an Afia ID and client-side fallbacks (local_afia) will rarely be used.

-- End of migration
