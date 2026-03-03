# BigQuery Rate Limit Solution - Deployment Guide

## Overview

This solution prevents BigQuery `jobRateLimitExceeded` errors by implementing a queue-based architecture that serializes BigQuery operations, processes them in small batches, and includes retry logic with exponential backoff.

## Architecture

```
Webhook (sahha-webhook) 
    ↓ (instant response)
    ↓ writes to
BigQuery Queue Table
    ↓ (processed by)
Background Worker (bigquery-worker - runs every minute)
    ↓ (serialized, batched)
BigQuery API (one query at a time)
```

### Key Features

✅ **Prevents Concurrent Reads**: Global lock ensures only ONE worker runs at a time  
✅ **Batch Processing**: Processes 5 jobs at a time with delays  
✅ **Exponential Backoff**: Automatic retries with increasing delays  
✅ **Fast Webhook Response**: Returns 200 in <100ms, processing happens async  
✅ **Production Safe**: Handles failures gracefully, dead letter queue for permanent failures  

---

## Step 1: Database Setup

### 1.1 Run SQL Scripts

Execute these SQL scripts in your Supabase SQL editor (in order):

```bash
# 1. Create tables
sql/bigquery_queue_setup.sql

# 2. Create functions
sql/bigquery_queue_functions.sql
```

**Via Supabase Dashboard:**
1. Go to https://supabase.com/dashboard/project/YOUR_PROJECT/sql
2. Paste contents of `sql/bigquery_queue_setup.sql`
3. Click "Run"
4. Repeat for `sql/bigquery_queue_functions.sql`

**Via Supabase CLI:**
```powershell
supabase db execute --file sql/bigquery_queue_setup.sql
supabase db execute --file sql/bigquery_queue_functions.sql
```

### 1.2 Verify Tables Created

```sql
-- Check tables exist
SELECT table_name 
FROM information_schema.tables 
WHERE table_name IN ('bigquery_queue', 'bigquery_lock');

-- Check functions exist
SELECT routine_name 
FROM information_schema.routines 
WHERE routine_name LIKE '%bq%';
```

---

## Step 2: Configure BigQuery Credentials

### 2.1 Get BigQuery Service Account Key

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your project
3. Navigate to **IAM & Admin > Service Accounts**
4. Create service account (or use existing)
5. Grant roles:
   - `BigQuery Data Viewer`
   - `BigQuery Job User`
6. Create JSON key and download

### 2.2 Set Environment Variables

**Option A: Via Supabase Dashboard**
1. Go to Project Settings > Edge Functions
2. Add secrets:
   - `BIGQUERY_PROJECT_ID` = `your-gcp-project-id`
   - `BIGQUERY_CREDENTIALS` = `{"type":"service_account","project_id":"..."}` (entire JSON)

**Option B: Via Supabase CLI**
```powershell
# Set BigQuery project ID
supabase secrets set BIGQUERY_PROJECT_ID=your-project-id

# Set credentials (entire JSON as one line)
supabase secrets set BIGQUERY_CREDENTIALS='{"type":"service_account","project_id":"your-project","private_key_id":"...","private_key":"-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n","client_email":"...","client_id":"...","auth_uri":"...","token_uri":"...","auth_provider_x509_cert_url":"...","client_x509_cert_url":"..."}'
```

---

## Step 3: Deploy Edge Functions

### 3.1 Deploy Functions

```powershell
# Deploy updated webhook (now queues BigQuery jobs)
supabase functions deploy sahha-webhook

# Deploy new BigQuery worker
supabase functions deploy bigquery-worker
```

### 3.2 Verify Deployment

```powershell
# List deployed functions
supabase functions list

# Test webhook (should return 200 and queue job)
curl -X POST https://YOUR-PROJECT.supabase.co/functions/v1/sahha-webhook `
  -H "Content-Type: application/json" `
  -H "X-Signature: test" `
  -H "X-External-Id: test-user-123" `
  -H "X-Event-Type: test" `
  -d '{"test": true}'

# Manually trigger worker
curl https://YOUR-PROJECT.supabase.co/functions/v1/bigquery-worker
```

---

## Step 4: Configure Cron Schedule

### 4.1 Enable Scheduled Functions

**Via Supabase Dashboard:**
1. Go to **Database > Functions**
2. Enable `pg_cron` extension if not already enabled

### 4.2 Create Cron Job

Run this SQL:

```sql
-- Create cron job to run worker every minute
SELECT cron.schedule(
  'bigquery-worker-every-minute',
  '* * * * *', -- Every minute
  $$
  SELECT net.http_post(
    url := 'https://YOUR-PROJECT.supabase.co/functions/v1/bigquery-worker',
    headers := '{"Content-Type": "application/json", "Authorization": "Bearer YOUR-SERVICE-ROLE-KEY"}'::jsonb
  ) AS request_id;
  $$
);
```

**Replace:**
- `YOUR-PROJECT` with your Supabase project ref
- `YOUR-SERVICE-ROLE-KEY` with your service role key (from Project Settings > API)

### 4.3 Verify Cron Job

```sql
-- List cron jobs
SELECT * FROM cron.job;

-- View cron job runs
SELECT * FROM cron.job_run_details 
ORDER BY start_time DESC 
LIMIT 10;
```

---

## Step 5: Customize BigQuery Logic

### 5.1 Edit Worker Function

Open `supabase/functions/bigquery-worker/index.ts` and find:

```typescript
// ========================================================================
// CUSTOMIZE THIS SECTION FOR YOUR USE CASE
// ========================================================================
```

Replace the example query with your actual BigQuery logic:

```typescript
// Example: Update query to match your dataset
const query = `
  SELECT 
    user_id,
    event_name,
    event_timestamp
  FROM \`${BIGQUERY_PROJECT_ID}.your_dataset.your_table\`
  WHERE user_id = @externalId
  LIMIT 100
`

const options = {
  query: query,
  params: { externalId: item.external_id },
  location: 'US', // Change to your dataset location (US, EU, etc.)
  maxResults: 100
}
```

### 5.2 Process Results

Add your custom logic after the query:

```typescript
if (rows.length > 0) {
  // Example: Store in Supabase
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
  
  await supabase.from('your_analytics_table').insert(
    rows.map(row => ({
      user_id: row.user_id,
      event_name: row.event_name,
      synced_at: new Date().toISOString()
    }))
  )
}
```

### 5.3 Redeploy

```powershell
supabase functions deploy bigquery-worker
```

---

## Step 6: Monitoring & Troubleshooting

### 6.1 Monitor Queue

```sql
-- Get queue statistics
SELECT * FROM get_queue_stats();

-- View pending jobs
SELECT * FROM bigquery_queue 
WHERE status = 'pending' 
ORDER BY created_at 
LIMIT 10;

-- View failed jobs (need attention)
SELECT * FROM bigquery_queue 
WHERE status = 'failed' 
ORDER BY created_at DESC 
LIMIT 10;

-- Check for stuck jobs (processing too long)
SELECT * FROM bigquery_queue
WHERE status = 'processing'
  AND created_at < NOW() - INTERVAL '10 minutes';
```

### 6.2 View Worker Logs

**Via Supabase Dashboard:**
1. Go to **Edge Functions > bigquery-worker > Logs**
2. Check for errors or processing info

**Via CLI:**
```powershell
supabase functions logs bigquery-worker
```

### 6.3 Common Issues

**Issue: Jobs not processing**
```sql
-- Check if lock is stuck
SELECT * FROM bigquery_lock;

-- Manually release lock if needed
UPDATE bigquery_lock 
SET locked_by = NULL, locked_at = NULL, expires_at = NULL 
WHERE lock_name = 'global_bq_lock';
```

**Issue: Too many failed jobs**
```sql
-- Check recent errors
SELECT 
  error_message, 
  COUNT(*) as count 
FROM bigquery_queue 
WHERE status = 'failed' 
GROUP BY error_message;

-- Reset failed jobs to retry
UPDATE bigquery_queue 
SET status = 'pending', retry_count = 0, next_retry_at = NOW() 
WHERE status = 'failed' 
  AND created_at > NOW() - INTERVAL '1 hour';
```

### 6.4 Cleanup Old Jobs

Run periodically to clean up completed jobs:

```sql
-- Delete completed jobs older than 7 days
SELECT cleanup_old_jobs(7);
```

---

## Configuration Options

### Adjust Processing Speed

Edit `supabase/functions/bigquery-worker/index.ts`:

```typescript
const BATCH_SIZE = 5                    // Jobs per batch (increase for faster processing)
const DELAY_BETWEEN_BATCHES_MS = 2000   // Delay between batches (decrease to speed up)
const DELAY_BETWEEN_QUERIES_MS = 500    // Delay between queries (decrease to speed up)
```

**Recommendations:**
- **Conservative** (safest): `BATCH_SIZE=5, DELAY=2000ms`
- **Moderate**: `BATCH_SIZE=10, DELAY=1000ms`
- **Aggressive** (risk of rate limits): `BATCH_SIZE=20, DELAY=500ms`

### Adjust Retry Strategy

Edit `sql/bigquery_queue_functions.sql`:

```sql
-- Change max retries (default: 5)
ALTER TABLE bigquery_queue 
ALTER COLUMN max_retries SET DEFAULT 3;

-- Change exponential backoff formula in mark_job_failed function
-- Current: 2^retry_count seconds (2, 4, 8, 16, 32...)
-- Alternative: retry_count * 60 seconds (60, 120, 180...)
```

---

## Testing

### Test 1: Create Test Job

```sql
-- Insert test job
INSERT INTO bigquery_queue (event_type, external_id, payload, status, next_retry_at)
VALUES ('test', 'test-user-123', '{"test": true}'::jsonb, 'pending', NOW());

-- Check it was queued
SELECT * FROM bigquery_queue WHERE external_id = 'test-user-123';
```

### Test 2: Trigger Worker Manually

```powershell
# Trigger worker via HTTP
curl -X POST https://YOUR-PROJECT.supabase.co/functions/v1/bigquery-worker `
  -H "Authorization: Bearer YOUR-SERVICE-ROLE-KEY"
```

### Test 3: Verify Processing

```sql
-- Check job status (should be 'completed' or 'failed')
SELECT * FROM bigquery_queue WHERE external_id = 'test-user-123';
```

### Test 4: Simulate Webhook

```powershell
# Send test webhook
curl -X POST https://YOUR-PROJECT.supabase.co/functions/v1/sahha-webhook `
  -H "Content-Type: application/json" `
  -H "X-Signature: test" `
  -H "X-External-Id: webhook-test-456" `
  -H "X-Event-Type: analysis_complete" `
  -d '{"score": 85, "category": "mental_health"}'

# Verify queued
SELECT * FROM bigquery_queue WHERE external_id = 'webhook-test-456';
```

---

## Production Checklist

- [ ] Database tables created (`bigquery_queue`, `bigquery_lock`)
- [ ] Database functions created (6 functions)
- [ ] BigQuery credentials configured
- [ ] Edge functions deployed (`sahha-webhook`, `bigquery-worker`)
- [ ] Cron job scheduled (every minute)
- [ ] Worker customized with your BigQuery logic
- [ ] Tested with sample webhook
- [ ] Monitoring queries saved
- [ ] Cleanup job scheduled (weekly)

---

## Why This Prevents Rate Limit Errors

1. **Serial Execution**: Global lock ensures only 1 worker runs → only 1 BigQuery query at a time
2. **Batch Limiting**: Small batches (5 jobs) reduce query concurrency
3. **Delays**: 2-second delays between batches spread load over time
4. **Retry Spreading**: Failed jobs retry after exponential delay, not immediately
5. **No Webhook Blocking**: Webhook returns immediately, never blocks on BigQuery

**Result**: BigQuery sees slow, steady stream of queries instead of concurrent spikes.

---

## Support & Next Steps

### If You Need Help

1. Check worker logs: `supabase functions logs bigquery-worker`
2. Check queue stats: `SELECT * FROM get_queue_stats()`
3. Review failed jobs: `SELECT * FROM bigquery_queue WHERE status = 'failed'`

### Scaling Further

If you still hit rate limits:
- Increase delays between queries (e.g., 1000ms instead of 500ms)
- Reduce batch size (e.g., 3 instead of 5)
- Request BigQuery quota increase from Google Cloud

### Optional Enhancements

- Add Slack/email notifications for failed jobs
- Create dashboard for queue metrics
- Add priority field for urgent jobs
- Implement job deduplication by external_id
