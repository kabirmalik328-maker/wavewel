-- Migration: add requester_id to user_agreements and adjust RLS policies
-- Run in Supabase SQL editor (test staging first)

ALTER TABLE IF EXISTS public.user_agreements
  ADD COLUMN IF NOT EXISTS requester_id UUID;

-- Backfill requester_id for existing rows to their user_id (terms etc.)
UPDATE public.user_agreements
SET requester_id = user_id
WHERE requester_id IS NULL;

-- Add FK for requester_id
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'fk_user_agreements_requester'
  ) THEN
    ALTER TABLE public.user_agreements
      ADD CONSTRAINT fk_user_agreements_requester
      FOREIGN KEY (requester_id) REFERENCES public.profiles(id) ON DELETE SET NULL;
  END IF;
END$$;

-- Replace generic RLS policy for user_agreements with safer policies
DROP POLICY IF EXISTS "Users can manage their own user_agreements" ON public.user_agreements;
DROP POLICY IF EXISTS user_agreements_insert_requester ON public.user_agreements;
DROP POLICY IF EXISTS user_agreements_select_owner ON public.user_agreements;
DROP POLICY IF EXISTS user_agreements_update_owner ON public.user_agreements;

CREATE POLICY user_agreements_select_owner
  ON public.user_agreements FOR SELECT
  USING (auth.uid()::uuid = user_id);

CREATE POLICY user_agreements_insert_requester
  ON public.user_agreements FOR INSERT
  WITH CHECK (auth.uid()::uuid = requester_id);

CREATE POLICY user_agreements_update_owner
  ON public.user_agreements FOR UPDATE
  USING (auth.uid()::uuid = user_id)
  WITH CHECK (auth.uid()::uuid = user_id);

CREATE POLICY user_agreements_delete_owner
  ON public.user_agreements FOR DELETE
  USING (auth.uid()::uuid = user_id);

-- Notes:
-- After this migration, clients should include `requester_id` = auth.uid() when creating requests for other users.
-- If you cannot update clients immediately, consider running a temporary migration to allow inserts, or run the insertions via a server function with elevated privileges.
