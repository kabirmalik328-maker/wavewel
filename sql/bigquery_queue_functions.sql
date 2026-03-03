-- ============================================================================
-- BigQuery Queue Database Functions
-- Purpose: Atomic operations for lock management and batch processing
-- ============================================================================

-- ============================================================================
-- FUNCTION: acquire_bq_lock
-- Purpose: Atomically acquire the global BigQuery lock
-- Returns: TRUE if lock was acquired, FALSE otherwise
-- ============================================================================
CREATE OR REPLACE FUNCTION acquire_bq_lock(
  p_lock_name TEXT,
  p_worker_id TEXT,
  p_expires_at TIMESTAMPTZ
) RETURNS BOOLEAN 
LANGUAGE plpgsql
AS $$
DECLARE
  v_locked BOOLEAN;
BEGIN
  -- Try to update the lock row
  -- Only succeeds if lock is free or expired
  UPDATE bigquery_lock
  SET 
    locked_by = p_worker_id,
    locked_at = NOW(),
    expires_at = p_expires_at
  WHERE 
    lock_name = p_lock_name
    AND (
      locked_by IS NULL 
      OR expires_at < NOW()
    );
  
  -- Check if we updated a row (acquired the lock)
  GET DIAGNOSTICS v_locked = ROW_COUNT;
  
  RETURN v_locked > 0;
END;
$$;

-- ============================================================================
-- FUNCTION: release_bq_lock
-- Purpose: Release the global BigQuery lock
-- ============================================================================
CREATE OR REPLACE FUNCTION release_bq_lock(
  p_lock_name TEXT
) RETURNS VOID 
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE bigquery_lock
  SET 
    locked_by = NULL,
    locked_at = NULL,
    expires_at = NULL
  WHERE lock_name = p_lock_name;
END;
$$;

-- ============================================================================
-- FUNCTION: fetch_and_lock_batch
-- Purpose: Atomically fetch and lock a batch of pending jobs
-- Returns: Table of jobs ready to process
-- Notes: Uses FOR UPDATE SKIP LOCKED to prevent concurrent workers
--        from grabbing the same jobs
-- ============================================================================
CREATE OR REPLACE FUNCTION fetch_and_lock_batch(
  p_batch_size INT,
  p_current_time TIMESTAMPTZ
) RETURNS TABLE(
  id UUID,
  event_type TEXT,
  external_id TEXT,
  payload JSONB,
  retry_count INT,
  max_retries INT
) 
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  UPDATE bigquery_queue
  SET status = 'processing'
  WHERE bigquery_queue.id IN (
    SELECT q.id
    FROM bigquery_queue q
    WHERE 
      -- Only pending or failed jobs
      q.status IN ('pending', 'failed')
      -- Only if retry time has passed
      AND (q.next_retry_at IS NULL OR q.next_retry_at <= p_current_time)
    ORDER BY q.created_at ASC
    LIMIT p_batch_size
    -- Skip locked rows (if another transaction is reading them)
    FOR UPDATE SKIP LOCKED
  )
  RETURNING 
    bigquery_queue.id,
    bigquery_queue.event_type,
    bigquery_queue.external_id,
    bigquery_queue.payload,
    bigquery_queue.retry_count,
    bigquery_queue.max_retries;
END;
$$;

-- ============================================================================
-- FUNCTION: mark_job_completed
-- Purpose: Mark a job as successfully completed
-- ============================================================================
CREATE OR REPLACE FUNCTION mark_job_completed(
  p_job_id UUID
) RETURNS VOID 
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE bigquery_queue
  SET 
    status = 'completed',
    processed_at = NOW(),
    error_message = NULL,
    error_details = NULL
  WHERE id = p_job_id;
END;
$$;

-- ============================================================================
-- FUNCTION: mark_job_failed
-- Purpose: Mark a job as failed and schedule retry with exponential backoff
-- ============================================================================
CREATE OR REPLACE FUNCTION mark_job_failed(
  p_job_id UUID,
  p_error_message TEXT,
  p_error_details JSONB DEFAULT NULL
) RETURNS VOID 
LANGUAGE plpgsql
AS $$
DECLARE
  v_retry_count INT;
  v_max_retries INT;
  v_delay_seconds INT;
  v_next_retry TIMESTAMPTZ;
BEGIN
  -- Get current retry count and max retries
  SELECT retry_count, max_retries
  INTO v_retry_count, v_max_retries
  FROM bigquery_queue
  WHERE id = p_job_id;
  
  -- Increment retry count
  v_retry_count := v_retry_count + 1;
  
  IF v_retry_count >= v_max_retries THEN
    -- Permanently failed - move to failed state
    UPDATE bigquery_queue
    SET 
      status = 'failed',
      retry_count = v_retry_count,
      error_message = p_error_message,
      error_details = p_error_details,
      processed_at = NOW()
    WHERE id = p_job_id;
  ELSE
    -- Schedule retry with exponential backoff
    -- Delay = 2^retry_count seconds
    v_delay_seconds := POWER(2, v_retry_count)::INT;
    v_next_retry := NOW() + (v_delay_seconds || ' seconds')::INTERVAL;
    
    UPDATE bigquery_queue
    SET 
      status = 'pending',
      retry_count = v_retry_count,
      error_message = p_error_message,
      error_details = p_error_details,
      next_retry_at = v_next_retry
    WHERE id = p_job_id;
  END IF;
END;
$$;

-- ============================================================================
-- FUNCTION: get_queue_stats
-- Purpose: Get statistics about the queue for monitoring
-- ============================================================================
CREATE OR REPLACE FUNCTION get_queue_stats() 
RETURNS TABLE(
  status TEXT,
  count BIGINT,
  avg_retry_count NUMERIC,
  oldest_pending TIMESTAMPTZ
) 
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    q.status,
    COUNT(*) as count,
    ROUND(AVG(q.retry_count), 2) as avg_retry_count,
    MIN(q.created_at) as oldest_pending
  FROM bigquery_queue q
  GROUP BY q.status
  ORDER BY q.status;
END;
$$;

-- ============================================================================
-- FUNCTION: cleanup_old_jobs
-- Purpose: Clean up completed jobs older than specified days
-- ============================================================================
CREATE OR REPLACE FUNCTION cleanup_old_jobs(
  p_days_old INT DEFAULT 7
) RETURNS INT 
LANGUAGE plpgsql
AS $$
DECLARE
  v_deleted_count INT;
BEGIN
  DELETE FROM bigquery_queue
  WHERE 
    status = 'completed'
    AND processed_at < NOW() - (p_days_old || ' days')::INTERVAL;
  
  GET DIAGNOSTICS v_deleted_count = ROW_COUNT;
  
  RETURN v_deleted_count;
END;
$$;

-- ============================================================================
-- Comments for documentation
-- ============================================================================
COMMENT ON FUNCTION acquire_bq_lock IS 'Atomically acquire the global BigQuery lock. Returns TRUE if acquired.';
COMMENT ON FUNCTION release_bq_lock IS 'Release the global BigQuery lock.';
COMMENT ON FUNCTION fetch_and_lock_batch IS 'Fetch and lock a batch of jobs for processing. Uses SKIP LOCKED to prevent conflicts.';
COMMENT ON FUNCTION mark_job_completed IS 'Mark a job as successfully completed.';
COMMENT ON FUNCTION mark_job_failed IS 'Mark a job as failed and schedule retry with exponential backoff.';
COMMENT ON FUNCTION get_queue_stats IS 'Get queue statistics for monitoring.';
COMMENT ON FUNCTION cleanup_old_jobs IS 'Clean up completed jobs older than specified days.';
