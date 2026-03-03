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
