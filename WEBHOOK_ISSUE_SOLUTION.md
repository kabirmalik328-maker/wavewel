# Webhook Issue - Solution Summary

## مسئلہ (Problem)

آپ کا Sahha webhook Supabase dashboard میں "Running" دکھا رہا ہے لیکن کوئی response نہیں آ رہا۔

Screenshot میں دیکھ سکتے ہیں:
- ✅ Status: Running
- ✅ Listening for: 119 events  
- ❌ Successful deliveries: 0
- ❌ Failed deliveries: 0
- ❌ Logs: "No results found"

## جڑ (Root Cause)

`supabase/functions/sahha-webhook/` folder **خالی تھا!**

Webhook configuration Supabase UI میں موجود ہے لیکن actual Edge Function code deploy نہیں ہوا تھا۔

## حل (Solution)

### ✅ کیا کیا گیا:

1. **Edge Function Code بنایا:**
   - File: `supabase/functions/sahha-webhook/index.ts`
   - Yeh function webhooks receive karega Sahha se
   - Signature verify karega
   - Data ko `sahha_webhooks` table میں store karega
   - 200 OK response return karega

2. **Configuration Files:**
   - `deno.json` - TypeScript settings
   - `import_map.json` - Dependencies

3. **Documentation:**
   - `WEBHOOK_MANUAL_DEPLOY.md` - مکمل deployment guide (اردو میں)
   - `test_webhook.ps1` - Testing script

### 📝 اگلے Steps:

#### Step 1: Database Table Check
```sql
-- Supabase Dashboard → SQL Editor میں یہ run کریں:
SELECT * FROM sahha_webhooks LIMIT 1;
```

اگر error آئے تو `sql/sahha_webhooks_table.sql` کی پوری code run کریں۔

#### Step 2: Edge Function Deploy

**Option A: Dashboard سے (آسان)**
1. https://app.supabase.com/project/riecxbsnasrfsatbuvfb → Edge Functions
2. "Create a new function" click کریں
3. Name: `sahha-webhook`
4. `supabase/functions/sahha-webhook/index.ts` کی code copy paste کریں
5. Deploy click کریں

**Option B: CLI سے (advanced)**
```powershell
# Pehle CLI install karein (WEBHOOK_MANUAL_DEPLOY.md dekhen)
supabase login
supabase link --project-ref riecxbsnasrfsatbuvfb
supabase functions deploy sahha-webhook --no-verify-jwt
```

#### Step 3: Environment Variable Set

1. Edge Functions → sahha-webhook → Settings
2. "Add a new secret"
3. Name: `SAHHA_WEBHOOK_SECRET`
4. Value: Sahha dashboard سے لیں
5. Save

#### Step 4: Sahha میں URL Update

1. https://app.sahha.ai/dashboard/webhooks
2. Webhook edit کریں
3. URL check/update:
   ```
   https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
   ```

#### Step 5: Test کریں

**PowerShell میں:**
```powershell
.\test_webhook.ps1
```

یا manually:
```powershell
$headers = @{
    "X-External-Id" = "SampleProfile-7f1f5c5ef-4dd6-4a66-8064-c5020466a455"
    "X-Event-Type" = "test.event"
    "X-Signature" = "test"
    "Content-Type" = "application/json"
}

$body = @{
    test = "data"
    timestamp = (Get-Date).ToString("o")
} | ConvertTo-Json

Invoke-RestMethod -Method POST `
  -Uri "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook" `
  -Headers $headers `
  -Body $body
```

### ✅ Success کا نشان:

اگر سب ٹھیک ہو گیا تو:

1. **PowerShell Response:**
   ```json
   {
     "received": true,
     "eventType": "test.event",
     "externalId": "SampleProfile-...",
     "timestamp": "2026-03-02T..."
   }
   ```

2. **Supabase Webhook Dashboard:**
   - Successful deliveries: 1 (یا زیادہ)
   - Logs میں entries دیکھیں گے

3. **Database:**
   ```sql
   SELECT * FROM sahha_webhooks ORDER BY created_at DESC LIMIT 5;
   ```
   میں data نظر آئے گا

### 🔍 Troubleshooting

| Error | وجہ | حل |
|-------|-----|-----|
| 404 Not Found | Function deploy نہیں ہوا | Deploy کریں (Step 2) |
| 400 Bad Request | Headers missing | Headers check کریں |
| 401 Unauthorized | Signature verification fail | SAHHA_WEBHOOK_SECRET check کریں |
| 500 Internal Error | Database table نہیں ہے | `sahha_webhooks` table بنائیں (Step 1) |
| کوئی response نہیں | Function نہیں چل رہا | Edge Function logs check کریں |

### 📚 مکمل Details

تفصیلی instructions کے لیے یہ files دیکھیں:

1. **WEBHOOK_MANUAL_DEPLOY.md** - Step-by-step deployment (اردو میں)
2. **WEBHOOK_DEPLOYMENT.md** - CLI deployment guide (English)
3. **SAHHA_WEBHOOKS_GUIDE.md** - Complete technical guide
4. **test_webhook.ps1** - Test کرنے کے لیے script

### 🎯 Quick Start

Fast track کے لیے:
```powershell
# 1. Test script run کریں
.\test_webhook.ps1

# Agar 404 error آئے تو function deploy کریں
# Dashboard method use کریں (WEBHOOK_MANUAL_DEPLOY.md)
```

## خلاصہ (Summary)

**مسئلہ:** Webhook code deploy نہیں تھا  
**حل:** Edge Function code بنایا اور deployment instructions دیے  
**Next:** Function deploy کریں اور test کریں  
**Result:** 200 OK response ملے گا اور data database میں save ہو جائے گا

---

کوئی problem ہو تو:
1. `WEBHOOK_MANUAL_DEPLOY.md` carefully پڑھیں
2. `test_webhook.ps1` run کریں اور error دیکھیں
3. Edge Function logs check کریں Supabase dashboard میں
