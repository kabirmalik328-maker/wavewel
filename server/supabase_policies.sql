-- Supabase RLS policies to allow users to create/update their own sahha_profile_id and sahha_responses

-- Ensure sahha columns exist
ALTER TABLE IF EXISTS public.profiles
  ADD COLUMN IF NOT EXISTS sahha_profile_id text,
  ADD COLUMN IF NOT EXISTS sahha_profile_token text,
  ADD COLUMN IF NOT EXISTS sahha_refresh_token text;

-- Allow authenticated users to select their own profile
CREATE POLICY IF NOT EXISTS "Users can select own profile" ON public.profiles
  FOR SELECT
  USING ( auth.uid() = id );

-- Allow authenticated users to insert their own profile row
CREATE POLICY IF NOT EXISTS "Users can insert own profile" ON public.profiles
  FOR INSERT
  WITH CHECK ( auth.uid() = id )
  USING ( auth.uid() = id );

-- Allow authenticated users to update their own profile (including sahha fields)
CREATE POLICY IF NOT EXISTS "Users can update own profile" ON public.profiles
  FOR UPDATE
  USING ( auth.uid() = id )
  WITH CHECK ( auth.uid() = id );

-- If you want to limit updates to only sahha-related fields, use this stricter policy instead:
--
-- CREATE POLICY IF NOT EXISTS "Users can update own sahha fields" ON public.profiles
--   FOR UPDATE
--   USING ( auth.uid() = id )
--   WITH CHECK (
--     auth.uid() = id AND (
--       (new.sahha_profile_id IS NOT DISTINCT FROM old.sahha_profile_id)
--       OR (new.sahha_profile_token IS NOT DISTINCT FROM old.sahha_profile_token)
--       OR (new.sahha_refresh_token IS NOT DISTINCT FROM old.sahha_refresh_token)
--       OR (new.sahha_profile_id IS NOT NULL)
--     )
--   );

-- Allow authenticated users to insert into sahha_responses for their own user_id
CREATE POLICY IF NOT EXISTS "Users can insert own sahha_responses" ON public.sahha_responses
  FOR INSERT
  WITH CHECK ( auth.uid() = user_id )
  USING ( auth.uid() = user_id );

-- Allow authenticated users to select their own sahha_responses
CREATE POLICY IF NOT EXISTS "Users can select own sahha_responses" ON public.sahha_responses
  FOR SELECT
  USING ( auth.uid() = user_id );
