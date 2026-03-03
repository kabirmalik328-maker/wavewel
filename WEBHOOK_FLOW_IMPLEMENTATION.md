# 🔄 Sahha Webhook & Data Flow - CORRECT Implementation

> ⚠️ **IMPORTANT**: This document describes the WORKING solution after fixing the 404 errors.

## ❌ What Was Wrong (404 Error)

The previous approach tried to manually trigger webhooks via a non-existent endpoint:
```dart
// ❌ WRONG - This endpoint doesn't exist!
POST https://sandbox-api.sahha.ai/api/v1/analyze/insights/ID
// Result: 404 Not Found
```

**Problem**: Sahha SDK doesn't have an `/analyze/insights/` endpoint.

---

## ✅ Correct Implementation (Working Now)

### 1. **Direct Fetch Approach** ([sahha_service.dart](lib/core/services/sahha_service.dart))

**Current Working Code**:
```dart
// ✅ CORRECT: Direct fetch using SDK methods
await SahhaService.fetchAndSaveAll(
  startDate: '2026-02-25',
  endDate: '2026-03-03',
);
```

This uses actual SDK methods:
- `SahhaFlutter.getScores()`
- `SahhaFlutter.getBiomarkers()`
- `SahhaFlutter.getStats()`
- Stores directly in database

---

### 2. **Home Screen FAB Button** ([home_screen.dart](lib/features/home/view/home_screen.dart))

**Current Implementation** (✅ Correct):
```dart
FloatingActionButton(
  onPressed: () async {
    // Direct fetch for immediate results
    await SahhaService.fetchAndSaveAll(
      startDate: fmt(start),
      endDate: fmt(end),
    );
    
    await provider.loadSahhaData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✓ Health data fetched and loaded')),
    );
  },
  child: Icon(Icons.cloud_download),
)
```

**Icon**: `Icons.cloud_download` (direct fetch)

---

## 📊 Complete Working Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                  1. USER CLICKS FETCH BUTTON                         │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Flutter App (AfiaWellness)                        │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ SahhaService.fetchAndSaveAll()                                 │ │
│  │                                                                 │ │
│  │ ✓ Uses SDK methods (getScores, getBiomarkers, getStats)       │ │
│  │ ✓ Fetches last 7 days of health data                          │ │
│  │ ✓ Stores in Supabase database tables:                         │ │
│  │   - sahha_score                                                │ │
│  │   - sahha_biomarkers                                           │ │
│  │   - sahha_stats                                                │ │
│  │   - sahha_activity                                             │ │
│  └────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  2. DATA STORED IN DATABASE                          │
│                                                                       │
│  Table: sahha_score                                                  │
│  - user_id: 8ba41a43-867a-4bd6-a308-7645c4a319d6 (Supabase UUID)   │
│  - score_type: activity                                              │
│  - score_value: 85                                                   │
│  - fetched_at: 2026-03-03 10:30:00                                  │
│                                                                       │
│  Table: sahha_biomarkers                                             │
│  - user_id: 8ba41a43-867a-4bd6-a308-7645c4a319d6                    │
│  - category: sleep                                                   │
│  - biomarker_type: sleep_duration                                    │
│  - biomarker_value: 7.5                                              │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  3. UI UPDATES IMMEDIATELY                           │
│                                                                       │
│  provider.loadSahhaData()                                            │
│  - Fetches from database                                             │
│  - Updates UI with latest health scores                              │
│  - Shows success message                                             │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Optional: Passive Webhooks (Background Updates)

Sahha can send webhooks automatically when new data is available:

```
┌─────────────────────────────────────────────────────────────────────┐
│              SAHHA BACKEND (Automatic Processing)                    │
│                                                                       │
│  - Sahha processes health data in background                         │
│  - When new scores/biomarkers ready → sends webhook                  │
│                                                                       │
┌─────────────────────────────────────────────────────────────────────┐
│               Supabase Edge Function: sahha-webhook                  │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ 1. Receives webhook from Sahha                                  │ │
│  │    Headers:                                                     │ │
│  │      X-Signature: <hmac>                                        │ │
│  │      X-External-Id: user123                                     │ │
│  │      X-Event-Type: ScoreCreatedIntegrationEvent                │ │
│  │                                                                 │ │
│  │ 2. Verifies signature (optional)                                │ │
│  │ 3. Stores in sahha_webhooks table                               │ │
│  │ 4. Queues in bigquery_queue table ◄─── NEW!                    │ │
│  │ 5. Returns 200 OK immediately (<100ms)                          │ │
│  └────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ 5. Data queued
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Database: bigquery_queue Table                    │
│                                                                       │
│  id         | 9c82a631-a182-4bcb-a3c0-76f5aeca7bca                  │
│  status     | pending                                                │
│  event_type | ScoreCreatedIntegrationEvent                          │
│  external_id| user123                                                │
│  payload    | { scores: [...], biomarkers: [...] }                  │
│  retry_count| 0                                                      │
│  created_at | 2026-03-03 09:58:53                                     │
│                                                                       │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ 6. Cron job triggers worker (every minute)
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│           Supabase Edge Function: bigquery-worker                    │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ 1. Acquires global lock (ensures serial processing)            │ │
│  │ 2. Fetches batch (5 jobs) from bigquery_queue                   │ │
│  │ 3. For each job:                                                │ │
│  │    a. Query BigQuery (optional - customize this)                │ │
│  │    b. Process webhook data                                      │ │
│  │    c. Store in sahha_score, sahha_biomarkers, etc.             │ │
│  │    d. Mark job as completed                                    │ │
│  │    e. Delay 500ms (rate limiting)                               │ │
│  │ 4. Delay 2 seconds between batches                             │ │
│  │ 5. Release lock                                                 │ │
│  └────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ 7. Data stored
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Database: Sahha Tables                            │
│                                                                       │
│  sahha_score:                                                        │
│    - user_id: user123                                                │
│    - score_type: activity                                            │
│    - score_value: 85                                                 │
│    - fetched_at: 2026-03-03 09:59:10                                │
│                                                                       │
│  sahha_biomarkers:                                                   │
│    - user_id: user123                                                │
│    - category: sleep                                                 │
│    - biomarker_type: sleep_duration                                  │
│    - biomarker_value: 7.5                                            │
│                                                                       │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ 8. App polls for updates
                              │    (after 10s delay)
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    Flutter App (AfiaWellness)                        │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ provider.loadSahhaData()                                        │ │
│  │                                                                 │ │
│  │ SELECT * FROM sahha_score                                       │ │
│  │ WHERE user_id = 'user123'                                       │ │
│  │ ORDER BY fetched_at DESC                                        │ │
│  └────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ 9. Data rendered
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                       Home Screen (UI)                               │
│                                                                       │
│  ┌─────────────────────────────────────────────────────────┐        │
│  │  Activity Score: 85 ↑                                    │        │
│  │  Sleep Quality: 7.5 hours                                │        │
│  │  Wellbeing: Good                                         │        │
│  └─────────────────────────────────────────────────────────┘        │
│                                                                       │
│  [✓ Analysis complete!]  ← Snackbar shows                           │
│                                                                       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🔑 Key Differences

### ❌ Old Flow (Direct API - Wrong)
```
App → Direct Sahha API GET → Database → UI
     (Slow, NOT webhook-based)
```

### ✅ New Flow (Webhook-Based - Correct)
```
App → Trigger Analyze → Sahha Processing → Webhook → Queue → Worker → Database → UI
     (Async, scalable, prevents rate limits)
```

---

## 📝 What Happens When User Clicks "Analyze" Button

### Step-by-Step Timeline:

**T=0s**: User clicks FAB button
- `triggerAnalyzeInsights()` called
- POST request sent to Sahha
- Sahha returns 202 Accepted immediately
- User sees: "✓ Analysis triggered!"

**T=5-30s**: Sahha processes data
- Sahha runs analysis on health data
- Prepares webhook payload
- Sends webhook to your endpoint

**T=30s**: Webhook received
- `sahha-webhook` function receives POST
- Verifies signature
- Stores in `sahha_webhooks` table
- Queues in `bigquery_queue` table
- Returns 200 OK

**T=60s**: Worker processes queue
- `bigquery-worker` runs (cron every minute)
- Fetches pending jobs from queue
- Processes webhook data
- Stores in `sahha_score`, `sahha_biomarkers`, etc.
- Marks jobs as completed

**T=70s**: App updates UI
- App polls for new data (after 10s delay)
- `provider.loadSahhaData()` fetches latest
- Home screen renders updated health scores

---

## 🛠️ Implementation Checklist

### ✅ Completed:
- [x] Added `triggerAnalyzeInsights()` to SahhaService
- [x] Updated home screen FAB to use webhook flow
- [x] Created BigQuery queue infrastructure
- [x] Created webhook handler (sahha-webhook)
- [x] Created background worker (bigquery-worker)

### ⏳ Required Next Steps:

1. **Deploy Database Tables**
   ```sql
   -- Run in Supabase SQL Editor
   sql/bigquery_queue_setup.sql
   sql/bigquery_queue_functions.sql
   ```

2. **Deploy Edge Functions**
   ```powershell
   supabase functions deploy sahha-webhook
   supabase functions deploy bigquery-worker
   ```

3. **Configure Webhook in Sahha Dashboard**
   - Go to Sahha Dashboard → Settings → Webhooks
   - Add webhook URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
   - Select events: `ScoreCreatedIntegrationEvent`, `BiomarkerCreatedIntegrationEvent`, etc.
   - Copy webhook secret → Set as `SAHHA_WEBHOOK_SECRET` in Supabase

4. **Setup Cron Job**
   ```sql
   SELECT cron.schedule(
     'bigquery-worker-every-minute',
     '* * * * *',
     $$SELECT net.http_post(
       url := '

https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/bigquery-worker',
       headers := '{"Content-Type": "application/json"}'::jsonb
     ) AS request_id;$$
   );
   ```

5. **Test the Flow**
   ```powershell
   # 1. Click "Analyze" button in app
   # 2. Check webhook logs
   # 3. Check queue: SELECT * FROM bigquery_queue;
   # 4. Watch worker process: SELECT * FROM get_queue_stats();
   # 5. Verify data: SELECT * FROM sahha_score LIMIT 10;
   ```

---

## 🎯 Benefits of Webhook-Based Flow

1. **✅ Prevents BigQuery Rate Limits**
   - Serial processing (one query at a time)
   - Rate limiting (delays between queries)
   - No concurrent reads

2. **✅ Asynchronous Processing**
   - App doesn't wait for Sahha
   - User gets immediate feedback
   - Processing happens in background

3. **✅ Automatic Retry**
   - Failed jobs retry with exponential backoff
   - Eventual consistency guaranteed
   - Dead letter queue for permanent failures

4. **✅ Scalable**
   - Can handle high volumes
   - Queue prevents overload
   - Worker processes at controlled rate

5. **✅ Observable**
   - Track status in database
   - Monitor queue statistics
   - View worker logs

---

## 📊 Monitoring Queries

```sql
-- Check if webhook was received
SELECT * FROM sahha_webhooks 
WHERE external_id = 'your-user-id' 
ORDER BY created_at DESC;

-- Check queue status
SELECT * FROM bigquery_queue 
WHERE external_id = 'your-user-id'
ORDER BY created_at DESC;

-- Check if data was stored
SELECT * FROM sahha_score 
WHERE user_id = 'your-user-id' 
ORDER BY fetched_at DESC;

-- Overall health check
SELECT * FROM get_processing_health();

-- Queue statistics
SELECT * FROM queue_dashboard;
```

---

## 🆘 Troubleshooting

### Webhook not received?
1. Check Sahha Dashboard webhook configuration
2. Verify webhook URL is correct
3. Check sahha-webhook function logs
4. Test manually: `curl -X POST ...` (see earlier example)

### Queue not processing?
1. Check worker logs: `supabase functions logs bigquery-worker`
2. Verify cron job: `SELECT * FROM cron.job;`
3. Check lock status: `SELECT * FROM bigquery_lock;`
4. Manually trigger: `curl https://...bigquery-worker`

### Data not showing in app?
1. Check if data in database: `SELECT * FROM sahha_score;`
2. Verify user_id matches
3. Check provider.loadSahhaData() is called
4. Look for errors in app logs

---

## 📚 Further Reading

- [BIGQUERY_DEPLOYMENT_GUIDE.md](BIGQUERY_DEPLOYMENT_GUIDE.md) - Complete deployment guide
- [BIGQUERY_QUICK_REFERENCE.md](BIGQUERY_QUICK_REFERENCE.md) - Command reference
- [SAHHA_WEBHOOKS_GUIDE.md](SAHHA_WEBHOOKS_GUIDE.md) - Webhook documentation

---

**Summary**: User click karta hai → App Sahha ko trigger karta hai → Sahha webhook bhejta hai → Queue mein jata hai → Worker process karta hai → Database mein save hota hai → App UI update hota hai. Simple! 🚀
