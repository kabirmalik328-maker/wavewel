# Supabase Database Setup Guide

## Quick Setup Instructions

### Step 1: Open Supabase SQL Editor
1. Go to your Supabase project dashboard
2. Click on "SQL Editor" in the left sidebar
3. Click "New query"

### Step 2: Run the Database Schema
Copy and paste the entire contents of [`database_schema.sql`](./database_schema.sql) into the SQL editor and click "Run".

This will create:
- ✅ All required tables (profiles, health_records, family_members, etc.)
- ✅ Indexes for optimal performance
- ✅ Row Level Security (RLS) policies
- ✅ Automatic triggers for profiles creation
- ✅ Updated_at triggers for all tables

## What Gets Created

### Tables
1. **profiles** - User profile information
   - Stores: name, email, avatar, biometric preference, language
   - Biometric is OFF by default (`biometric_enabled BOOLEAN DEFAULT FALSE`)

2. **user_settings** - Additional user preferences
3. **health_records** - Health metrics and scores
4. **family_members** - Family circle members
5. **exercises** - Exercise activity logs
6. **medications** - Medication tracking
7. **appointments** - Medical appointments

### Security
- Row Level Security (RLS) enabled on all tables
- Users can only access their own data
- Policies enforce user isolation using `auth.uid()`

### Automatic Features
- Profile auto-created when user signs up (trigger on `auth.users`)
- Updated_at timestamps auto-updated on changes
- Safe upsert support (ON CONFLICT DO UPDATE)

## Verification

After running the schema, verify setup:

```sql
-- Check if all tables exist
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Check profiles table structure
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'profiles'
ORDER BY ordinal_position;

-- Test: View your profile (after signing in)
SELECT * FROM profiles WHERE id = auth.uid()::text;
```

## Important Notes

⚠️ **Before Running Schema:**
- Ensure you're in the correct Supabase project
- Back up any existing data if re-running
- The script is idempotent (safe to run multiple times)

✅ **After Schema Setup:**
- User profiles will be auto-created on sign-up
- Biometric preference defaults to **OFF** (user must enable)
- Language preference defaults to **'en'** (English)

## Next Steps

1. ✅ Run `database_schema.sql` in Supabase SQL Editor
2. ✅ Test sign-up flow → Profile should auto-create
3. ✅ Test biometric toggle → Should save to database
4. ✅ Test language selection → Updates user preference
5. ✅ Verify avatar displays from OAuth providers (Google)

## Troubleshooting

### Profile not creating?
Check trigger exists:
```sql
SELECT * FROM pg_trigger WHERE tgname = 'on_auth_user_created';
```

### RLS blocking access?
Verify policies:
```sql
SELECT * FROM pg_policies WHERE tablename = 'profiles';
```

### Need to reset?
Drop tables and re-run:
```sql
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS medications CASCADE;
DROP TABLE IF EXISTS exercises CASCADE;
DROP TABLE IF EXISTS family_members CASCADE;
DROP TABLE IF EXISTS health_records CASCADE;
DROP TABLE IF EXISTS user_settings CASCADE;
DROP TABLE IF EXISTS profiles CASCADE;
```
Then run the full schema again.

## Support
If you encounter issues, check:
- Supabase project logs
- Flutter debug console for API errors
- Network tab for failed requests
