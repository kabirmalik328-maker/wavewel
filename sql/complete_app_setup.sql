-- AFIA WELLNESS COMPLETE APP SQL SETUP (CLEAN + IDEMPOTENT)
-- Run this whole file in Supabase SQL Editor.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- PROFILES + CORE TABLES
-- =====================================================

CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name TEXT,
  email TEXT NOT NULL,
  avatar_url TEXT,
  biometric_device_id TEXT,
  biometric_enabled BOOLEAN DEFAULT FALSE,
  language_preference TEXT DEFAULT 'en',
  phone TEXT,
  phone_number TEXT,
  date_of_birth DATE,
  gender TEXT,
  age TEXT,
  weight TEXT,
  afia_id TEXT,
  sahha_profile_id TEXT,
  sahha_profile_token TEXT,
  sahha_refresh_token TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);
CREATE UNIQUE INDEX IF NOT EXISTS idx_profiles_afia_id ON public.profiles(afia_id);

CREATE TABLE IF NOT EXISTS public.user_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  notification_enabled BOOLEAN DEFAULT TRUE,
  theme_preference TEXT DEFAULT 'light',
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id)
);

CREATE TABLE IF NOT EXISTS public.user_agreements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  requester_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  agreement_type TEXT NOT NULL,
  accepted BOOLEAN NOT NULL DEFAULT FALSE,
  accepted_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now()
);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'unique_user_requester_pair'
  ) THEN
    ALTER TABLE public.user_agreements
    ADD CONSTRAINT unique_user_requester_pair UNIQUE (user_id, requester_id);
  END IF;
END$$;

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  type TEXT,
  title TEXT,
  body TEXT,
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_created ON public.notifications(user_id, created_at DESC);

-- =====================================================
-- SAHHA TABLES
-- =====================================================

CREATE TABLE IF NOT EXISTS public.sahha_responses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  endpoint TEXT NOT NULL,
  params JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_fetch_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ,
  end_time TIMESTAMPTZ,
  status TEXT,
  details TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_score (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  start_datetime TIMESTAMPTZ,
  end_datetime TIMESTAMPTZ,
  score_type TEXT,
  score_value NUMERIC,
  components JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_biomarkers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  biomarker_type TEXT,
  category TEXT,
  observed_at TIMESTAMPTZ,
  value NUMERIC,
  unit TEXT,
  details JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_archetypes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT,
  periodicity TEXT,
  period_start TIMESTAMPTZ,
  period_end TIMESTAMPTZ,
  archetype_score NUMERIC,
  details JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_demographic (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_device_information (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  device_id TEXT,
  vendor TEXT,
  model TEXT,
  os TEXT,
  last_seen TIMESTAMPTZ,
  info JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_insight_trend (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  category TEXT,
  name TEXT,
  start_datetime TIMESTAMPTZ,
  end_datetime TIMESTAMPTZ,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_insight_comparison (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  category TEXT,
  name TEXT,
  start_datetime TIMESTAMPTZ,
  end_datetime TIMESTAMPTZ,
  data JSONB,
  response JSONB,
  fetched_at TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sahha_webhooks (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  event_type TEXT NOT NULL,
  external_id TEXT NOT NULL,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  signature TEXT NOT NULL,
  payload JSONB NOT NULL,
  processed BOOLEAN DEFAULT FALSE,
  processed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_webhooks_external_id ON public.sahha_webhooks(external_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON public.sahha_webhooks(user_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_event_type ON public.sahha_webhooks(event_type);
CREATE INDEX IF NOT EXISTS idx_webhooks_processed ON public.sahha_webhooks(processed);
CREATE INDEX IF NOT EXISTS idx_webhooks_created_at ON public.sahha_webhooks(created_at DESC);

-- =====================================================
-- TRIGGERS
-- =====================================================

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_sahha_webhooks_updated_at ON public.sahha_webhooks;
CREATE TRIGGER update_sahha_webhooks_updated_at BEFORE UPDATE ON public.sahha_webhooks FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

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

UPDATE public.profiles
SET afia_id = 'AFIA-' || UPPER(SUBSTRING(REPLACE(id::text, '-', ''), 1, 8))
WHERE afia_id IS NULL;

-- =====================================================
-- RLS
-- =====================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_agreements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_webhooks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_fetch_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_score ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_biomarkers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_archetypes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_demographic ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_device_information ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_insight_trend ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sahha_insight_comparison ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS profiles_select_owner ON public.profiles;
CREATE POLICY profiles_select_owner ON public.profiles FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS profiles_insert_owner ON public.profiles;
CREATE POLICY profiles_insert_owner ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS profiles_update_owner ON public.profiles;
CREATE POLICY profiles_update_owner ON public.profiles FOR UPDATE USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS notifications_insert_anyone ON public.notifications;
CREATE POLICY notifications_insert_anyone ON public.notifications FOR INSERT WITH CHECK (auth.role() = 'authenticated');

DROP POLICY IF EXISTS notifications_select_update_owner ON public.notifications;
CREATE POLICY notifications_select_update_owner ON public.notifications FOR SELECT USING (auth.uid()::text = user_id::text);

DROP POLICY IF EXISTS notifications_update_owner ON public.notifications;
CREATE POLICY notifications_update_owner ON public.notifications FOR UPDATE USING (auth.uid()::text = user_id::text);

DROP POLICY IF EXISTS notifications_delete_owner ON public.notifications;
CREATE POLICY notifications_delete_owner ON public.notifications FOR DELETE USING (auth.uid()::text = user_id::text);

DROP POLICY IF EXISTS user_agreements_select_owner ON public.user_agreements;
CREATE POLICY user_agreements_select_owner ON public.user_agreements FOR SELECT USING (auth.uid()::uuid = user_id);

DROP POLICY IF EXISTS user_agreements_insert_requester ON public.user_agreements;
CREATE POLICY user_agreements_insert_requester ON public.user_agreements FOR INSERT WITH CHECK (auth.uid()::uuid = requester_id);

DROP POLICY IF EXISTS user_agreements_update_owner ON public.user_agreements;
CREATE POLICY user_agreements_update_owner ON public.user_agreements FOR UPDATE USING (auth.uid()::uuid = user_id) WITH CHECK (auth.uid()::uuid = user_id);

DROP POLICY IF EXISTS user_agreements_delete_owner ON public.user_agreements;
CREATE POLICY user_agreements_delete_owner ON public.user_agreements FOR DELETE USING (auth.uid()::uuid = user_id);

DROP POLICY IF EXISTS "Users can read own webhooks" ON public.sahha_webhooks;
CREATE POLICY "Users can read own webhooks" ON public.sahha_webhooks FOR SELECT USING (user_id = auth.uid());

DROP POLICY IF EXISTS "Service role can insert webhooks" ON public.sahha_webhooks;
CREATE POLICY "Service role can insert webhooks" ON public.sahha_webhooks FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Service role can update webhooks" ON public.sahha_webhooks;
CREATE POLICY "Service role can update webhooks" ON public.sahha_webhooks FOR UPDATE USING (true);

DO $$
DECLARE
  tables TEXT[] := ARRAY[
    'sahha_responses','sahha_fetch_logs','sahha_score','sahha_biomarkers','sahha_archetypes',
    'sahha_demographic','sahha_device_information','sahha_insight_trend','sahha_insight_comparison'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables LOOP
    EXECUTE format('DROP POLICY IF EXISTS "Users can manage their own %1$s" ON public.%1$s;', t);
    EXECUTE format('CREATE POLICY "Users can manage their own %1$s" ON public.%1$s FOR ALL USING (auth.uid()::text = user_id::text);', t);
  END LOOP;
END$$;

-- Backfill webhooks -> user mapping
DO $$
DECLARE
  webhook_record RECORD;
  found_user_id UUID;
BEGIN
  FOR webhook_record IN
    SELECT id, external_id FROM public.sahha_webhooks WHERE user_id IS NULL
  LOOP
    SELECT id INTO found_user_id
    FROM public.profiles
    WHERE sahha_profile_id = webhook_record.external_id;

    IF found_user_id IS NOT NULL THEN
      UPDATE public.sahha_webhooks
      SET user_id = found_user_id
      WHERE id = webhook_record.id;
    END IF;
  END LOOP;
END $$;

NOTIFY pgrst, 'reload schema';
