# Sahha Webhook Deployment Steps

## Step 1: Login to Supabase CLI
```powershell
supabase login
```

## Step 2: Link Your Project
```powershell
# Replace with your project reference ID from Supabase dashboard
supabase link --project-ref riecxbsnasrfsatbuvfb
```

## Step 3: Deploy the Webhook Function
```powershell
supabase functions deploy sahha-webhook --no-verify-jwt
```

## Step 4: Set Environment Variables
```powershell
# Set your webhook secret (get this from Sahha dashboard)
supabase secrets set SAHHA_WEBHOOK_SECRET=your_secret_key_here
```

## Step 5: Get Your Webhook URL
After deployment, your webhook URL will be:
```
https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
```

## Step 6: Configure in Sahha Dashboard
1. Go to https://app.sahha.ai/dashboard/webhooks
2. Click "Add Webhook"
3. Enter URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
4. Select events: All events
5. Save

## Step 7: Test the Webhook
You can test by sending a sample request:

```powershell
$headers = @{
    "X-External-Id" = "SampleProfile-7f1f5c5ef-4dd6-4a66-8064-c5020466a455"
    "X-Event-Type" = "test.event"
    "X-Signature" = "test"
    "Content-Type" = "application/json"
}

$body = @{
    test = "data"
    timestamp = [DateTime]::UtcNow.ToString("o")
} | ConvertTo-Json

Invoke-RestMethod -Method POST -Uri "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook" -Headers $headers -Body $body
```

## Troubleshooting

### Check Function Logs
```powershell
supabase functions serve sahha-webhook
```

Or in Supabase Dashboard:
- Go to Edge Functions
- Click on sahha-webhook
- Click Logs tab

### Check Database Table
Make sure `sahha_webhooks` table exists:
1. Go to Supabase Dashboard → SQL Editor
2. Run the script from: `sql/sahha_webhooks_table.sql`

### Verify Environment Variables
```powershell
supabase secrets list
```

## Expected Response
When webhook works correctly, you should see:
- Status: 200 OK
- Response: `{"received": true, "eventType": "...", "externalId": "...", "timestamp": "..."}`
- Entry in `sahha_webhooks` table in Supabase
