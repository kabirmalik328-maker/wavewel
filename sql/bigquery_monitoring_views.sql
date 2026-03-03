-- ============================================================================
-- BigQuery Queue Monitoring Dashboard Views
-- ============================================================================
-- Purpose: Create convenient views for monitoring the BigQuery queue
-- Usage: Run once to create views, then query them regularly
-- ============================================================================

-- ============================================================================
-- VIEW: queue_dashboard
-- Purpose: Overview of queue status for quick monitoring
-- ============================================================================
CREATE OR REPLACE VIEW queue_dashboard AS
SELECT 
  (SELECT COUNT(*) FROM bigquery_queue WHERE status = 'pending') as pending_jobs,
  (SELECT COUNT(*) FROM bigquery_queue WHERE status = 'processing') as processing_jobs,
  (SELECT COUNT(*) FROM bigquery_queue WHERE status = 'completed' 
   AND processed_at > NOW() - INTERVAL '1 hour') as completed_last_hour,
  (SELECT COUNT(*) FROM bigquery_queue WHERE status = 'failed') as failed_jobs,
  (SELECT locked_by FROM bigquery_lock WHERE lock_name = 'global_bq_lock') as current_worker,
  (SELECT locked_at FROM bigquery_lock WHERE lock_name = 'global_bq_lock') as lock_acquired_at,
  (SELECT expires_at FROM bigquery_lock WHERE lock_name = 'global_bq_lock') as lock_expires_at,
  (SELECT MIN(created_at) FROM bigquery_queue WHERE status = 'pending') as oldest_pending_job,
  (SELECT AVG(EXTRACT(EPOCH FROM (processed_at - created_at))) 
   FROM bigquery_queue 
   WHERE status = 'completed' 
   AND processed_at > NOW() - INTERVAL '1 hour') as avg_processing_time_seconds;

COMMENT ON VIEW queue_dashboard IS 'Quick overview of BigQuery queue status';

-- Usage: SELECT * FROM queue_dashboard;

-- ============================================================================
-- VIEW: failed_jobs_analysis
-- Purpose: Analyze failed jobs for troubleshooting
-- ============================================================================
CREATE OR REPLACE VIEW failed_jobs_analysis AS
SELECT 
  error_message,
  COUNT(*) as occurrence_count,
  MIN(created_at) as first_seen,
  MAX(created_at) as last_seen,
  ARRAY_AGG(external_id ORDER BY created_at DESC) FILTER (WHERE external_id IS NOT NULL) as affected_external_ids
FROM bigquery_queue
WHERE status = 'failed'
GROUP BY error_message
ORDER BY occurrence_count DESC;

COMMENT ON VIEW failed_jobs_analysis IS 'Analysis of failed jobs by error message';

-- Usage: SELECT * FROM failed_jobs_analysis;

-- ============================================================================
-- VIEW: processing_rate_hourly
-- Purpose: Track processing rate over time
-- ============================================================================
CREATE OR REPLACE VIEW processing_rate_hourly AS
SELECT 
  DATE_TRUNC('hour', processed_at) as hour,
  COUNT(*) as jobs_completed,
  AVG(EXTRACT(EPOCH FROM (processed_at - created_at))) as avg_duration_seconds,
  MIN(EXTRACT(EPOCH FROM (processed_at - created_at))) as min_duration_seconds,
  MAX(EXTRACT(EPOCH FROM (processed_at - created_at))) as max_duration_seconds,
  SUM(CASE WHEN retry_count > 0 THEN 1 ELSE 0 END) as jobs_that_needed_retry
FROM bigquery_queue
WHERE status = 'completed'
  AND processed_at > NOW() - INTERVAL '24 hours'
GROUP BY hour
ORDER BY hour DESC;

COMMENT ON VIEW processing_rate_hourly IS 'Hourly processing rate and performance metrics';

-- Usage: SELECT * FROM processing_rate_hourly;

-- ============================================================================
-- VIEW: retry_statistics
-- Purpose: Understand retry patterns
-- ============================================================================
CREATE OR REPLACE VIEW retry_statistics AS
SELECT 
  retry_count,
  COUNT(*) as job_count,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percentage
FROM bigquery_queue
WHERE status IN ('completed', 'failed')
  AND processed_at > NOW() - INTERVAL '24 hours'
GROUP BY retry_count
ORDER BY retry_count;

COMMENT ON VIEW retry_statistics IS 'Distribution of retry counts for completed/failed jobs';

-- Usage: SELECT * FROM retry_statistics;

-- ============================================================================
-- VIEW: event_type_breakdown
-- Purpose: Track which event types are being processed
-- ============================================================================
CREATE OR REPLACE VIEW event_type_breakdown AS
SELECT 
  event_type,
  status,
  COUNT(*) as count,
  ROUND(AVG(EXTRACT(EPOCH FROM (processed_at - created_at))), 2) as avg_processing_seconds,
  MAX(created_at) as last_received
FROM bigquery_queue
WHERE created_at > NOW() - INTERVAL '24 hours'
GROUP BY event_type, status
ORDER BY event_type, status;

COMMENT ON VIEW event_type_breakdown IS 'Breakdown of jobs by event type and status';

-- Usage: SELECT * FROM event_type_breakdown;

-- ============================================================================
-- VIEW: stuck_jobs_alert
-- Purpose: Identify jobs that may be stuck
-- ============================================================================
CREATE OR REPLACE VIEW stuck_jobs_alert AS
SELECT 
  id,
  event_type,
  external_id,
  status,
  created_at,
  EXTRACT(EPOCH FROM (NOW() - created_at)) / 60 as minutes_since_created,
  retry_count,
  error_message
FROM bigquery_queue
WHERE 
  (
    -- Jobs processing for too long
    (status = 'processing' AND created_at < NOW() - INTERVAL '10 minutes')
    OR
    -- Pending jobs that are old
    (status = 'pending' AND created_at < NOW() - INTERVAL '30 minutes' 
     AND (next_retry_at IS NULL OR next_retry_at < NOW()))
  )
ORDER BY created_at ASC;

COMMENT ON VIEW stuck_jobs_alert IS 'Jobs that may be stuck and need attention';

-- Usage: SELECT * FROM stuck_jobs_alert;

-- ============================================================================
-- VIEW: success_rate_daily
-- Purpose: Track daily success rate
-- ============================================================================
CREATE OR REPLACE VIEW success_rate_daily AS
SELECT 
  DATE(created_at) as date,
  COUNT(*) FILTER (WHERE status = 'completed') as completed,
  COUNT(*) FILTER (WHERE status = 'failed') as failed,
  COUNT(*) FILTER (WHERE status IN ('pending', 'processing')) as in_progress,
  ROUND(
    100.0 * COUNT(*) FILTER (WHERE status = 'completed') / 
    NULLIF(COUNT(*) FILTER (WHERE status IN ('completed', 'failed')), 0), 
    2
  ) as success_rate_pct
FROM bigquery_queue
WHERE created_at > NOW() - INTERVAL '7 days'
GROUP BY date
ORDER BY date DESC;

COMMENT ON VIEW success_rate_daily IS 'Daily success rate statistics';

-- Usage: SELECT * FROM success_rate_daily;

-- ============================================================================
-- FUNCTION: get_recent_errors
-- Purpose: Get recent errors with context
-- ============================================================================
CREATE OR REPLACE FUNCTION get_recent_errors(
  p_limit INT DEFAULT 10,
  p_hours INT DEFAULT 24
) RETURNS TABLE(
  id UUID,
  event_type TEXT,
  external_id TEXT,
  error_message TEXT,
  retry_count INT,
  created_at TIMESTAMPTZ,
  failed_at TIMESTAMPTZ
) 
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    q.id,
    q.event_type,
    q.external_id,
    q.error_message,
    q.retry_count,
    q.created_at,
    q.processed_at as failed_at
  FROM bigquery_queue q
  WHERE 
    q.status = 'failed'
    AND q.processed_at > NOW() - (p_hours || ' hours')::INTERVAL
  ORDER BY q.processed_at DESC
  LIMIT p_limit;
END;
$$;

COMMENT ON FUNCTION get_recent_errors IS 'Get recent failed jobs with details';

-- Usage: SELECT * FROM get_recent_errors(10, 24);

-- ============================================================================
-- FUNCTION: get_processing_health
-- Purpose: Overall health check for the queue
-- ============================================================================
CREATE OR REPLACE FUNCTION get_processing_health() 
RETURNS TABLE(
  metric TEXT,
  value TEXT,
  status TEXT
) 
LANGUAGE plpgsql
AS $$
DECLARE
  v_pending_count INT;
  v_stuck_count INT;
  v_failed_recent INT;
  v_lock_status TEXT;
  v_oldest_pending INTERVAL;
BEGIN
  -- Count pending
  SELECT COUNT(*) INTO v_pending_count
  FROM bigquery_queue WHERE status = 'pending';
  
  -- Count stuck
  SELECT COUNT(*) INTO v_stuck_count
  FROM stuck_jobs_alert;
  
  -- Count recent failures
  SELECT COUNT(*) INTO v_failed_recent
  FROM bigquery_queue 
  WHERE status = 'failed' 
    AND processed_at > NOW() - INTERVAL '1 hour';
  
  -- Check lock
  SELECT locked_by INTO v_lock_status
  FROM bigquery_lock 
  WHERE lock_name = 'global_bq_lock';
  
  -- Oldest pending
  SELECT NOW() - MIN(created_at) INTO v_oldest_pending
  FROM bigquery_queue 
  WHERE status = 'pending';
  
  -- Return metrics
  RETURN QUERY
  SELECT 'Pending Jobs'::TEXT, v_pending_count::TEXT, 
    CASE WHEN v_pending_count < 100 THEN 'OK' 
         WHEN v_pending_count < 500 THEN 'WARNING' 
         ELSE 'CRITICAL' END
  UNION ALL
  SELECT 'Stuck Jobs'::TEXT, v_stuck_count::TEXT,
    CASE WHEN v_stuck_count = 0 THEN 'OK' 
         WHEN v_stuck_count < 5 THEN 'WARNING' 
         ELSE 'CRITICAL' END
  UNION ALL
  SELECT 'Recent Failures (1h)'::TEXT, v_failed_recent::TEXT,
    CASE WHEN v_failed_recent < 10 THEN 'OK' 
         WHEN v_failed_recent < 50 THEN 'WARNING' 
         ELSE 'CRITICAL' END
  UNION ALL
  SELECT 'Worker Running'::TEXT, 
    CASE WHEN v_lock_status IS NULL THEN 'No' ELSE 'Yes' END,
    CASE WHEN v_lock_status IS NULL THEN 'OK' ELSE 'RUNNING' END
  UNION ALL
  SELECT 'Oldest Pending Age'::TEXT, 
    COALESCE(EXTRACT(EPOCH FROM v_oldest_pending)::INT::TEXT || ' seconds', 'N/A'),
    CASE WHEN v_oldest_pending IS NULL THEN 'OK'
         WHEN v_oldest_pending < INTERVAL '5 minutes' THEN 'OK'
         WHEN v_oldest_pending < INTERVAL '15 minutes' THEN 'WARNING'
         ELSE 'CRITICAL' END;
END;
$$;

COMMENT ON FUNCTION get_processing_health IS 'Overall health check of the BigQuery queue system';

-- Usage: SELECT * FROM get_processing_health();

-- ============================================================================
-- Permissions (if using RLS)
-- ============================================================================
-- Grant access to views for authenticated users
-- GRANT SELECT ON queue_dashboard TO authenticated;
-- GRANT SELECT ON failed_jobs_analysis TO authenticated;
-- GRANT SELECT ON processing_rate_hourly TO authenticated;
-- GRANT SELECT ON retry_statistics TO authenticated;
-- GRANT SELECT ON event_type_breakdown TO authenticated;
-- GRANT SELECT ON stuck_jobs_alert TO authenticated;
-- GRANT SELECT ON success_rate_daily TO authenticated;

-- ============================================================================
-- Quick Monitoring Queries
-- ============================================================================

-- Quick health check
-- SELECT * FROM get_processing_health();

-- Dashboard overview
-- SELECT * FROM queue_dashboard;

-- Recent errors
-- SELECT * FROM get_recent_errors(5, 1);

-- Stuck jobs
-- SELECT * FROM stuck_jobs_alert;

-- Success rate
-- SELECT * FROM success_rate_daily;
