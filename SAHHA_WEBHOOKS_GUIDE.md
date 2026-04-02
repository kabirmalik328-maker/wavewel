# Sahha Webhooks Implementation Guide

## Overview
This guide explains how to implement Sahha webhooks in your Afia Wellness app. Webhooks allow you to receive real-time health data updates from Sahha without polling.

## Architecture

```
Sahha API â†’ Backend Webhook Endpoint â†’ Supabase â†’ Flutter App
```

## Part 1: Database Setup

### 1. Create Webhook Table in Supabase

Run the SQL script in `sql/sahha_webhooks_table.sql` in your Supabase SQL editor:

```bash
# Navigate to: https://app.supabase.com/project/YOUR_PROJECT/sql
# Copy and paste the contents of sql/sahha_webhooks_table.sql
# Click Run
```

This creates:
- `sahha_webhooks` table to store webhook events
- Indexes for performance
- Row Level Security (RLS) policies
- Triggers for automatic timestamp updates

## Part 2: Backend Webhook Endpoint

You need a backend endpoint to receive webhooks from Sahha. Here are three options:

### Option A: Supabase Edge Function (Recommended)

Create a Supabase Edge Function:

```typescript
// supabase/functions/sahha-webhook/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const SAHHA_WEBHOOK_SECRET = Deno.env.get('SAHHA_WEBHOOK_SECRET')!

serve(async (req) => {
  try {
    // Get headers
    const signature = req.headers.get('X-Signature')
    const externalId = req.headers.get('X-External-Id')
    const eventType = req.headers.get('X-Event-Type')

    if (!signature || !externalId || !eventType) {
      return new Response('Missing required headers', { status: 400 })
    }

    // Get raw body for signature verification
    const rawBody = await req.text()

    // Verify signature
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
      return new Response('Invalid signature', { status: 401 })
    }

    // Store in Supabase
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
    )

    await supabase.from('sahha_webhooks').insert({
      event_type: eventType,
      external_id: externalId,
      signature: signature,
      payload: JSON.parse(rawBody),
      processed: false,
    })

    return new Response(JSON.stringify({ received: true }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    })
  } catch (error) {
    return new Response(String(error), { status: 500 })
  }
})
```

Deploy:
```bash
supabase functions deploy sahha-webhook --no-verify-jwt
```

Set environment variables:
```bash
supabase secrets set SAHHA_WEBHOOK_SECRET=your_secret_from_sahha_dashboard
```

Your endpoint URL: `https://YOUR_PROJECT.supabase.co/functions/v1/sahha-webhook`

### Option B: Node.js/Express Backend

```javascript
const express = require('express');
const crypto = require('crypto');
const { createClient } = require('@supabase/supabase-js');

const app = express();
app.use(express.text({ type: '*/*' }));

const SECRET_KEY = process.env.SAHHA_WEBHOOK_SECRET;
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

app.post('/webhook/sahha', async (req, res) => {
  const signature = req.get('X-Signature');
  const externalId = req.get('X-External-Id');
  const eventType = req.get('X-Event-Type');

  if (!signature || !externalId || !eventType) {
    return res.status(400).json({ error: 'Missing required headers' });
  }

  // Verify signature
  const hmac = crypto.createHmac('sha256', SECRET_KEY);
  const computed = hmac.update(req.body).digest('hex');
  
  if (signature.toLowerCase() !== computed.toLowerCase()) {
    return res.status(401).json({ error: 'Invalid signature' });
  }

  // Store in Supabase
  try {
    await supabase.from('sahha_webhooks').insert({
      event_type: eventType,
      external_id: externalId,
      signature: signature,
      payload: JSON.parse(req.body),
      processed: false,
    });

    res.status(200).json({ received: true });
  } catch (error) {
    console.error('Error storing webhook:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.listen(3000);
```

### Option C: Python/Flask Backend

```python
from flask import Flask, request, jsonify
import hmac
import hashlib
import json
from supabase import create_client
import os

app = Flask(__name__)

SECRET_KEY = os.getenv('SAHHA_WEBHOOK_SECRET')
supabase = create_client(
    os.getenv('SUPABASE_URL'),
    os.getenv('SUPABASE_SERVICE_ROLE_KEY')
)

@app.route('/webhook/sahha', methods=['POST'])
def sahha_webhook():
    signature = request.headers.get('X-Signature')
    external_id = request.headers.get('X-External-Id')
    event_type = request.headers.get('X-Event-Type')
    
    if not signature or not external_id or not event_type:
        return jsonify({'error': 'Missing required headers'}), 400
    
    # Verify signature
    raw_body = request.get_data()
    computed = hmac.new(
        SECRET_KEY.encode(),
        raw_body,
        hashlib.sha256
    ).hexdigest()
    
    if signature.lower() != computed.lower():
        return jsonify({'error': 'Invalid signature'}), 401
    
    # Store in Supabase
    try:
        supabase.table('sahha_webhooks').insert({
            'event_type': event_type,
            'external_id': external_id,
            'signature': signature,
            'payload': json.loads(raw_body),
            'processed': False,
        }).execute()
        
        return jsonify({'received': True}), 200
    except Exception as e:
        print(f'Error storing webhook: {e}')
        return jsonify({'error': 'Internal server error'}), 500

if __name__ == '__main__':
    app.run(port=3000)
```

## Part 3: Configure Sahha Dashboard

1. Go to https://app.sahha.ai/dashboard/webhooks
2. Click "Add Webhook"
3. Enter your endpoint URL (from Part 2)
4. Select event types:
   - âœ… ScoreCreatedIntegrationEvent
   - âœ… BiomarkerCreatedIntegrationEvent
   - âœ… ArchetypeCreatedIntegrationEvent
   - âœ… DataLogReceivedIntegrationEvent
5. Copy your **Secret Key** and save it as `SAHHA_WEBHOOK_SECRET` environment variable
6. Click "Save"
7. Test using "Send Test Event" button

## Part 4: Flutter App Integration

The Flutter app is already set up with:

### 1. Models (`lib/features/dashboard/model/webhook_events.dart`)
- `ScoreCreatedIntegrationEvent`
- `BiomarkerCreatedIntegrationEvent`
- `ArchetypeCreatedIntegrationEvent`
- `DataLogReceivedIntegrationEvent`

### 2. Service (`lib/shared/services/sahha_webhook_service.dart`)
- `verifySignature()` - Verify webhook signatures
- `fetchScoreEvents()` - Get score events for a user
- `fetchBiomarkerEvents()` - Get biomarker events
- `fetchArchetypeEvents()` - Get archetype events
- `fetchDataLogEvents()` - Get data log events

### 3. Provider (`lib/features/dashboard/viewmodel/webhook_provider.dart`)
- State management for webhook data

### 4. UI Screen (`lib/features/dashboard/view/webhooks_screen.dart`)
- View all webhook events in tabs

### 5. Add Provider to main.dart

Update your `main.dart`:

```dart
import 'package:afiawellness/features/dashboard/viewmodel/webhook_provider.dart';

// In your MultiProvider:
MultiProvider(
  providers: [
    // ... existing providers ...
    ChangeNotifierProvider(create: (_) => WebhookProvider()),
  ],
  child: MyApp(),
)
```

### 6. Add Route to Navigation

Add the webhooks screen to your navigation:

```dart
// In menu or sensors section
ListTile(
  leading: Icon(Icons.webhook),
  title: Text('Webhooks'),
  onTap: () => context.push('/webhooks'),
),
```

## Part 5: Testing

### 1. Test Backend Endpoint

```bash
curl -X POST https://YOUR_ENDPOINT_URL \
  -H "X-Signature: test" \
  -H "X-External-Id: test-user" \
  -H "X-Event-Type: ScoreCreatedIntegrationEvent" \
  -d '{"test": true}'
```

### 2. Test in Sahha Dashboard
1. Go to Webhooks page
2. Click "Send Test Event"
3. Check your Supabase `sahha_webhooks` table

### 3. Test in Flutter App
1. Open the Webhooks screen
2. Pull to refresh
3. View events in the respective tabs

## Part 6: Production Considerations

### Security
- âœ… Always verify signatures
- âœ… Use HTTPS endpoints only
- âœ… Store secrets in environment variables
- âœ… Enable RLS on Supabase tables

### Performance
- âœ… Use indexes on frequently queried columns
- âœ… Process heavy operations asynchronously
- âœ… Implement rate limiting on endpoints
- âœ… Set up webhook interval in Sahha dashboard (e.g., 1 hour)

### Monitoring
- âœ… Log all webhook events
- âœ… Set up error alerting
- âœ… Track retry failures
- âœ… Monitor database growth

### Scaling
- âœ… Archive old processed webhooks
- âœ… Use background jobs for processing
- âœ… Implement caching where appropriate

## Troubleshooting

### Webhooks not received
- Check endpoint URL is correct and accessible
- Verify HTTPS is enabled
- Check firewall/CORS settings
- Review backend logs

### Signature verification fails
- Ensure secret key matches Sahha dashboard
- Check raw body is used (not parsed JSON)
- Verify HMAC-SHA256 algorithm

### Events not showing in app
- Check Supabase RLS policies
- Verify external_id matches user.id
- Review database table permissions

## Support

- Sahha Documentation: https://docs.sahha.ai/docs/connect/webhooks
- Sahha Support: support@sahha.ai
- Sahha Community: https://sahha.slack.com

## Next Steps

1. âœ… Set up database table
2. âœ… Deploy backend webhook endpoint
3. âœ… Configure Sahha dashboard
4. âœ… Test with sample events
5. âœ… Add provider to app
6. âœ… Navigate to webhooks screen
7. âœ… Monitor and optimize
