# BigQuery Rate Limit Solution - Quick Reference

## 🚀 Quick Start Commands

```powershell
# 1. Deploy SQL
supabase db execute --file sql/bigquery_queue_setup.sql
supabase db execute --file sql/bigquery_queue_functions.sql

# 2. Set secrets
supabase secrets set BIGQUERY_PROJECT_ID=your-project-id
supabase secrets set BIGQUERY_CREDENTIALS='{"type":"service_account",...}'

# 3. Deploy functions
supabase functions deploy sahha-webhook
supabase functions deploy bigquery-worker

# 4. Test
curl -X POST https://YOUR-PROJECT.supabase.co/functions/v1/sahha-webhook -H "Content-Type: application/json" -H "X-Signature: test" -H "X-External-Id: test" -H "X-Event-Type: test" -d '{"test":true}'
```

---

## 📊 Monitoring Queries

### Queue Status
```sql
SELECT * FROM get_queue_stats();
```

### Pending Jobs
```sql
SELECT COUNT(*) as pending_count 
FROM bigquery_queue 
WHERE status = 'pending';
```

### Failed Jobs (last hour)
```sql
SELECT * FROM bigquery_queue 
WHERE status = 'failed' 
  AND created_at > NOW() - INTERVAL '1 hour'
ORDER BY created_at DESC;
```

### Processing Rate
```sql
SELECT 
  DATE_TRUNC('hour', processed_at) as hour,
  COUNT(*) as completed,
  AVG(EXTRACT(EPOCH FROM (processed_at - created_at))) as avg_duration_seconds
FROM bigquery_queue
WHERE status = 'completed'
  AND processed_at > NOW() - INTERVAL '24 hours'
GROUP BY hour
ORDER BY hour DESC;
```

---

## 🔧 Common Operations

### Manually Trigger Worker
```powershell
curl -X POST https://YOUR-PROJECT.supabase.co/functions/v1/bigquery-worker
```

### Reset Failed Jobs
```sql
UPDATE bigquery_queue 
SET status = 'pending', retry_count = 0, next_retry_at = NOW() 
WHERE status = 'failed' AND created_at > NOW() - INTERVAL '1 hour';
```

### Release Stuck Lock
```sql
UPDATE bigquery_lock 
SET locked_by = NULL, locked_at = NULL, expires_at = NULL 
WHERE lock_name = 'global_bq_lock';
```

### Cleanup Old Jobs
```sql
SELECT cleanup_old_jobs(7); -- Delete completed jobs older than 7 days
```

### Pause Processing
```sql
-- Prevent new jobs from being processed
UPDATE bigquery_lock 
SET locked_by = 'PAUSED', expires_at = NOW() + INTERVAL '1 hour' 
WHERE lock_name = 'global_bq_lock';
```

### Resume Processing
```sql
-- Resume normal processing
UPDATE bigquery_lock 
SET locked_by = NULL, locked_at = NULL, expires_at = NULL 
WHERE lock_name = 'global_bq_lock';
```

---

## 🎯 Configuration Tuning

### Conservative (Safest)
```typescript
const BATCH_SIZE = 5
const DELAY_BETWEEN_BATCHES_MS = 2000
const DELAY_BETWEEN_QUERIES_MS = 500
```

### Moderate
```typescript
const BATCH_SIZE = 10
const DELAY_BETWEEN_BATCHES_MS = 1000
const DELAY_BETWEEN_QUERIES_MS = 300
```

### Aggressive (Higher Risk)
```typescript
const BATCH_SIZE = 20
const DELAY_BETWEEN_BATCHES_MS = 500
const DELAY_BETWEEN_QUERIES_MS = 100
```

---

## 🐛 Troubleshooting

### Worker Not Processing

**Check lock status:**
```sql
SELECT * FROM bigquery_lock;
```

**Check cron job:**
```sql
SELECT * FROM cron.job WHERE jobname = 'bigquery-worker-every-minute';
SELECT * FROM cron.job_run_details ORDER BY start_time DESC LIMIT 5;
```

**Check worker logs:**
```powershell
supabase functions logs bigquery-worker --tail
```

### High Failure Rate

**Find common errors:**
```sql
SELECT error_message, COUNT(*) 
FROM bigquery_queue 
WHERE status = 'failed' 
GROUP BY error_message 
ORDER BY COUNT(*) DESC;
```

**Check BigQuery quota:**
```sql
-- If seeing "quota exceeded", increase delays:
-- DELAY_BETWEEN_BATCHES_MS = 3000 (3 seconds)
-- DELAY_BETWEEN_QUERIES_MS = 1000 (1 second)
```

### Jobs Stuck in Processing

**Find stuck jobs:**
```sql
SELECT * FROM bigquery_queue
WHERE status = 'processing'
  AND created_at < NOW() - INTERVAL '10 minutes';
```

**Reset to pending:**
```sql
UPDATE bigquery_queue 
SET status = 'pending', next_retry_at = NOW() 
WHERE status = 'processing' 
  AND created_at < NOW() - INTERVAL '10 minutes';
```

---

## 📈 Performance Metrics

### Average Processing Time
```sql
SELECT 
  AVG(EXTRACT(EPOCH FROM (processed_at - created_at))) as avg_seconds,
  MIN(EXTRACT(EPOCH FROM (processed_at - created_at))) as min_seconds,
  MAX(EXTRACT(EPOCH FROM (processed_at - created_at))) as max_seconds
FROM bigquery_queue
WHERE status = 'completed'
  AND processed_at > NOW() - INTERVAL '24 hours';
```

### Success Rate
```sql
SELECT 
  status,
  COUNT(*) as count,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percentage
FROM bigquery_queue
WHERE created_at > NOW() - INTERVAL '24 hours'
GROUP BY status;
```

### Retry Distribution
```sql
SELECT 
  retry_count,
  COUNT(*) as job_count
FROM bigquery_queue
WHERE status = 'completed'
  AND processed_at > NOW() - INTERVAL '24 hours'
GROUP BY retry_count
ORDER BY retry_count;
```

---

## 🔐 Environment Variables

Required in Supabase Edge Functions:

| Variable | Description | Example |
|----------|-------------|---------|
| `SUPABASE_URL` | Auto-set by Supabase | `https://xxx.supabase.co` |
| `SUPABASE_SERVICE_ROLE_KEY` | Auto-set by Supabase | `eyJ...` |
| `SAHHA_WEBHOOK_SECRET` | Optional signature verification | `6zHQL...` |
| `BIGQUERY_PROJECT_ID` | GCP project ID | `my-project-123` |
| `BIGQUERY_CREDENTIALS` | Service account JSON (as string) | `{"type":"service_account"...}` |

---

## 📝 File Structure

```
supabase/
  functions/
    sahha-webhook/
      index.ts          # Updated to queue BigQuery jobs
    bigquery-worker/
      index.ts          # Processes queue, calls BigQuery
sql/
  bigquery_queue_setup.sql       # Tables and indexes
  bigquery_queue_functions.sql   # Helper functions
BIGQUERY_DEPLOYMENT_GUIDE.md     # Full deployment guide
BIGQUERY_QUICK_REFERENCE.md      # This file
```

---

## 🎬 Workflow Diagram

```
┌─────────────────┐
│  Sahha Webhook  │
│   (incoming)    │
└────────┬────────┘
         │ 1. Store in sahha_webhooks
         │ 2. Queue in bigquery_queue
         │ 3. Return 200 immediately
         ▼
┌─────────────────┐
│ bigquery_queue  │ ◄── Cron triggers worker every minute
│  (pending jobs) │
└────────┬────────┘
         │ Worker fetches batch (5 jobs)
         │ Acquires global lock
         ▼
┌─────────────────┐
│ BigQuery Worker │
│ (serial, 1 at a │
│   time)         │
└────────┬────────┘
         │ Execute ONE query at a time
         │ 500ms delay between queries
         │ 2s delay between batches
         ▼
┌─────────────────┐
│   BigQuery API  │
│  (no concurrent │
│    requests)    │
└─────────────────┘
```

---

## ✅ Production Checklist

Daily:
- [ ] Check queue stats: `SELECT * FROM get_queue_stats()`
- [ ] View failed jobs: Check if any permanent failures need attention

Weekly:
- [ ] Run cleanup: `SELECT cleanup_old_jobs(7)`
- [ ] Review performance metrics
- [ ] Check cron job history

Monthly:
- [ ] Review BigQuery quota usage in GCP Console
- [ ] Optimize query if needed
- [ ] Archive old logs

---

## 🆘 Emergency Contacts

**If BigQuery quota is still exceeded:**
1. Increase delays in `bigquery-worker/index.ts`
2. Reduce `BATCH_SIZE` to 3
3. Pause processing temporarily (see "Pause Processing" above)
4. Request quota increase from Google Cloud

**If queue is growing too large:**
1. Check worker logs for errors
2. Verify cron is running
3. Manually trigger worker multiple times
4. Consider temporarily increasing `BATCH_SIZE`
