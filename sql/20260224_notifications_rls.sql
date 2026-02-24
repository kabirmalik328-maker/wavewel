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
