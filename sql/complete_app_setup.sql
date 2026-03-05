-- AFIA WELLNESS COMPLETE APP SQL SETUP
-- Run this full file in Supabase SQL Editor

-- ============================================
-- BASE SCHEMA
-- ============================================
-- ============================================
-- AFIA WELLNESS - SUPABASE DATABASE SCHEMA (CLEAN VERSION)
-- ============================================
-- Run this SQL in your Supabase SQL Editor to create all necessary tables

-- Enable UUID extension (if not already enabled)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name TEXT,
  email TEXT NOT NULL,
  avatar_url TEXT,
  biometric_device_id TEXT,
  phone_number TEXT,
  date_of_birth DATE,
  gender TEXT,
  biometric_enabled BOOLEAN DEFAULT FALSE,
  language_preference TEXT DEFAULT 'en',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_profiles_email ON profiles(email);

-- ============================================
-- USER SETTINGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS user_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  notification_enabled BOOLEAN DEFAULT TRUE,
  theme_preference TEXT DEFAULT 'light',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(user_id)
);

-- ============================================
-- HEALTH RECORDS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS health_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  health_score INTEGER DEFAULT 0,
  weight DECIMAL(5,2),
  height DECIMAL(5,2),
  blood_pressure_systolic INTEGER,
  blood_pressure_diastolic INTEGER,
  heart_rate INTEGER,
  steps_goal INTEGER DEFAULT 10000,
  water_intake_goal INTEGER DEFAULT 8,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_health_records_user_date ON health_records(user_id, recorded_at DESC);

-- ============================================
-- FAMILY MEMBERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS family_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  member_name TEXT NOT NULL,
  member_avatar_url TEXT,
  relationship TEXT,
  health_status TEXT DEFAULT 'stable',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_family_members_user ON family_members(user_id);

-- ============================================
-- EXERCISES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS exercises (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  exercise_type TEXT NOT NULL,
  duration_minutes INTEGER,
  calories_burned INTEGER,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_exercises_user_date ON exercises(user_id, recorded_at DESC);

-- ============================================
-- MEDICATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS medications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  medication_name TEXT NOT NULL,
  dosage TEXT,
  frequency TEXT,
  start_date DATE,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_medications_user_active ON medications(user_id, is_active);

-- ============================================
-- APPOINTMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS appointments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  doctor_name TEXT,
  appointment_type TEXT,
  appointment_date TIMESTAMP WITH TIME ZONE NOT NULL,
  location TEXT,
  notes TEXT,
  status TEXT DEFAULT 'scheduled',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_appointments_user_date ON appointments(user_id, appointment_date);

-- ============================================
-- USER AGREEMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS user_agreements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  agreement_type TEXT NOT NULL,
  accepted BOOLEAN NOT NULL DEFAULT FALSE,
  accepted_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- ============================================
-- NOTIFICATIONS TABLE
-- Stores simple application notifications targeted to a user. The `data` column
-- is JSONB and can include any additional attributes (requester id/name/avatar, etc).
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  type TEXT,
  title TEXT,
  body TEXT,
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_created ON notifications(user_id, created_at DESC);

-- ============================================
-- SAHHA RESPONSES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS sahha_responses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  endpoint TEXT NOT NULL,
  params JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_sahha_responses_user ON sahha_responses(user_id);

-- ============================================
-- SAHHA FETCH LOGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS sahha_fetch_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  start_time TIMESTAMP WITH TIME ZONE,
  end_time TIMESTAMP WITH TIME ZONE,
  status TEXT,
  details TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_sahha_fetch_logs_user ON sahha_fetch_logs(user_id);

-- ============================================
-- STRUCTURED SAHHA TABLES
-- ============================================

-- 1) Score
CREATE TABLE IF NOT EXISTS sahha_score (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  start_datetime TIMESTAMP WITH TIME ZONE,
  end_datetime TIMESTAMP WITH TIME ZONE,
  score_type TEXT,
  score_value NUMERIC,
  components JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_score_user_date ON sahha_score(user_id, fetched_at DESC);

-- 2) Biomarkers
CREATE TABLE IF NOT EXISTS sahha_biomarkers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  biomarker_type TEXT,
  category TEXT,
  observed_at TIMESTAMP WITH TIME ZONE,
  value NUMERIC,
  unit TEXT,
  details JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_biomarkers_user_type ON sahha_biomarkers(user_id, biomarker_type);

-- 3) Archetypes
CREATE TABLE IF NOT EXISTS sahha_archetypes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  name TEXT,
  periodicity TEXT,
  period_start TIMESTAMP WITH TIME ZONE,
  period_end TIMESTAMP WITH TIME ZONE,
  archetype_score NUMERIC,
  details JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_archetypes_user ON sahha_archetypes(user_id);

-- 4) Demographic
CREATE TABLE IF NOT EXISTS sahha_demographic (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_demographic_user ON sahha_demographic(user_id);

-- 5) Device information
CREATE TABLE IF NOT EXISTS sahha_device_information (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  device_id TEXT,
  vendor TEXT,
  model TEXT,
  os TEXT,
  last_seen TIMESTAMP WITH TIME ZONE,
  info JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_device_user ON sahha_device_information(user_id);

-- 6) Insight trend
CREATE TABLE IF NOT EXISTS sahha_insight_trend (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  category TEXT,
  name TEXT,
  start_datetime TIMESTAMP WITH TIME ZONE,
  end_datetime TIMESTAMP WITH TIME ZONE,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_insight_trend_user ON sahha_insight_trend(user_id);

-- 7) Insight comparison
CREATE TABLE IF NOT EXISTS sahha_insight_comparison (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  category TEXT,
  name TEXT,
  start_datetime TIMESTAMP WITH TIME ZONE,
  end_datetime TIMESTAMP WITH TIME ZONE,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_sahha_insight_comparison_user ON sahha_insight_comparison(user_id);

-- ============================================
-- UPDATED_AT TRIGGER FUNCTION
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_user_settings_updated_at BEFORE UPDATE ON user_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_family_members_updated_at BEFORE UPDATE ON family_members
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_medications_updated_at BEFORE UPDATE ON medications
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_appointments_updated_at BEFORE UPDATE ON appointments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_score_updated_at BEFORE UPDATE ON sahha_score
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_biomarkers_updated_at BEFORE UPDATE ON sahha_biomarkers
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_archetypes_updated_at BEFORE UPDATE ON sahha_archetypes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_demographic_updated_at BEFORE UPDATE ON sahha_demographic
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_device_information_updated_at BEFORE UPDATE ON sahha_device_information
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_insight_trend_updated_at BEFORE UPDATE ON sahha_insight_trend
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sahha_insight_comparison_updated_at BEFORE UPDATE ON sahha_insight_comparison
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE health_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE family_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE medications ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_agreements ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_fetch_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_score ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_biomarkers ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_archetypes ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_demographic ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_device_information ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_insight_trend ENABLE ROW LEVEL SECURITY;
ALTER TABLE sahha_insight_comparison ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view their own profile"
  ON profiles FOR SELECT
  USING (auth.uid()::uuid = id);
CREATE POLICY "Users can update their own profile"
  ON profiles FOR UPDATE
  USING (auth.uid()::uuid = id);
CREATE POLICY "Users can insert their own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid()::uuid = id);

-- Generic policy for all other tables
DO $$
DECLARE
  tables TEXT[] := ARRAY['user_settings', 'health_records', 'family_members', 'exercises', 
                         'medications', 'appointments', 'user_agreements', 'sahha_responses', 
                         'sahha_fetch_logs', 'sahha_score', 'sahha_biomarkers', 'sahha_archetypes', 
                         'sahha_demographic', 'sahha_device_information', 'sahha_insight_trend', 
                         'sahha_insight_comparison'];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables
  LOOP
    EXECUTE format('
      CREATE POLICY "Users can manage their own %1$s"
        ON %1$s FOR ALL
        USING (auth.uid()::text = user_id::text);
    ', t);
  END LOOP;
END $$;

-- ============================================
-- AUTO-CREATE PROFILE ON USER SIGNUP
-- ============================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, avatar_url)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name'),
    COALESCE(NEW.raw_user_meta_data->>'avatar_url', NEW.raw_user_meta_data->>'picture')
  )
  ON CONFLICT (id) DO UPDATE
  SET
    email = EXCLUDED.email,
    full_name = COALESCE(EXCLUDED.full_name, profiles.full_name),
    avatar_url = COALESCE(EXCLUDED.avatar_url, profiles.avatar_url),
    updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT OR UPDATE ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- REFRESH SCHEMA CACHE
-- ============================================
NOTIFY pgrst, 'reload schema';

-- ============================================
-- APP-SPECIFIC PATCHES / MIGRATIONS
-- ============================================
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
-- Add a unique constraint to prevent duplicate agreements between the same requester and user.
-- Run this migration on your Postgres DB (Supabase) as appropriate for your environment.

ALTER TABLE IF EXISTS user_agreements
ADD CONSTRAINT unique_user_requester_pair UNIQUE (user_id, requester_id);
-- ============================================
-- 1. CREATE NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  type TEXT,
  title TEXT,
  body TEXT,
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_created ON public.notifications(user_id, created_at DESC);

-- ============================================
-- 2. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 3. APPLY RLS POLICIES (Allow sending to others)
-- ============================================
-- Drop existing policies just in case
DROP POLICY IF EXISTS "Users can manage their own notifications" ON public.notifications;
DROP POLICY IF EXISTS notifications_insert_anyone ON public.notifications;
DROP POLICY IF EXISTS notifications_select_update_owner ON public.notifications;
DROP POLICY IF EXISTS notifications_update_owner ON public.notifications;
DROP POLICY IF EXISTS notifications_delete_owner ON public.notifications;

-- A) Allow ANY authenticated user to INSERT a notification (so User A can notify User B)
CREATE POLICY notifications_insert_anyone
  ON public.notifications FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

-- B) Restrict SELECT, UPDATE, DELETE strictly to the owner (the recipient of the notification)
CREATE POLICY notifications_select_update_owner
  ON public.notifications FOR SELECT
  USING (auth.uid()::text = user_id::text);

CREATE POLICY notifications_update_owner
  ON public.notifications FOR UPDATE
  USING (auth.uid()::text = user_id::text);

CREATE POLICY notifications_delete_owner
  ON public.notifications FOR DELETE
  USING (auth.uid()::text = user_id::text);

-- ============================================
-- 4. REFRESH SCHEMA CACHE
-- ============================================
NOTIFY pgrst, 'reload schema';
-- SQL table for storing Sahha webhooks
-- Run this in your Supabase SQL editor

-- Create webhooks table
CREATE TABLE IF NOT EXISTS sahha_webhooks (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    event_type TEXT NOT NULL,
    external_id TEXT NOT NULL,  -- Sahha profile ID (e.g., "SampleProfile-abc123")
    user_id UUID,  -- Maps to profiles.id (Supabase user UUID)
    signature TEXT NOT NULL,
    payload JSONB NOT NULL,
    processed BOOLEAN DEFAULT FALSE,
    processed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES profiles(id) ON DELETE CASCADE
);

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_webhooks_external_id ON sahha_webhooks(external_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON sahha_webhooks(user_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_event_type ON sahha_webhooks(event_type);
CREATE INDEX IF NOT EXISTS idx_webhooks_processed ON sahha_webhooks(processed);
CREATE INDEX IF NOT EXISTS idx_webhooks_created_at ON sahha_webhooks(created_at DESC);

-- Add RLS policies
ALTER TABLE sahha_webhooks ENABLE ROW LEVEL SECURITY;

-- Allow users to read their own webhooks (using user_id)
CREATE POLICY "Users can read own webhooks"
ON sahha_webhooks FOR SELECT
USING (user_id = auth.uid());

-- Allow service role to insert webhooks (for backend webhook endpoint)
CREATE POLICY "Service role can insert webhooks"
ON sahha_webhooks FOR INSERT
WITH CHECK (true);

-- Allow service role to update webhooks
CREATE POLICY "Service role can update webhooks"
ON sahha_webhooks FOR UPDATE
USING (true);

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_sahha_webhooks_updated_at
BEFORE UPDATE ON sahha_webhooks
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
-- Migration: Add user_id column to sahha_webhooks table
-- Run this in Supabase SQL Editor if table already exists

-- Step 1: Add user_id column (if not exists)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'sahha_webhooks' 
        AND column_name = 'user_id'
    ) THEN
        ALTER TABLE sahha_webhooks 
        ADD COLUMN user_id UUID;
        
        RAISE NOTICE 'Added user_id column';
    ELSE
        RAISE NOTICE 'user_id column already exists';
    END IF;
END $$;

-- Step 2: Add foreign key constraint (if not exists)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.table_constraints 
        WHERE constraint_name = 'fk_user' 
        AND table_name = 'sahha_webhooks'
    ) THEN
        ALTER TABLE sahha_webhooks
        ADD CONSTRAINT fk_user 
        FOREIGN KEY (user_id) REFERENCES profiles(id) ON DELETE CASCADE;
        
        RAISE NOTICE 'Added foreign key constraint';
    ELSE
        RAISE NOTICE 'Foreign key constraint already exists';
    END IF;
END $$;

-- Step 3: Create index (if not exists)
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON sahha_webhooks(user_id);

-- Step 4: Update RLS policy for user access
DROP POLICY IF EXISTS "Users can read own webhooks" ON sahha_webhooks;

CREATE POLICY "Users can read own webhooks"
ON sahha_webhooks FOR SELECT
USING (user_id = auth.uid());

-- Step 5: Backfill user_id for existing webhooks (optional)
-- This maps existing webhooks to users based on sahha_profile_id
DO $$
DECLARE
    webhook_record RECORD;
    found_user_id UUID;
BEGIN
    FOR webhook_record IN 
        SELECT id, external_id 
        FROM sahha_webhooks 
        WHERE user_id IS NULL
    LOOP
        -- Try to find user by sahha_profile_id
        SELECT id INTO found_user_id
        FROM profiles
        WHERE sahha_profile_id = webhook_record.external_id;
        
        IF found_user_id IS NOT NULL THEN
            UPDATE sahha_webhooks
            SET user_id = found_user_id
            WHERE id = webhook_record.id;
            
            RAISE NOTICE 'Mapped webhook % to user %', webhook_record.id, found_user_id;
        END IF;
    END LOOP;
END $$;

-- Step 6: Verify migration
SELECT 
    COUNT(*) as total_webhooks,
    COUNT(user_id) as webhooks_with_user_id,
    COUNT(*) - COUNT(user_id) as webhooks_without_user_id
FROM sahha_webhooks;

-- Success message
DO $$
BEGIN
    RAISE NOTICE '✅ Migration complete! Check the counts above.';
END $$;

-- ============================================
-- ENSURE PROFILES COLUMNS USED BY APP EXIST
-- ============================================
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS age TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS weight TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS afia_id TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS sahha_profile_id TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS sahha_profile_token TEXT;
ALTER TABLE IF EXISTS public.profiles ADD COLUMN IF NOT EXISTS sahha_refresh_token TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS idx_profiles_afia_id ON public.profiles (afia_id);

NOTIFY pgrst, 'reload schema';
