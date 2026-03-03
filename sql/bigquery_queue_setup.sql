-- ============================================================================
-- BigQuery Queue Setup
-- Purpose: Prevent BigQuery rate limit errors by queuing and serializing requests
-- ============================================================================

-- Queue table for BigQuery operations
CREATE TABLE IF NOT EXISTS bigquery_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Webhook context
  event_type TEXT NOT NULL,
  external_id TEXT NOT NULL,
  payload JSONB NOT NULL,
  
  -- Queue status
  status TEXT NOT NULL DEFAULT 'pending', 
  -- Possible values: pending, processing, completed, failed
  
  -- Retry management
  retry_count INT NOT NULL DEFAULT 0,
  max_retries INT NOT NULL DEFAULT 5,
  next_retry_at TIMESTAMPTZ,
  
  -- Error tracking
  error_message TEXT,
  error_details JSONB,
  
  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at TIMESTAMPTZ,
  
  -- Constraints
  CONSTRAINT valid_status CHECK (status IN ('pending', 'processing', 'completed', 'failed'))
);

-- Indexes for efficient queue processing
CREATE INDEX IF NOT EXISTS idx_bq_queue_status 
  ON bigquery_queue(status, next_retry_at) 
  WHERE status IN ('pending', 'failed');

CREATE INDEX IF NOT EXISTS idx_bq_queue_created 
  ON bigquery_queue(created_at) 
  WHERE status = 'pending';

CREATE INDEX IF NOT EXISTS idx_bq_queue_external_id 
  ON bigquery_queue(external_id);

-- Semaphore table for global concurrency control
CREATE TABLE IF NOT EXISTS bigquery_lock (
  lock_name TEXT PRIMARY KEY,
  locked_by TEXT,
  locked_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ
);

-- Insert the global lock
INSERT INTO bigquery_lock (lock_name) 
VALUES ('global_bq_lock')
ON CONFLICT (lock_name) DO NOTHING;

-- ============================================================================
-- Comments for documentation
-- ============================================================================
COMMENT ON TABLE bigquery_queue IS 'Queue for BigQuery operations to prevent concurrent read quota errors';
COMMENT ON COLUMN bigquery_queue.status IS 'pending: waiting to process, processing: currently being processed, completed: successfully processed, failed: permanently failed after max retries';
COMMENT ON COLUMN bigquery_queue.retry_count IS 'Number of times this job has been retried';
COMMENT ON COLUMN bigquery_queue.next_retry_at IS 'Timestamp when this job should be retried (for exponential backoff)';

COMMENT ON TABLE bigquery_lock IS 'Global lock to ensure only one BigQuery worker runs at a time';
