# ðŸ”„ Sahha Webhook & Data Flow - CORRECT Implementation

> âš ï¸ **IMPORTANT**: This document describes the WORKING solution after fixing the 404 errors.

## âŒ What Was Wrong (404 Error)

The previous approach tried to manually trigger webhooks via a non-existent endpoint:
```dart
// âŒ WRONG - This endpoint doesn't exist!
POST https://sandbox-api.sahha.ai/api/v1/analyze/insights/ID
// Result: 404 Not Found
```

**Problem**: Sahha SDK doesn't have an `/analyze/insights/` endpoint.

---

## âœ… Correct Implementation (Working Now)

### 1. **Direct Fetch Approach** ([sahha_service.dart](lib/shared/services/sahha_service.dart))

**Current Working Code**:
```dart
// âœ… CORRECT: Direct fetch using SDK methods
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

### 2. **Home Screen FAB Button** ([home_screen.dart](lib/features/dashboard/view/home_screen.dart))

**Current Implementation** (âœ… Correct):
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
      const SnackBar(content: Text('âœ“ Health data fetched and loaded')),
    );
  },
  child: Icon(Icons.cloud_download),
)
```

**Icon**: `Icons.cloud_download` (direct fetch)

---

## ðŸ“Š Complete Working Flow

```
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                  1. USER CLICKS FETCH BUTTON                         â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                    Flutter App (AfiaWellness)                        â”‚
â”‚  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â” â”‚
â”‚  â”‚ SahhaService.fetchAndSaveAll()                                 â”‚ â”‚
â”‚  â”‚                                                                 â”‚ â”‚
â”‚  â”‚ âœ“ Uses SDK methods (getScores, getBiomarkers, getStats)       â”‚ â”‚
â”‚  â”‚ âœ“ Fetches last 7 days of health data                          â”‚ â”‚
â”‚  â”‚ âœ“ Stores in Supabase database tables:                         â”‚ â”‚
â”‚  â”‚   - sahha_score                                                â”‚ â”‚
â”‚  â”‚   - sahha_biomarkers                                           â”‚ â”‚
â”‚  â”‚   - sahha_stats                                                â”‚ â”‚
â”‚  â”‚   - sahha_activity                                             â”‚ â”‚
â”‚  â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜ â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                  2. DATA STORED IN DATABASE                          â”‚
â”‚                                                                       â”‚
â”‚  Table: sahha_score                                                  â”‚
â”‚  - user_id: 8ba41a43-867a-4bd6-a308-7645c4a319d6 (Supabase UUID)   â”‚
â”‚  - score_type: activity                                              â”‚
â”‚  - score_value: 85                                                   â”‚
â”‚  - fetched_at: 2026-03-03 10:30:00                                  â”‚
â”‚                                                                       â”‚
â”‚  Table: sahha_biomarkers                                             â”‚
â”‚  - user_id: 8ba41a43-867a-4bd6-a308-7645c4a319d6                    â”‚
â”‚  - category: sleep                                                   â”‚
â”‚  - biomarker_type: sleep_duration                                    â”‚
â”‚  - biomarker_value: 7.5                                              â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                  3. UI UPDATES IMMEDIATELY                           â”‚
â”‚                                                                       â”‚
â”‚  provider.loadSahhaData()                                            â”‚
â”‚  - Fetches from database                                             â”‚
â”‚  - Updates UI with latest health scores                              â”‚
â”‚  - Shows success message                                             â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
```

---

## ðŸ”„ Optional: Passive Webhooks (Background Updates)

Sahha can send webhooks automatically when new data is available:

```
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚              SAHHA BACKEND (Automatic Processing)                    â”‚
â”‚                                                                       â”‚
â”‚  - Sahha processes health data in background                         â”‚
â”‚  - When new scores/biomarkers ready â†’ sends webhook                  â”‚
â”‚                                                                       â”‚
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚               Supabase Edge Function: sahha-webhook                  â”‚
â”‚  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â” â”‚
â”‚  â”‚ 1. Receives webhook from Sahha                                  â”‚ â”‚
â”‚  â”‚    Headers:                                                     â”‚ â”‚
â”‚  â”‚      X-Signature: <hmac>                                        â”‚ â”‚
â”‚  â”‚      X-External-Id: user123                                     â”‚ â”‚
â”‚  â”‚      X-Event-Type: ScoreCreatedIntegrationEvent                â”‚ â”‚
â”‚  â”‚                                                                 â”‚ â”‚
â”‚  â”‚ 2. Verifies signature (optional)                                â”‚ â”‚
â”‚  â”‚ 3. Stores in sahha_webhooks table                               â”‚ â”‚
â”‚  â”‚ 4. Queues in bigquery_queue table â—„â”€â”€â”€ NEW!                    â”‚ â”‚
â”‚  â”‚ 5. Returns 200 OK immediately (<100ms)                          â”‚ â”‚
â”‚  â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜ â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â”‚ 5. Data queued
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                    Database: bigquery_queue Table                    â”‚
â”‚                                                                       â”‚
â”‚  id         | 9c82a631-a182-4bcb-a3c0-76f5aeca7bca                  â”‚
â”‚  status     | pending                                                â”‚
â”‚  event_type | ScoreCreatedIntegrationEvent                          â”‚
â”‚  external_id| user123                                                â”‚
â”‚  payload    | { scores: [...], biomarkers: [...] }                  â”‚
â”‚  retry_count| 0                                                      â”‚
â”‚  created_at | 2026-03-03 09:58:53                                     â”‚
â”‚                                                                       â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â”‚ 6. Cron job triggers worker (every minute)
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚           Supabase Edge Function: bigquery-worker                    â”‚
â”‚  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â” â”‚
â”‚  â”‚ 1. Acquires global lock (ensures serial processing)            â”‚ â”‚
â”‚  â”‚ 2. Fetches batch (5 jobs) from bigquery_queue                   â”‚ â”‚
â”‚  â”‚ 3. For each job:                                                â”‚ â”‚
â”‚  â”‚    a. Query BigQuery (optional - customize this)                â”‚ â”‚
â”‚  â”‚    b. Process webhook data                                      â”‚ â”‚
â”‚  â”‚    c. Store in sahha_score, sahha_biomarkers, etc.             â”‚ â”‚
â”‚  â”‚    d. Mark job as completed                                    â”‚ â”‚
â”‚  â”‚    e. Delay 500ms (rate limiting)                               â”‚ â”‚
â”‚  â”‚ 4. Delay 2 seconds between batches                             â”‚ â”‚
â”‚  â”‚ 5. Release lock                                                 â”‚ â”‚
â”‚  â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜ â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â”‚ 7. Data stored
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                    Database: Sahha Tables                            â”‚
â”‚                                                                       â”‚
â”‚  sahha_score:                                                        â”‚
â”‚    - user_id: user123                                                â”‚
â”‚    - score_type: activity                                            â”‚
â”‚    - score_value: 85                                                 â”‚
â”‚    - fetched_at: 2026-03-03 09:59:10                                â”‚
â”‚                                                                       â”‚
â”‚  sahha_biomarkers:                                                   â”‚
â”‚    - user_id: user123                                                â”‚
â”‚    - category: sleep                                                 â”‚
â”‚    - biomarker_type: sleep_duration                                  â”‚
â”‚    - biomarker_value: 7.5                                            â”‚
â”‚                                                                       â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â”‚ 8. App polls for updates
                              â”‚    (after 10s delay)
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                    Flutter App (AfiaWellness)                        â”‚
â”‚  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â” â”‚
â”‚  â”‚ provider.loadSahhaData()                                        â”‚ â”‚
â”‚  â”‚                                                                 â”‚ â”‚
â”‚  â”‚ SELECT * FROM sahha_score                                       â”‚ â”‚
â”‚  â”‚ WHERE user_id = 'user123'                                       â”‚ â”‚
â”‚  â”‚ ORDER BY fetched_at DESC                                        â”‚ â”‚
â”‚  â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜ â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                              â”‚
                              â”‚ 9. Data rendered
                              â–¼
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚                       Home Screen (UI)                               â”‚
â”‚                                                                       â”‚
â”‚  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”        â”‚
â”‚  â”‚  Activity Score: 85 â†‘                                    â”‚        â”‚
â”‚  â”‚  Sleep Quality: 7.5 hours                                â”‚        â”‚
â”‚  â”‚  Wellbeing: Good                                         â”‚        â”‚
â”‚  â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜        â”‚
â”‚                                                                       â”‚
â”‚  [âœ“ Analysis complete!]  â† Snackbar shows                           â”‚
â”‚                                                                       â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
```

---

## ðŸ”‘ Key Differences

### âŒ Old Flow (Direct API - Wrong)
```
App â†’ Direct Sahha API GET â†’ Database â†’ UI
     (Slow, NOT webhook-based)
```

### âœ… New Flow (Webhook-Based - Correct)
```
App â†’ Trigger Analyze â†’ Sahha Processing â†’ Webhook â†’ Queue â†’ Worker â†’ Database â†’ UI
     (Async, scalable, prevents rate limits)
```

---

## ðŸ“ What Happens When User Clicks "Analyze" Button

### Step-by-Step Timeline:

**T=0s**: User clicks FAB button
- `triggerAnalyzeInsights()` called
- POST request sent to Sahha
- Sahha returns 202 Accepted immediately
- User sees: "âœ“ Analysis triggered!"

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

## ðŸ› ï¸ Implementation Checklist

### âœ… Completed:
- [x] Added `triggerAnalyzeInsights()` to SahhaService
- [x] Updated home screen FAB to use webhook flow
- [x] Created BigQuery queue infrastructure
- [x] Created webhook handler (sahha-webhook)
- [x] Created background worker (bigquery-worker)

### â³ Required Next Steps:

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
   - Go to Sahha Dashboard â†’ Settings â†’ Webhooks
   - Add webhook URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`
   - Select events: `ScoreCreatedIntegrationEvent`, `BiomarkerCreatedIntegrationEvent`, etc.
   - Copy webhook secret â†’ Set as `SAHHA_WEBHOOK_SECRET` in Supabase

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

## ðŸŽ¯ Benefits of Webhook-Based Flow

1. **âœ… Prevents BigQuery Rate Limits**
   - Serial processing (one query at a time)
   - Rate limiting (delays between queries)
   - No concurrent reads

2. **âœ… Asynchronous Processing**
   - App doesn't wait for Sahha
   - User gets immediate feedback
   - Processing happens in background

3. **âœ… Automatic Retry**
   - Failed jobs retry with exponential backoff
   - Eventual consistency guaranteed
   - Dead letter queue for permanent failures

4. **âœ… Scalable**
   - Can handle high volumes
   - Queue prevents overload
   - Worker processes at controlled rate

5. **âœ… Observable**
   - Track status in database
   - Monitor queue statistics
   - View worker logs

---

## ðŸ“Š Monitoring Queries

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

## ðŸ†˜ Troubleshooting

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

## ðŸ“š Further Reading

- [BIGQUERY_DEPLOYMENT_GUIDE.md](BIGQUERY_DEPLOYMENT_GUIDE.md) - Complete deployment guide
- [BIGQUERY_QUICK_REFERENCE.md](BIGQUERY_QUICK_REFERENCE.md) - Command reference
- [SAHHA_WEBHOOKS_GUIDE.md](SAHHA_WEBHOOKS_GUIDE.md) - Webhook documentation

---

**Summary**: User click karta hai â†’ App Sahha ko trigger karta hai â†’ Sahha webhook bhejta hai â†’ Queue mein jata hai â†’ Worker process karta hai â†’ Database mein save hota hai â†’ App UI update hota hai. Simple! ðŸš€
