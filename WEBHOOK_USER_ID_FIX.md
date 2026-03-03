# Quick Fix: Add user_id Column to sahha_webhooks

## Error
```
ERROR: 42703: column "user_id" does not exist
```

## Cause
The `sahha_webhooks` table exists but doesn't have the `user_id` column yet.

## Solution

### Option 1: Run Migration Script (Recommended)

Open **Supabase Dashboard → SQL Editor** and run:

```bash
# Copy file content
cat sql/migrate_sahha_webhooks_add_user_id.sql
```

Or copy-paste this SQL directly:

```sql
-- Quick migration: Add user_id column
ALTER TABLE sahha_webhooks 
ADD COLUMN IF NOT EXISTS user_id UUID 
REFERENCES profiles(id) ON DELETE CASCADE;

-- Add index
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON sahha_webhooks(user_id);

-- Update RLS policy
DROP POLICY IF EXISTS "Users can read own webhooks" ON sahha_webhooks;
CREATE POLICY "Users can read own webhooks"
ON sahha_webhooks FOR SELECT
USING (user_id = auth.uid());
```

### Option 2: Drop and Recreate Table (If table is empty)

**⚠️ WARNING: This deletes all existing webhooks!**

```sql
-- Only if you don't mind losing existing webhooks
DROP TABLE IF EXISTS sahha_webhooks CASCADE;

-- Now run the full create script
-- (Copy from sql/sahha_webhooks_table.sql)
```

---

## Verify Fix

After running migration, check:

```sql
-- Check column exists
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'sahha_webhooks' 
AND column_name = 'user_id';

-- Should return:
-- column_name | data_type
-- user_id     | uuid
```

---

## Test Webhook Again

After migration, test webhook:

```powershell
$headers = @{
    "Content-Type" = "application/json"
    "X-External-Id" = "SampleProfile-test"
    "X-Event-Type" = "ScoreCreatedIntegrationEvent"
    "X-Signature" = "test"
}

$body = @{
    score = 85
    timestamp = (Get-Date -Format "o")
} | ConvertTo-Json

Invoke-WebRequest `
    -Uri "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook" `
    -Method POST `
    -Headers $headers `
    -Body $body
```

**Expected**: `200 OK` (no more `user_id` errors)

---

## Files

- **Migration script**: [sql/migrate_sahha_webhooks_add_user_id.sql](../sql/migrate_sahha_webhooks_add_user_id.sql)
- **Full table schema**: [sql/sahha_webhooks_table.sql](../sql/sahha_webhooks_table.sql)
- **Webhook handler**: [supabase/functions/sahha-webhook/index.ts](../supabase/functions/sahha-webhook/index.ts)
