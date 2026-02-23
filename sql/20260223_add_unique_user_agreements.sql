-- Add a unique constraint to prevent duplicate agreements between the same requester and user.
-- Run this migration on your Postgres DB (Supabase) as appropriate for your environment.

ALTER TABLE IF EXISTS user_agreements
ADD CONSTRAINT unique_user_requester_pair UNIQUE (user_id, requester_id);
