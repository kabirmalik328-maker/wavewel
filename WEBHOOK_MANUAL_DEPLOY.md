# Sahha Webhook Manual Deployment (Supabase Dashboard)

## Problem
Webhook running hai lekin response nahi aa raha kyunki Edge Function code deploy nahi hai.

## Solution: Manual Dashboard Deployment

### Step 1: Supabase Dashboard me Edge Function Deploy karein

1. **Supabase Dashboard open karein:**
   - Go to: https://app.supabase.com/project/riecxbsnasrfsatbuvfb
   - Click on "Edge Functions" in left sidebar

2. **New Function create karein:**
   - Click "Create a new function"
   - Name: `sahha-webhook`
   - Click "Create function"

3. **Code copy karein:**
   - Open file: `supabase/functions/sahha-webhook/index.ts`
   - Copy ALL the code from that file
   - Paste it in the function editor in dashboard
   - Click "Deploy"

### Step 2: Environment Variables Set karein

1. **Function Settings me jao:**
   - Click on your `sahha-webhook` function
   - Click "Settings" tab

2. **Add Secret:**
   - Click "Add a new secret"
   - Name: `SAHHA_WEBHOOK_SECRET`
   - Value: Get from Sahha Dashboard (https://app.sahha.ai/dashboard/webhooks)
   - Click "Add"

### Step 3: Webhook URL Copy karein

Your webhook URL is:
```
https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
```

### Step 4: Sahha Dashboard me Configure karein

1. **Sahha Dashboard open karein:**
   - Go to: https://app.sahha.ai/dashboard/webhooks

2. **Current webhook edit karein (ya naya add karein):**
   - Click on "Afia Wellness Webhook" (jo already hai)
   - Update URL to: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
   - Make sure "Status" is "Active"
   - Save

### Step 5: Database Table Check karein

1. **SQL Editor me jao:**
   - Supabase Dashboard → SQL Editor
   - Click "New query"

2. **Check if `sahha_webhooks` table exists:**
   ```sql
   SELECT * FROM sahha_webhooks LIMIT 1;
   ```

3. **Agar table nahi hai to create karein:**
   - Open file: `sql/sahha_webhooks_table.sql`
   - Copy sari SQL code
   - Paste in SQL Editor
   - Click "Run"

### Step 6: Test karein

#### Test Method 1: Manual API Call

PowerShell me ye command run karein:

```powershell
$headers = @{
    "X-External-Id" = "SampleProfile-7f1f5c5ef-4dd6-4a66-8064-c5020466a455"
    "X-Event-Type" = "test.event"
    "X-Signature" = "dummy_signature_for_test"
    "Content-Type" = "application/json"
}

$body = @{
    test_data = "Hello from PowerShell"
    timestamp = (Get-Date).ToString("o")
    profile_id = "SampleProfile-7f1f5c5ef-4dd6-4a66-8064-c5020466a455"
} | ConvertTo-Json

Invoke-RestMethod -Method POST -Uri "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook" -Headers $headers -Body $body -Verbose
```

#### Test Method 2: Sahha Dashboard Test

1. Sahha Dashboard me jao
2. Your webhook pe click karein
3. "Send test event" button click karein
4. Event select karein aur send karein

### Step 7: Check Logs

#### Function Logs:
1. Supabase Dashboard → Edge Functions
2. Click "sahha-webhook"
3. Click "Logs" tab
4. Refresh karein

#### Database Logs:
```sql
SELECT * FROM sahha_webhooks ORDER BY created_at DESC LIMIT 10;
```

## Expected Result

Jab webhook correctly work karega:

✅ **Supabase Webhook Logs me dikhega:**
- "Received webhook request"
- "Signature verified" (agar SAHHA_WEBHOOK_SECRET set hai)
- "Webhook stored successfully"

✅ **Dashboard me dikhega:**
- Successful deliveries: 1 (ya zyada)
- Status: 200 OK

✅ **Database me entry hogi:**
```sql
SELECT 
    id,
    event_type,
    external_id,
    created_at,
    processed
FROM sahha_webhooks 
ORDER BY created_at DESC 
LIMIT 5;
```

## Troubleshooting

### Agar 400 Error aaye:
- Headers check karein (X-External-Id, X-Event-Type, X-Signature zaroori hain)

### Agar 401 Error aaye:
- Signature verification fail ho raha hai
- SAHHA_WEBHOOK_SECRET check karein

### Agar 500 Error aaye:
- Database table check karein (`sahha_webhooks`)
- Function logs check karein

### Agar koi response nahi aata:
- Function deploy hua hai ya nahi check karein
- URL sahi hai ya nahi verify karein
- Edge Function ke logs dekho

## Alternative: CLI Installation (Future use ke liye)

Agar aap future me CLI use karna chahein:

### Option 1: Download Direct
1. Go to: https://github.com/supabase/cli/releases
2. Download latest Windows version
3. Extract aur PATH me add karein

### Option 2: Via PowerShell
```powershell
# Install scoop first
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
irm get.scoop.sh | iex

# Then install supabase
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase
```

Phir deploy kar sakte hain:
```powershell
supabase login
supabase link --project-ref riecxbsnasrfsatbuvfb
supabase functions deploy sahha-webhook --no-verify-jwt
```
