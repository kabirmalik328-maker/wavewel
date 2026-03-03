// ============================================================================
// BigQuery Worker - Background processor for BigQuery queue
// ============================================================================
// Purpose: Process BigQuery jobs serially to prevent rate limit errors
// Triggered: Every minute via cron OR manually via HTTP request
// ============================================================================

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { BigQuery } from 'npm:@google-cloud/bigquery@7'

// ============================================================================
// Configuration
// ============================================================================
const BATCH_SIZE = 5                    // Process 5 jobs at a time
const LOCK_TIMEOUT_MS = 300000          // 5 minutes
const DELAY_BETWEEN_BATCHES_MS = 2000   // 2 seconds between batches
const DELAY_BETWEEN_QUERIES_MS = 500    // 500ms between individual queries



const SUPABASE_URL = Deno.env.get('SUPABASE_URL') || ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || ''
const BIGQUERY_PROJECT_ID = Deno.env.get('BIGQUERY_PROJECT_ID') || ''
const BIGQUERY_CREDENTIALS = Deno.env.get('BIGQUERY_CREDENTIALS') || ''

console.log('BigQuery Worker initialized')

// Validate configuration
if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('Missing Supabase configuration')
}

// ============================================================================
// Main Handler
// ============================================================================
serve(async (req: Request) => {
  const startTime = Date.now()
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  }

  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
  
  try {
    // Generate unique worker ID
    const workerId = crypto.randomUUID()
    console.log(`Worker ${workerId} starting...`)
    
    // Try to acquire global lock
    const lockAcquired = await acquireLock(supabase, workerId)
    if (!lockAcquired) {
      console.log('Another worker is already running')
      return new Response(
        JSON.stringify({ 
          message: 'Another worker is already running',
          skipped: true
        }), 
        { 
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    }

    console.log(`Lock acquired by worker ${workerId}`)
    
    // Process batches until queue is empty
    let processedCount = 0
    let failedCount = 0
    let batchNumber = 0
    
    while (true) {
      batchNumber++
      console.log(`Processing batch ${batchNumber}...`)
      
      const batch = await fetchBatch(supabase, BATCH_SIZE)
      if (batch.length === 0) {
        console.log('Queue is empty')
        break
      }
      
      console.log(`Batch ${batchNumber}: ${batch.length} jobs`)
      
      const results = await processBatch(supabase, batch)
      processedCount += results.succeeded
      failedCount += results.failed
      
      // Check if we should continue (timeout protection)
      const elapsed = Date.now() - startTime
      if (elapsed > LOCK_TIMEOUT_MS - 30000) { // Stop 30s before timeout
        console.log('Approaching timeout, stopping')
        break
      }
      
      // Delay between batches to respect rate limits
      if (batch.length > 0) {
        await sleep(DELAY_BETWEEN_BATCHES_MS)
      }
    }
    
    // Release lock
    await releaseLock(supabase)
    console.log(`Worker ${workerId} completed. Processed: ${processedCount}, Failed: ${failedCount}`)
    
    return new Response(
      JSON.stringify({ 
        success: true,
        workerId,
        processed: processedCount,
        failed: failedCount,
        duration: Date.now() - startTime
      }), 
      { 
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
    
  } catch (err) {
    console.error('Worker error:', err)
    await releaseLock(supabase)
    
    return new Response(
      JSON.stringify({ 
        error: 'Worker failed',
        details: String(err)
      }), 
      { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})

// ============================================================================
// Lock Management
// ============================================================================
async function acquireLock(supabase: any, workerId: string): Promise<boolean> {
  const expiresAt = new Date(Date.now() + LOCK_TIMEOUT_MS)
  
  const { data, error } = await supabase.rpc('acquire_bq_lock', {
    p_lock_name: 'global_bq_lock',
    p_worker_id: workerId,
    p_expires_at: expiresAt.toISOString()
  })
  
  if (error) {
    console.error('Lock acquisition error:', error)
    return false
  }
  
  return data === true
}

async function releaseLock(supabase: any): Promise<void> {
  try {
    await supabase.rpc('release_bq_lock', {
      p_lock_name: 'global_bq_lock'
    })
  } catch (err) {
    console.error('Lock release error:', err)
  }
}

// ============================================================================
// Batch Processing
// ============================================================================
async function fetchBatch(supabase: any, size: number): Promise<any[]> {
  const now = new Date().toISOString()
  
  const { data, error } = await supabase.rpc('fetch_and_lock_batch', {
    p_batch_size: size,
    p_current_time: now
  })
  
  if (error) {
    console.error('Batch fetch error:', error)
    return []
  }
  
  return data || []
}

async function processBatch(
  supabase: any, 
  batch: any[]
): Promise<{ succeeded: number; failed: number }> {
  let succeeded = 0
  let failed = 0
  
  for (const item of batch) {
    try {
      console.log(`Processing job ${item.id} (${item.event_type})...`)
      
      await processSingleItem(item)
      
      // Mark as completed
      await supabase.rpc('mark_job_completed', {
        p_job_id: item.id
      })
      
      console.log(`Job ${item.id} completed successfully`)
      succeeded++
      
      // Delay between individual queries
      await sleep(DELAY_BETWEEN_QUERIES_MS)
      
    } catch (err) {
      console.error(`Job ${item.id} failed:`, err)
      
      await supabase.rpc('mark_job_failed', {
        p_job_id: item.id,
        p_error_message: String(err),
        p_error_details: { error: String(err), stack: err instanceof Error ? err.stack : undefined }
      })
      
      failed++
    }
  }
  
  return { succeeded, failed }
}

// ============================================================================
// BigQuery Processing
// ============================================================================
async function processSingleItem(item: any): Promise<void> {
  // Validate BigQuery configuration
  if (!BIGQUERY_PROJECT_ID || !BIGQUERY_CREDENTIALS) {
    throw new Error('BigQuery not configured. Set BIGQUERY_PROJECT_ID and BIGQUERY_CREDENTIALS')
  }

  let credentials
  try {
    credentials = JSON.parse(BIGQUERY_CREDENTIALS)
  } catch (err) {
    throw new Error('Invalid BIGQUERY_CREDENTIALS JSON')
  }

  // Initialize BigQuery client
  const bigquery = new BigQuery({
    projectId: BIGQUERY_PROJECT_ID,
    credentials: credentials
  })
  
  // ========================================================================
  // CUSTOMIZE THIS SECTION FOR YOUR USE CASE
  // ========================================================================
  // Example: Query user data based on external_id
  // Replace with your actual BigQuery logic
  
  const query = `
    SELECT 
      user_id,
      event_name,
      event_timestamp,
      event_params
    FROM \`${BIGQUERY_PROJECT_ID}.analytics_123456789.events_*\`
    WHERE user_id = @externalId
    AND _TABLE_SUFFIX BETWEEN 
      FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY))
      AND FORMAT_DATE('%Y%m%d', CURRENT_DATE())
    LIMIT 100
  `
  
  const options = {
    query: query,
    params: { 
      externalId: item.external_id 
    },
    location: 'US', // Change to your dataset location
    maxResults: 100
  }
  
  console.log(`Executing BigQuery for external_id: ${item.external_id}`)
  
  const [job] = await bigquery.createQueryJob(options)
  const [rows] = await job.getQueryResults()
  
  console.log(`BigQuery returned ${rows.length} rows for ${item.external_id}`)
  
  // ========================================================================
  // PROCESS RESULTS
  // ========================================================================
  // Add your custom logic here to handle the query results
  // For example: store in Supabase, trigger notifications, etc.
  
  if (rows.length > 0) {
    // Example: Log the first few results
    console.log('Sample results:', rows.slice(0, 3))
    
    // TODO: Add your processing logic here
    // Example: await storeResultsInSupabase(rows)
  }
  
  // ========================================================================
  // END CUSTOMIZATION SECTION
  // ========================================================================
}

// ============================================================================
// Helper Functions
// ============================================================================
function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms))
}

// ============================================================================
// Example: Store results back in Supabase (customize as needed)
// ============================================================================
/*
async function storeResultsInSupabase(rows: any[]): Promise<void> {
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
  
  const records = rows.map(row => ({
    user_id: row.user_id,
    event_name: row.event_name,
    event_timestamp: row.event_timestamp,
    event_params: row.event_params,
    synced_at: new Date().toISOString()
  }))
  
  const { error } = await supabase
    .from('bigquery_analytics')
    .upsert(records)
  
  if (error) {
    console.error('Failed to store BigQuery results:', error)
    throw error
  }
}
*/
