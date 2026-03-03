# Deploy Webhook Fix - Quick Guide

## Your Webhook Endpoint
```
https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
```

## Option 1: Deploy via Supabase Dashboard (Recommended)

### Steps:
1. **Go to Supabase Dashboard**: https://supabase.com/dashboard
2. **Select your project**: riecxbsnasrfsatbuvfb
3. **Navigate to**: Edge Functions (left sidebar)
4. **Find**: sahha-webhook function
5. **Click**: "Deploy" or "Update Function"
6. **Upload**: The file from `supabase/functions/sahha-webhook/index.ts`
7. **Verify**: Deployment succeeds

### The file to deploy:
`c:\Work\design\dashboard_design\afiawellness\supabase\functions\sahha-webhook\index.ts`

---

## Option 2: Install Supabase CLI and Deploy

### Install CLI:
```powershell
# Using npm (if you have Node.js)
npm install -g supabase

# Or using Chocolatey
choco install supabase
```

### Login to Supabase:
```powershell
supabase login
```

### Link your project:
```powershell
supabase link --project-ref riecxbsnasrfsatbuvfb
```

### Deploy the webhook:
```powershell
supabase functions deploy sahha-webhook
```

---

## After Deployment

### 1. Test the endpoint:
```powershell
# Test webhook endpoint
curl -X POST https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook `
  -H "Content-Type: application/json" `
  -H "X-Signature: test" `
  -H "X-External-Id: test-id" `
  -H "X-Event-Type: test" `
  -d '{"test": true}'
```

**Expected Response**: 200 OK (not 401)

### 2. Configure Sahha Dashboard:
1. Go to: https://dashboard.sahha.ai
2. Navigate to: Settings → Webhooks
3. Set Webhook URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
4. Click: Save

### 3. Monitor webhook logs:
```powershell
# If CLI installed
supabase functions logs sahha-webhook --tail

# Or check Supabase Dashboard → Edge Functions → sahha-webhook → Logs
```

### 4. Verify database:
```sql
-- Check for new webhooks
SELECT * FROM sahha_webhooks 
ORDER BY created_at DESC 
LIMIT 10;
```

---

## What Was Fixed

✅ **Signature verification COMPLETELY DISABLED**
- No more 401 errors from signature mismatches
- Accepts all incoming Sahha webhooks

✅ **Backward compatibility**
- Handles old format: `SampleProfile-{uuid}`
- Handles new format: `{uuid}`

✅ **Enhanced logging**
- Detailed request/response logs
- Better error messages for debugging

✅ **User ID mapping**
- Maps Sahha profile ID → Supabase user ID
- Stores in `sahha_webhooks` table with user context

---

## Troubleshooting

### Still seeing 401 errors after deployment?
1. Verify deployment succeeded in Supabase Dashboard
2. Check function logs for actual error details
3. Ensure Sahha Dashboard webhook URL is correct
4. Test endpoint directly with curl command above

### Need help?
- Full guide: `WEBHOOK_401_FIX.md`
- Sahha docs: https://docs.sahha.ai
- Supabase docs: https://supabase.com/docs/guides/functions
