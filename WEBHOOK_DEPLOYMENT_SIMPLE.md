# Sahha Webhook Deployment - Simple Guide

## ✅ Already Working

Your app already has the **correct implementation**:
- `fetchAndSaveAll()` fetches health data directly ✓
- FAB button works correctly ✓
- No 404 errors from app code ✓

## 🔧 Optional: Setup Webhooks (For Background Updates)

If you want Sahha to automatically send data updates in the background, follow these steps:

---

### Step 1: Update Database Table

Run in **Supabase → SQL Editor**:

```sql
-- Add user_id column to sahha_webhooks table (if not exists)
ALTER TABLE sahha_webhooks 
ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES profiles(id) ON DELETE CASCADE;

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON sahha_webhooks(user_id);

-- Update RLS policy to use user_id
DROP POLICY IF EXISTS "Users can read own webhooks" ON sahha_webhooks;
CREATE POLICY "Users can read own webhooks"
ON sahha_webhooks FOR SELECT
USING (user_id = auth.uid());
```

---

### Step 2: Deploy Webhook Function

In your project directory, run:

```powershell
# Login to Supabase (if not already)
npx supabase login

# Link to your project
npx supabase link --project-ref riecxbsnasrfsatbuvfb

# Deploy the webhook function
npx supabase functions deploy sahha-webhook
```

**Expected Output**:
```
Deployed Function sahha-webhook (...)
URL: https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
```

---

### Step 3: Configure Webhook in Sahha Dashboard

1. Go to **Sahha Dashboard** → https://console.sahha.ai/
2. Navigate to **Settings** → **Webhooks**
3. Click **Add Webhook**
4. Configure:
   - **URL**: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
   - **Events**: Select all (ScoreCreated, BiomarkerCreated, etc.)
   - **Secret**: Generate a random string (save for next step)
5. Save webhook

---

### Step 4: Set Webhook Secret in Supabase

```powershell
# Set the webhook secret
npx supabase secrets set SAHHA_WEBHOOK_SECRET=your-random-secret-here --project-ref riecxbsnasrfsatbuvfb
```

---

### Step 5: Test Webhook

Send a test webhook:

```powershell
$headers = @{
    "Content-Type" = "application/json"
    "X-External-Id" = "SampleProfile-test"
    "X-Event-Type" = "ScoreCreatedIntegrationEvent"
    "X-Signature" = "test_signature"
}

$body = @{
    score = 85
    type = "activity"
    timestamp = (Get-Date -Format "o")
} | ConvertTo-Json

Invoke-WebRequest `
    -Uri "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook" `
    -Method POST `
    -Headers $headers `
    -Body $body
```

**Expected Response**: `200 OK`

---

### Step 6: Verify

Check if webhook was stored:

```sql
SELECT * FROM sahha_webhooks 
ORDER BY created_at DESC 
LIMIT 5;
```

Should see your test webhook with:
- `external_id`: "SampleProfile-test"
- `user_id`: NULL (no user found for test profile, this is OK)
- `event_type`: "ScoreCreatedIntegrationEvent"
- `processed`: false

For real users:
- `external_id`: Their Sahha profile ID (e.g., "SampleProfile-abc123")
- `user_id`: Their Supabase UUID (automatically mapped)

---

## 🎯 How It Works

### Current Flow (Working Now):

```
1. User clicks FAB button
   ↓
2. App calls fetchAndSaveAll()
   ↓
3. Data stored in database immediately
   ↓
4. UI updates with latest scores
   ✓ Done!
```

### Optional Webhook Flow (Background):

```
1. Sahha processes health data (background)
   ↓
2. Sahha sends webhook to your endpoint
   ↓
3. Webhook handler:
   - Maps external_id → user_id
   - Stores webhook in sahha_webhooks table
   - Queues for BigQuery (optional)
   ↓
4. Next time user opens app → sees new data
```

---

## 🔍 Troubleshooting

### Getting 404 errors?

**Check**:
1. Edge Function deployed? `npx supabase functions list`
2. URL correct in Sahha Dashboard?
3. Function logs: `npx supabase functions logs sahha-webhook`

**Common Issues**:
- ❌ Function not deployed → Deploy with `npx supabase functions deploy sahha-webhook`
- ❌ Wrong URL in Sahha Dashboard → Use: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
- ❌ JWT verification enabled → Disable in Supabase dashboard (Functions → sahha-webhook → Settings → JWT verification OFF)

### Webhook stores but user_id is NULL?

**Cause**: No user found with that `sahha_profile_id`

**Fix**:
```sql
-- Check users' Sahha profile IDs
SELECT id, email, sahha_profile_id 
FROM profiles 
WHERE sahha_profile_id IS NOT NULL;

-- If missing, update manually
UPDATE profiles 
SET sahha_profile_id = 'SampleProfile-abc123'
WHERE id = 'user-uuid-here';
```

### Still getting errors?

Share:
1. Full error message
2. Function logs: `npx supabase functions logs sahha-webhook --tail`
3. Database query result: `SELECT * FROM sahha_webhooks LIMIT 1;`

---

## 📚 Related Files

- Main implementation: [SAHHA_BIGQUERY_FINAL_SOLUTION.md](SAHHA_BIGQUERY_FINAL_SOLUTION.md)
- Correct flow: [SAHHA_WEBHOOK_CORRECT_FLOW.md](SAHHA_WEBHOOK_CORRECT_FLOW.md)
- Database schema: [sql/sahha_webhooks_table.sql](sql/sahha_webhooks_table.sql)
- Webhook handler: [supabase/functions/sahha-webhook/index.ts](supabase/functions/sahha-webhook/index.ts)

---

## ✅ Summary

**What's Working**:
- ✓ Direct fetch (`fetchAndSaveAll()`)
- ✓ FAB button loads data
- ✓ No 404 errors

**Optional Setup** (for background webhooks):
1. Update database: Add `user_id` column
2. Deploy function: `npx supabase functions deploy sahha-webhook`
3. Configure Sahha Dashboard: Add webhook URL
4. Set secret: `npx supabase secrets set SAHHA_WEBHOOK_SECRET=...`
5. Test: Send sample webhook

**Key Fix Applied**:
- Webhook now **maps** `external_id` (Sahha profile) → `user_id` (Supabase UUID)
- This ensures data is stored for the correct user
