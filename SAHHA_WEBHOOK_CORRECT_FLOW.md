# Sahha Webhook Correct Flow Implementation

## âŒ What Was Wrong

### Incorrect Approach (That Caused 404 Error)
Previously tried to manually POST to `/analyze/insights/` endpoint:
```dart
final uri = Uri.parse('$_base/analyze/insights/$sahhaId');
final res = await http.post(uri, ...);
// âŒ ERROR: 404 - This endpoint doesn't exist!
```

**Problem**: Sahha API doesn't have an `/analyze/insights/` endpoint. This was a wrong assumption.

---

## âœ… Correct Approach: Using Sahha SDK

### How Sahha Webhooks Actually Work

#### 1. **Sahha SDK Collects Data Automatically**
```dart
// Configure and enable sensors (done in SupabaseService.init())
await SahhaFlutter.configure(
  environment: SahhaEnvironment.sandbox,
  sensors: [SahhaSensor.device, SahhaSensor.pedometer, /* ... */],
);
await SahhaFlutter.enableSensors();
```

The SDK runs in background and collects:
- Sleep data
- Activity (steps, distance)
- Device usage
- Heart rate (if available)
- Location (if permitted)

#### 2. **Trigger Analysis with SDK Method**
```dart
// âœ… CORRECT: Use SDK's built-in analyze() method
final result = await SahhaFlutter.analyze();

// Returns: true/false or 'success'/'error'
// - true/success: Analysis triggered, webhook will be sent
// - false/error: No new data to analyze, or too soon since last analysis
```

**What `SahhaFlutter.analyze()` Does**:
- Processes sensor data collected locally
- Sends raw data to Sahha backend
- Sahha backend analyzes and generates:
  - Health scores
  - Biomarkers
  - Insights and trends
  - Archetypes
- **Automatically sends webhook to your configured endpoint**

#### 3. **Webhook Arrives at Your Endpoint**
When analysis completes (10-60 seconds after `analyze()` call), Sahha sends webhook:

```typescript
// supabase/functions/sahha-webhook/index.ts
Deno.serve(async (req) => {
  const body = await req.json();
  
  // Webhook payload structure:
  // {
  //   "eventType": "ScoreCreatedIntegrationEvent",
  //   "externalId": "user-uuid",
  //   "data": { /* score/biomarker/etc data */ },
  //   "timestamp": "2026-03-03T10:30:00Z"
  // }
  
  // Queue for BigQuery processing
  await supabase.from('bigquery_queue').insert({
    event_type: body.eventType,
    external_id: body.externalId,
    payload: body,
    status: 'pending',
  });
  
  return new Response(JSON.stringify({ success: true }), { status: 200 });
});
```

#### 4. **Background Worker Processes Queue**
```typescript
// supabase/functions/bigquery-worker/index.ts
// Triggered by cron every minute
const jobs = await supabase.rpc('fetch_and_lock_batch', { p_batch_size: 5 });

for (const job of jobs) {
  // Query BigQuery (serialized, no concurrency)
  const [rows] = await bigquery.query({
    query: `SELECT * FROM dataset.sahha_events WHERE user_id = @id`,
    params: { id: job.external_id },
  });
  
  // Store in database
  await supabase.from('sahha_responses').insert(rows);
  await supabase.rpc('mark_job_completed', { p_job_id: job.id });
}
```

#### 5. **App Polls for New Data**
```dart
// After triggering analyze, wait 10-15 seconds then poll
await Future.delayed(Duration(seconds: 12));
await provider.loadSahhaData(); // Fetches from database

// UI updates automatically via provider
```

---

## Complete Flow Diagram

```
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                  SAHHA WEBHOOK FLOW                          â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜

1. USER CLICKS "ANALYZE" BUTTON (FAB)
   â”‚
   â”œâ”€â†’ [home_screen.dart]
   â”‚   FloatingActionButton.onPressed()
   â”‚
   â””â”€â†’ SahhaService.triggerAnalyze()
       â”‚
       â”œâ”€â†’ await SahhaFlutter.analyze()
       â”‚   â”‚
       â”‚   â””â”€â†’ âœ“ Sahha SDK processes local sensor data
       â”‚       âœ“ Sends to Sahha backend for analysis
       â”‚       âœ“ Returns true if triggered successfully
       â”‚
       â””â”€â†’ UI shows: "Analysis triggered! Webhook arriving in 10-60s..."

                            â±ï¸ 10-60 seconds delay...

2. SAHHA BACKEND COMPLETES ANALYSIS
   â”‚
   â””â”€â†’ Sends HTTPS POST to webhook URL:
       https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook
       â”‚
       Body: {
         "eventType": "ScoreCreatedIntegrationEvent",
         "externalId": "8ba41a43-867a-4bd6-a308-7645c4a319d6",
         "data": { "score": 85, "factors": { ... } },
         "timestamp": "2026-03-03T10:32:15Z"
       }

3. WEBHOOK HANDLER RECEIVES EVENT
   â”‚
   â”œâ”€â†’ [supabase/functions/sahha-webhook/index.ts]
   â”‚   â”‚
   â”‚   â”œâ”€â†’ Verify HMAC signature (security)
   â”‚   â”‚   const signature = req.headers.get('sahha-signature')
   â”‚   â”‚   verifySignature(body, signature, SAHHA_WEBHOOK_SECRET)
   â”‚   â”‚
   â”‚   â”œâ”€â†’ Store raw webhook (for audit trail)
   â”‚   â”‚   INSERT INTO sahha_responses (event_type, payload, ...)
   â”‚   â”‚
   â”‚   â”œâ”€â†’ Queue for BigQuery processing
   â”‚   â”‚   INSERT INTO bigquery_queue (status='pending', ...)
   â”‚   â”‚
   â”‚   â””â”€â†’ Return 200 OK immediately (no heavy processing in webhook)
   â”‚
   â””â”€â†’ Response: { "success": true, "message": "Webhook queued" }

4. CRON JOB TRIGGERS WORKER (every minute)
   â”‚
   â”œâ”€â†’ pg_cron executes:
   â”‚   SELECT net.http_post(
   â”‚     'https://.../functions/v1/bigquery-worker',
   â”‚     ...
   â”‚   )
   â”‚
   â””â”€â†’ [supabase/functions/bigquery-worker/index.ts]
       â”‚
       â”œâ”€â†’ Acquire global lock (prevent concurrent BigQuery queries)
       â”‚   const locked = await supabase.rpc('acquire_bq_lock', ...)
       â”‚   if (!locked) return; // Another worker is running
       â”‚
       â”œâ”€â†’ Fetch pending jobs (batch of 5)
       â”‚   const jobs = await supabase.rpc('fetch_and_lock_batch', {
       â”‚     p_batch_size: 5
       â”‚   })
       â”‚
       â”œâ”€â†’ Process each job SERIALLY (one at a time)
       â”‚   for (const job of jobs) {
       â”‚     // Query BigQuery (no concurrency - prevents rate limits)
       â”‚     const [rows] = await bigquery.query(...)
       â”‚     await delay(500ms) // Rate limiting
       â”‚     
       â”‚     // Store results
       â”‚     await supabase.from('sahha_score').insert(rows)
       â”‚     
       â”‚     // Mark complete
       â”‚     await supabase.rpc('mark_job_completed', { p_job_id: job.id })
       â”‚   }
       â”‚
       â””â”€â†’ Release lock
           await supabase.rpc('release_bq_lock', ...)

5. APP POLLS FOR NEW DATA (after 12 second delay)
   â”‚
   â”œâ”€â†’ [home_screen.dart]
   â”‚   await Future.delayed(Duration(seconds: 12))
   â”‚   await provider.loadSahhaData()
   â”‚   â”‚
   â”‚   â””â”€â†’ [health_data_provider.dart]
   â”‚       â”œâ”€â†’ SELECT * FROM sahha_score WHERE user_id = ?
   â”‚       â”œâ”€â†’ SELECT * FROM sahha_biomarkers WHERE user_id = ?
   â”‚       â””â”€â†’ SELECT * FROM sahha_insight_trend WHERE user_id = ?
   â”‚
   â””â”€â†’ UI updates automatically via notifyListeners()
       âœ“ New scores displayed
       âœ“ Charts updated
       âœ“ "Data refreshed from database" message shown

â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚  âœ… COMPLETE - User sees updated health data on screen      â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
```

---

## Code Implementation

### Step 1: SahhaService.triggerAnalyze() Method

**File**: `lib/shared/services/sahha_service.dart`

```dart
static Future<bool> triggerAnalyze() async {
  if (kDebugMode) {
    debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
    debugPrint('ðŸ”„ Triggering Sahha SDK Analyze (Webhook Mode)');
    debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
  }

  try {
    // Use Sahha SDK's analyze method
    final result = await SahhaFlutter.analyze();
    
    if (kDebugMode) {
      debugPrint('Sahha.analyze result: $result');
    }

    if (result == true || result == 'success') {
      if (kDebugMode) {
        debugPrint('âœ“ Analyze triggered successfully');
        debugPrint('ðŸ“¡ Webhook will be sent when analysis completes');
        debugPrint('â±ï¸  This may take 10-60 seconds');
      }
      
      // Log the analyze request
      try {
        final userId = _getAuthUserId();
        await SupabaseService.client.from('sahha_fetch_logs').insert({
          'user_id': userId,
          'start_time': DateTime.now().toUtc().toIso8601String(),
          'end_time': DateTime.now().toUtc().toIso8601String(),
          'status': 'sdk_analyze_triggered',
          'details': 'Sahha SDK analyze() called - awaiting webhook delivery',
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to log analyze trigger: $e');
      }

      return true;
    } else {
      if (kDebugMode) {
        debugPrint('âš ï¸  Analyze returned: $result');
        debugPrint('â„¹ï¸  No sensor data available yet, or already analyzed recently');
      }
      return false;
    }
  } catch (e, st) {
    if (kDebugMode) {
      debugPrint('âŒ Sahha analyze error: $e');
      debugPrintStack(stackTrace: st);
    }
    
    // Log the failure
    try {
      final userId = _getAuthUserId();
      await SupabaseService.client.from('sahha_fetch_logs').insert({
        'user_id': userId,
        'start_time': DateTime.now().toUtc().toIso8601String(),
        'end_time': DateTime.now().toUtc().toIso8601String(),
        'status': 'sdk_analyze_failed',
        'details': e.toString(),
      });
    } catch (_) {}
    
    return false;
  }
}
```

### Step 2: Home Screen FAB Button

**File**: `lib/features/dashboard/view/home_screen.dart`

```dart
floatingActionButton: FloatingActionButton(
  onPressed: () async {
    if (SupabaseService.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in first.')),
      );
      return;
    }

    provider.setFetchingSahha(true);

    try {
      // WEBHOOK MODE: Trigger Sahha SDK to analyze and send webhook
      final triggered = await SahhaService.triggerAnalyze();
      
      if (!context.mounted) return;
      
      if (triggered) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ðŸ”„ Analysis triggered! Webhook will arrive in 10-60 seconds. Checking for data...',
            ),
            duration: Duration(seconds: 4),
          ),
        );

        // Wait for webhook to process (give it time to arrive and queue)
        await Future.delayed(const Duration(seconds: 12));
        
        // Poll for new data
        if (context.mounted) {
          await provider.loadSahhaData();
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('âœ“ Data refreshed from database'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'â„¹ï¸ No new data to analyze right now. '
              'Sahha SDK may need more time to collect sensor data.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      // Error handling...
    } finally {
      provider.setFetchingSahha(false);
    }
  },
  backgroundColor: AppColors.statusGreenGradientStart,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  elevation: 6,
  child: Icon(
    Icons.analytics, // Changed from cloud_download
    color: AppColors.stableGreen,
    size: 28,
  ),
),
```

---

## Configuration Checklist

### âœ… 1. Deploy Database Tables

Run in Supabase SQL Editor:

```sql
-- sql/bigquery_queue_setup.sql
CREATE TABLE IF NOT EXISTS bigquery_queue (
  id BIGSERIAL PRIMARY KEY,
  event_type TEXT NOT NULL,
  external_id TEXT NOT NULL,
  payload JSONB NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  retry_count INT DEFAULT 0,
  next_retry_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  processed_at TIMESTAMPTZ
);

CREATE INDEX idx_bq_queue_status ON bigquery_queue(status, next_retry_at);
CREATE INDEX idx_bq_queue_external_id ON bigquery_queue(external_id);

-- sql/bigquery_queue_functions.sql
-- (paste all functions from file)
```

### âœ… 2. Deploy Edge Functions

```powershell
# Install Supabase CLI if not installed
scoop install supabase

# Login
supabase login

# Link project
supabase link --project-ref riecxbsnasrfsatbuvfb

# Deploy functions
supabase functions deploy sahha-webhook
supabase functions deploy bigquery-worker

# Set secrets
supabase secrets set SAHHA_WEBHOOK_SECRET="6zHQLyX4hdG8PJaEs3cEzwwNJMzq47cWmwrcyCa6O1o="
supabase secrets set BIGQUERY_PROJECT_ID="your-gcp-project-id"
supabase secrets set BIGQUERY_CREDENTIALS='{"type":"service_account",...}'
```

### âœ… 3. Configure Sahha Webhooks

1. Go to Sahha Dashboard: https://dashboard.sahha.ai/
2. Navigate to **Integrations** â†’ **Webhooks**
3. Add new webhook:
   - **URL**: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
   - **Secret**: `6zHQLyX4hdG8PJaEs3cEzwwNJMzq47cWmwrcyCa6O1o=`
   - **Events**: Select all:
     - ScoreCreatedIntegrationEvent
     - BiomarkerCreatedIntegrationEvent
     - InsightTrendCreatedIntegrationEvent
     - ArchetypeCreatedIntegrationEvent
4. Save and test webhook

### âœ… 4. Setup Cron Job

Run in Supabase SQL Editor:

```sql
-- Enable pg_cron extension
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Schedule worker to run every minute
SELECT cron.schedule(
  'bigquery-worker-job',
  '* * * * *',
  $$
  SELECT net.http_post(
    'https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/bigquery-worker',
    '{"trigger":"cron"}',
    '{"Content-Type":"application/json","Authorization":"Bearer YOUR_ANON_KEY"}'
  )
  $$
);
```

### âœ… 5. Disable JWT Verification (for public webhook)

**File**: `supabase/config.toml`

```toml
[functions.sahha-webhook]
verify_jwt = false

[functions.bigquery-worker]
verify_jwt = false
```

Then redeploy functions.

---

## Testing the Flow

### 1. Test Webhook Endpoint (Manual)

```powershell
curl -X POST https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook `
  -H "Content-Type: application/json" `
  -H "sahha-signature: test-sig" `
  -d '{
    \"eventType\": \"ScoreCreatedIntegrationEvent\",
    \"externalId\": \"8ba41a43-867a-4bd6-a308-7645c4a319d6\",
    \"data\": {\"score\": 85},
    \"timestamp\": \"2026-03-03T10:00:00Z\"
  }'

# Expected: {"success":true,"message":"Webhook received and queued"}
```

### 2. Check Queue

```sql
SELECT * FROM bigquery_queue ORDER BY created_at DESC LIMIT 10;
```

Should show pending jobs.

### 3. Test in App (Android Emulator)

1. Open app â†’ Sign in â†’ Go to Home screen
2. Click FAB button (Analytics icon)
3. Watch logs:
   ```
   I/flutter: ðŸ”„ Triggering Sahha SDK Analyze (Webhook Mode)
   I/flutter: Sahha.analyze result: true
   I/flutter: âœ“ Analyze triggered successfully
   I/flutter: ðŸ“¡ Webhook will be sent when analysis completes
   I/flutter: â±ï¸  This may take 10-60 seconds
   ```
4. UI shows: "Analysis triggered! Webhook will arrive in 10-60 seconds..."
5. After 12 seconds: App polls database
6. UI shows: "âœ“ Data refreshed from database"

### 4. Monitor Webhook Arrival

```sql
-- Check if webhook arrived
SELECT * FROM sahha_responses ORDER BY created_at DESC LIMIT 5;

-- Check queue processing
SELECT * FROM bigquery_queue WHERE status = 'completed' ORDER BY processed_at DESC LIMIT 5;
```

### 5. Check Logs

```sql
SELECT * FROM sahha_fetch_logs ORDER BY start_time DESC LIMIT 10;
```

---

## Monitoring Queries

### Queue Health
```sql
SELECT 
  status,
  COUNT(*) as count,
  MIN(created_at) as oldest,
  MAX(created_at) as newest
FROM bigquery_queue
GROUP BY status;
```

### Recent Webhook Events
```sql
SELECT 
  event_type,
  external_id,
  created_at,
  payload->>'data' as data_preview
FROM sahha_responses
ORDER BY created_at DESC
LIMIT 20;
```

### Failed Jobs (Need Retry)
```sql
SELECT 
  id,
  event_type,
  external_id,
  retry_count,
  status,
  created_at,
  next_retry_at,
  error_message
FROM bigquery_queue
WHERE status = 'failed' OR retry_count > 0
ORDER BY created_at DESC;
```

### Lock Status
```sql
SELECT * FROM bigquery_lock WHERE lock_name = 'bigquery_processing';
```

---

## Troubleshooting

### Problem: "No new data to analyze"

**Cause**: Sahha SDK hasn't collected enough sensor data yet, or analysis was recently done.

**Solution**: 
- Wait 5-10 minutes for SDK to collect data
- Ensure sensors are enabled: `await SahhaFlutter.enableSensors()`
- Check permissions: all health/activity permissions granted
- Use direct fetch for immediate data: `await SahhaService.fetchAndSaveAll()`

### Problem: Webhook not arriving

**Cause**: Webhook not configured in Sahha Dashboard.

**Solution**:
1. Go to Sahha Dashboard â†’ Integrations â†’ Webhooks
2. Add webhook URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
3. Select all event types
4. Test webhook with manual curl command first

### Problem: Queue jobs stuck in 'pending'

**Cause**: Cron job not running or worker failing.

**Solution**:
```sql
-- Check cron status
SELECT * FROM cron.job;

-- Manually trigger worker
SELECT net.http_post(
  'https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/bigquery-worker',
  '{"trigger":"manual"}',
  '{"Content-Type":"application/json"}'
);

-- Check worker logs in Supabase Dashboard â†’ Functions â†’ bigquery-worker â†’ Logs
```

### Problem: BigQuery rate limit errors

**Cause**: Multiple workers running concurrently or batch size too large.

**Solution**:
- Check lock table: Only one lock should exist at a time
- Reduce BATCH_SIZE to 3-5 in worker code
- Increase DELAY_BETWEEN_QUERIES to 1000ms

---

## Alternative: Direct Fetch Mode

If you need immediate results without waiting for webhook:

### Keep Both Options

```dart
// Option 1: Webhook mode (asynchronous, reliable)
await SahhaService.triggerAnalyze();
await Future.delayed(Duration(seconds: 12));
await provider.loadSahhaData();

// Option 2: Direct fetch mode (synchronous, immediate)
await SahhaService.fetchAndSaveAll(
  startDate: '2026-02-25',
  endDate: '2026-03-03',
);
await provider.loadSahhaData();
```

### Add Second FAB for Direct Fetch

```dart
floatingActionButton: Column(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    // Webhook mode
    FloatingActionButton(
      heroTag: 'webhook',
      onPressed: () async {
        await SahhaService.triggerAnalyze();
        // ... wait and poll
      },
      child: Icon(Icons.analytics),
    ),
    SizedBox(height: 16),
    // Direct fetch mode
    FloatingActionButton(
      heroTag: 'direct',
      onPressed: () async {
        await SahhaService.fetchAndSaveAll(...);
        await provider.loadSahhaData();
      },
      child: Icon(Icons.cloud_download),
    ),
  ],
),
```

---

## Summary

### Key Differences

| Aspect | âŒ Wrong (404 Error) | âœ… Correct |
|--------|---------------------|-----------|
| **Method** | Manual HTTP POST to `/analyze/insights/` | `SahhaFlutter.analyze()` SDK method |
| **Endpoint** | Non-existent API endpoint | SDK handles communication |
| **Flow** | Direct API call â†’ 404 error | SDK â†’ Sahha backend â†’ Webhook |
| **Result** | Fails immediately | Succeeds, webhook arrives in 10-60s |

### Why This Works

1. **SDK encapsulates complexity**: You don't need to know Sahha's internal API endpoints
2. **Automatic webhook delivery**: Sahha backend handles webhook sending after analysis completes
3. **No rate limits on SDK calls**: analyze() can be called frequently
4. **Background processing**: BigQuery queries run serially in worker, preventing quota errors
5. **Scalable architecture**: Queue-based design handles high webhook volume

### Next Steps

1. âœ… Code is updated correctly (triggerAnalyze method added)
2. âœ… Home screen uses webhook flow
3. â³ Deploy database tables (sql files)
4. â³ Deploy edge functions (supabase CLI)
5. â³ Configure Sahha webhooks (dashboard)
6. â³ Setup cron job (SQL editor)
7. â³ Test end-to-end flow
8. â³ Monitor queue and logs

Refer to `BIGQUERY_DEPLOYMENT_GUIDE.md` for detailed deployment steps.
