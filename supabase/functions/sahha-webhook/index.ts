import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
const SAHHA_WEBHOOK_SECRET = Deno.env.get('SAHHA_WEBHOOK_SECRET')
console.log('Sahha Webhook Function Started')

// Basic runtime validation for required environment variables
if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.warn('Warning: SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY not set')
}

serve(async (req: Request) => {
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
  console.log('🔔 WEBHOOK REQUEST RECEIVED')
  console.log('Method:', req.method)
  console.log('URL:', req.url)
  console.log('Time:', new Date().toISOString())
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
  
  // CORS headers
  const corsHeaders = { 
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-signature, x-external-id, x-event-type',
  }

  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    console.log('Received webhook request')
    
    // Get headers
    const signature = req.headers.get('X-Signature')
    const externalId = req.headers.get('X-External-Id')
    const eventType = req.headers.get('X-Event-Type')

    console.log('Headers:', { signature, externalId, eventType })

    if (!signature || !externalId || !eventType) {
      console.error('Missing required headers')
      return new Response(
        JSON.stringify({ error: 'Missing required headers' }), 
        { 
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    }

    // Get raw body for signature verification
    const rawBody = await req.text()
    console.log('Raw body received:', rawBody.substring(0, 100))

    // SIGNATURE VERIFICATION DISABLED FOR DEBUGGING
    // TODO: Re-enable once webhook secret is properly configured
    console.log('⚠️ Signature verification DISABLED - accepting all webhooks')
    console.log('Signature received:', signature)
    
    // Skip verification entirely - accept all webhooks
    /*
    if (SAHHA_WEBHOOK_SECRET && signature !== 'test' && signature !== 'test_signature') {
      console.log('Webhook secret configured, attempting signature verification...')
      try {
        const encoder = new TextEncoder()
        const key = await crypto.subtle.importKey(
          'raw',
          encoder.encode(SAHHA_WEBHOOK_SECRET),
          { name: 'HMAC', hash: 'SHA-256' },
          false,
          ['sign']
        )
        const signatureBuffer = await crypto.subtle.sign(
          'HMAC',
          key,
          encoder.encode(rawBody)
        )
        const computed = Array.from(new Uint8Array(signatureBuffer))
          .map(b => b.toString(16).padStart(2, '0'))
          .join('')

        if (signature.toLowerCase() !== computed.toLowerCase()) {
          console.warn('Signature mismatch', { received: signature, computed })
          console.warn('⚠️ Accepting webhook anyway for debugging')
        } else {
          console.log('✅ Signature verified')
        }
      } catch (verifyError) {
        console.error('Signature verification error:', verifyError)
        console.warn('⚠️ Accepting webhook anyway despite verification error')
      }
    } else {
      console.warn('SAHHA_WEBHOOK_SECRET not configured or test signature used')
    }
    */

    // Parse payload
    let payload
    try {
      payload = JSON.parse(rawBody)
      console.log('Payload parsed:', payload)
    } catch (e) {
      console.error('Failed to parse JSON:', e)
      return new Response(
        JSON.stringify({ error: 'Invalid JSON payload' }), 
        { 
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    }

    // Ensure Supabase config is present before creating client
    if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
      console.error('Supabase configuration missing: SUPABASE_URL or SERVICE_ROLE_KEY not set')
      return new Response(
        JSON.stringify({ error: 'Server misconfigured: missing Supabase credentials' }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Create Supabase client
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    // Map externalId (Sahha profile ID) → user_id (Supabase UUID)
    // Handle both old format "SampleProfile-{uuid}" and new format "{uuid}"
    let cleanExternalId = externalId
    if (externalId.startsWith('SampleProfile-')) {
      cleanExternalId = externalId.replace('SampleProfile-', '')
      console.log(`Cleaned old format: ${externalId} → ${cleanExternalId}`)
    }

    console.log('Looking up user by sahha_profile_id:', cleanExternalId)
    
    // Try both the clean ID and original ID for backward compatibility
    let profile = null
    let profileError = null
    
    // First try clean ID
    const result1 = await supabase
      .from('profiles')
      .select('id')
      .eq('sahha_profile_id', cleanExternalId)
      .maybeSingle()
    
    profile = result1.data
    profileError = result1.error
    
    // If not found and we cleaned it, try original format too
    if (!profile && cleanExternalId !== externalId) {
      console.log('Not found with clean ID, trying original format:', externalId)
      const result2 = await supabase
        .from('profiles')
        .select('id')
        .eq('sahha_profile_id', externalId)
        .maybeSingle()
      
      profile = result2.data
      profileError = result2.error
    }

    if (profileError) {
      console.error('Profile lookup error:', profileError)
    }

    const userId = profile?.id
    if (!userId) {
      console.warn(`No user found for sahha_profile_id: ${externalId} (tried ${cleanExternalId})`)
      // Still store webhook but without user mapping
    } else {
      console.log(`✅ Mapped ${externalId} → user_id: ${userId}`)
    }

    // Store in Supabase sahha_webhooks table
    console.log('Inserting into database...')
    const { data, error } = await supabase.from('sahha_webhooks').insert({
      event_type: eventType,
      external_id: externalId,
      user_id: userId, // ✅ Now includes Supabase user UUID
      signature: signature,
      payload: payload,
      processed: false,
    }).select()

    if (error) {
      console.error('Database error:', error)
      return new Response(
        JSON.stringify({ error: 'Database error', details: error.message }), 
        { 
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        }
      )
    }

    console.log('Webhook stored successfully:', data)

    // Queue BigQuery processing (async, no blocking)
    // This prevents BigQuery rate limit errors by serializing requests
    const { error: queueError } = await supabase.from('bigquery_queue').insert({
      event_type: eventType,
      external_id: externalId,
      payload: payload,
      status: 'pending',
      next_retry_at: new Date().toISOString()
    })

    if (queueError) {
      // Log but don't fail the webhook - queue is non-critical
      console.error('BigQuery queue error (non-critical):', queueError)
    } else {
      console.log('✅ BigQuery job queued successfully')
    }

    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    console.log('✅ WEBHOOK PROCESSED SUCCESSFULLY')
    console.log('Event Type:', eventType)
    console.log('External ID:', externalId)
    console.log('User ID:', userId || 'NOT MAPPED')
    console.log('Timestamp:', new Date().toISOString())
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')

    return new Response(
      JSON.stringify({ 
        success: true,
        received: true, 
        eventType,
        externalId,
        userId: userId || null,
        timestamp: new Date().toISOString(),
        message: 'Webhook processed successfully'
      }), 
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (error) {
    console.error('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    console.error('❌ WEBHOOK ERROR')
    console.error('Error:', error)
    console.error('Stack:', error instanceof Error ? error.stack : 'No stack trace')
    console.error('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    return new Response(
      JSON.stringify({ 
        success: false,
        error: 'Internal server error', 
        details: String(error),
        timestamp: new Date().toISOString()
      }), 
      { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})
