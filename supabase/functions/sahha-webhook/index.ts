import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const SAHHA_WEBHOOK_SECRET = Deno.env.get('SAHHA_WEBHOOK_SECRET') // Optional - for signature verification
const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

console.log('Sahha Webhook Function Started')

// Basic runtime validation for required environment variables
if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.warn('Warning: SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY not set')
}

serve(async (req: Request) => {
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

    // Verify signature if secret is configured (skip for test signatures)
    if (SAHHA_WEBHOOK_SECRET && signature !== 'test' && signature !== 'test_signature') {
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
        console.error('Invalid signature', { received: signature, computed })
        return new Response(
          JSON.stringify({ error: 'Invalid signature' }), 
          { 
            status: 401,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' }
          }
        )
      }
      console.log('Signature verified')
    } else {
      console.warn('SAHHA_WEBHOOK_SECRET not configured or test signature used, skipping signature verification')
    }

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

    // Store in Supabase
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    console.log('Inserting into database...')
    const { data, error } = await supabase.from('sahha_webhooks').insert({
      event_type: eventType,
      external_id: externalId,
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

    return new Response(
      JSON.stringify({ 
        received: true, 
        eventType,
        externalId,
        timestamp: new Date().toISOString()
      }), 
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (error) {
    console.error('Unexpected error:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error', details: String(error) }), 
      { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})
