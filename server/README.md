# Afia Sahha Backend

This small service registers Sahha profiles (using an account token) and persists the returned profile tokens into your Supabase `profiles` table.

Setup

1. Copy `.env.example` to `.env` and fill values:

```
SAHHA_CLIENT_ID=...
SAHHA_CLIENT_SECRET=...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=...
PORT=3000
```

2. Install dependencies and start:

```bash
cd server
npm install
npm start
```

Quick dev start (Windows):

```powershell
cd server
.\start-server.ps1
```

Endpoint

- `POST /sahha/register` — body `{ externalId, userId }` — returns `{ profileToken, refreshToken, externalId }` and upserts to Supabase.

Security

Keep `SUPABASE_SERVICE_ROLE_KEY` and Sahha credentials secret. Do not expose them to clients.
