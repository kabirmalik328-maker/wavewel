require('dotenv').config();
const express = require('express');
const axios = require('axios');
const { createClient } = require('@supabase/supabase-js');

const app = express();
app.use(express.json());

const SAHHA_API_BASE = process.env.SAHHA_API_BASE || 'https://sandbox-api.sahha.ai';
const SAHHA_CLIENT_ID = process.env.SAHHA_CLIENT_ID;
const SAHHA_CLIENT_SECRET = process.env.SAHHA_CLIENT_SECRET;
const SAHHA_ACCOUNT_TOKEN = process.env.SAHHA_ACCOUNT_TOKEN; // optional

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('Missing Supabase configuration (SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY)');
}

const supabase = SUPABASE_URL
  ? createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
  : null;

let cachedAccountToken = null;
let cachedAccountTokenExpiresAt = 0;

async function getAccountToken() {
  if (SAHHA_ACCOUNT_TOKEN) return SAHHA_ACCOUNT_TOKEN;
  const now = Date.now();
  if (cachedAccountToken && now < cachedAccountTokenExpiresAt) return cachedAccountToken;
  if (!SAHHA_CLIENT_ID || !SAHHA_CLIENT_SECRET) {
    throw new Error('Missing SAHHA_CLIENT_ID/SAHHA_CLIENT_SECRET or SAHHA_ACCOUNT_TOKEN');
  }

  const url = `${SAHHA_API_BASE}/api/v1/oauth/account/token`;
  const resp = await axios.post(url, {
    clientId: SAHHA_CLIENT_ID,
    clientSecret: SAHHA_CLIENT_SECRET,
  }, { timeout: 10000 });

  if (resp.status !== 200 && resp.status !== 201) throw new Error('Failed to get account token');
  const data = resp.data || {};
  cachedAccountToken = data.accountToken;
  const expiresIn = data.expiresIn || 86400;
  cachedAccountTokenExpiresAt = now + (expiresIn - 60) * 1000;
  return cachedAccountToken;
}

app.post('/sahha/register', async (req, res) => {
  try {
    const { externalId, userId } = req.body || {};
    console.log('Register request:', { externalId, userId });
    if (!externalId || !userId) return res.status(400).json({ error: 'externalId and userId required' });

    const accountToken = await getAccountToken();

    const registerUrl = `${SAHHA_API_BASE}/api/v1/oauth/profile/register`;
    const sahhaResp = await axios.post(registerUrl, { externalId }, {
      headers: {
        Authorization: `account ${accountToken}`,
        'Content-Type': 'application/json',
      },
      timeout: 10000,
    });

    console.log('Sahha register response status:', sahhaResp.status);
    if (sahhaResp.status !== 200 && sahhaResp.status !== 201) {
      console.error('Sahha register failed:', sahhaResp.status, sahhaResp.data);
      return res.status(500).json({ error: 'Sahha register failed', details: sahhaResp.data });
    }

    const { profileToken, refreshToken } = sahhaResp.data || {};

    // persist to Supabase profiles table using service role key
    if (supabase) {
      try {
        console.log('Upserting profile to Supabase for user', userId);
        const upsertRes = await supabase.from('profiles').upsert({
          id: userId,
          sahha_profile_id: externalId,
          sahha_profile_token: profileToken,
          sahha_refresh_token: refreshToken,
        }, { onConflict: 'id' });
        console.log('Supabase upsert result:', upsertRes?.status || upsertRes);
      } catch (e) {
        console.error('Supabase upsert failed', e?.message || e);
      }
    } else {
      console.warn('Supabase client not configured; skipping upsert to profiles');
    }

    return res.json({ profileToken, refreshToken, externalId });
  } catch (e) {
    console.error('Register error', e?.message || e, e?.response?.data || '');
    return res.status(500).json({ error: e?.message || e, details: e?.response?.data || null });
  }
});

// Temporary debug endpoint: manually upsert sahha_profile_id/token into profiles using service role.
app.post('/sahha/upsert-manual', async (req, res) => {
  try {
    const { userId, sahhaProfileId, sahhaProfileToken, sahhaRefreshToken } = req.body || {};
    if (!userId || !sahhaProfileId) return res.status(400).json({ error: 'userId and sahhaProfileId required' });
    if (!supabase) return res.status(500).json({ error: 'Supabase not configured on server' });

    console.log('Manual upsert request for', userId, sahhaProfileId);
    try {
      const upsertRes = await supabase.from('profiles').upsert({
        id: userId,
        sahha_profile_id: sahhaProfileId,
        sahha_profile_token: sahhaProfileToken || null,
        sahha_refresh_token: sahhaRefreshToken || null,
      }, { onConflict: 'id' });
      return res.json({ ok: true, result: upsertRes });
    } catch (e) {
      console.error('Manual upsert failed', e?.message || e);
      return res.status(500).json({ error: e?.message || e });
    }
  } catch (e) {
    console.error('Upsert manual error', e?.message || e);
    return res.status(500).json({ error: e?.message || e });
  }
});

const port = process.env.PORT || 3000;
app.listen(port, () => {
  console.log(`Sahha backend listening on ${port}`);
});
