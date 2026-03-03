# ✅ External ID Property Link Verification

## Current Status: LINK IS WORKING ✅

Your screenshot shows:
- **Dashboard Profile ID**: `9128fa8d-ce7e-4282-af94-f8629b25c866`
- **This matches**: Your Supabase user.id (clean UUID format)

## How External ID Link Works

### ✅ What We're Doing (CORRECT)

```dart
// 1. Register with External ID
final externalId = user.id; // e.g., "9128fa8d-ce7e-4282-af94-f8629b25c866"
final tokens = await SahhaService.registerProfile(externalId: externalId);

// 2. Authenticate with returned tokens
await SahhaService.authenticateToken(
  profileToken: tokens['profileToken'],
  refreshToken: tokens['refreshToken'],
);

// 3. Save to database
await SupabaseService.upsertProfile(
  id: user.id,
  sahhaProfileId: externalId, // Same as user.id
);
```

**Result**: Profile `9128fa8d-ce7e-4282-af94-f8629b25c866` is linked ✅

---

## Why You Don't See `setExternalId()` in Our Code

The Sahha Flutter SDK **doesn't have** a `setExternalId()` method. The documentation you're looking at might be for:
- **Native iOS/Android SDK** (different API)
- **Older SDK versions**
- **Server-side SDK**

### In Flutter SDK:
- External ID is set **during registration** via `registerProfile(externalId: "...")`
- NOT a separate step with `setExternalId()`
- The ID is embedded in the authentication tokens

---

## ⚠️ Why Profile Shows "Inactive"

Profile link is **NOT the issue**. The real reasons:

### 1. **24-48 Hour Activation Period**
```
Sahha profiles need REAL sensor data to activate:
- Walking/steps: 1000+ steps
- Sleep: 1 full night of sleep tracking
- Heart rate: Activity with HR monitoring
- Exercise: Workout sessions
```

### 2. **Sensor Permission Required**
```dart
// Check if sensors are enabled
final sensorStatus = await SahhaSensorsService.getSensorStatus();

// Should show:
// - Steps: SahhaSensorStatus.enabled
// - Sleep: SahhaSensorStatus.enabled
// - Heart Rate:  SahhaSensorStatus.enabled
```

### 3. **Analyze Must Be Called**
```dart
// Triggers Sahha to process sensor data
await SahhaService.triggerAnalyze();

// This tells Sahha: "Hey, I have data, process it!"
```

---

## ✅ Verification Steps

### Step 1: Check Database Profile ID
```sql
SELECT 
  id as user_id,
  sahha_profile_id,
  sahha_profile_token IS NOT NULL as has_token,
  created_at
FROM profiles
WHERE id = 'YOUR_USER_ID';
```

**Expected Result**:
```
user_id: 9128fa8d-ce7e-4282-af94-f8629b25c866
sahha_profile_id: 9128fa8d-ce7e-4282-af94-f8629b25c866
has_token: true
```

✅ **Both IDs match** = Link is working!

---

### Step 2: Check Sahha Dashboard
1. Go to: https://dashboard.sahha.ai
2. Navigate to: Profiles
3. Search for: `9128fa8d-ce7e-4282-af94-f8629b25c866`

**Expected**:
- Profile exists ✅
- Status: "Inactive" (normal for new profiles)
- Last Activity: Within last 24-48 hours
- Data Logs: Should show sensor data after 24-48 hours

---

### Step 3: Trigger Activation (Manual)
```dart
// In your app code or debug console
final result = await SahhaService.activateProfileAndSync();

print('Authenticated: ${result['authenticated']}');
print('Sensors Enabled: ${result['sensorsEnabled']}');
print('Analyzed: ${result['analyzed']}');  
```

**Expected Output**:
```
Authenticated: true
Sensors Enabled: true  
Analyzed: true
Data Fetched: false (normal for new profile)
```

---

### Step 4: Wait and Verify
```
⏰ Wait 24-48 hours with:
1. Phone carried in pocket (steps)
2. Sleep with phone nearby (sleep tracking)
3. Some physical activity (heart rate)

Then check Sahha Dashboard again.
```

---

## 🔍 Debugging External ID Link

### Method 1: Check Registration Logs
```dart
// Look for this in your app logs after signup:
✅ Sahha profile loaded: 9128fa8d-ce7e-4282-af94-f8629b25c866
✅ Sahha SDK authenticated
🚀 Starting profile activation...
```

### Method 2: Verify Profile Token Exists
```dart
final profile = await SupabaseService.client
  .from('profiles')
  .select('sahha_profile_id, sahha_profile_token')
  .eq('id', user.id)
  .single();

print('Profile ID: ${profile['sahha_profile_id']}');
print('Has Token: ${profile['sahha_profile_token'] != null}');
```

### Method 3: Check Webhook History
```sql
-- Check if webhooks are arriving for your profile
SELECT 
  event_type,
  external_id,
  created_at,
  processed
FROM sahha_webhooks
WHERE external_id = '9128fa8d-ce7e-4282-af94-f8629b25c866'
ORDER BY created_at DESC
LIMIT 10;
```

**If you see webhooks** = Profile link is working! ✅

---

## ❌ Common Mistakes (We're NOT Making)

### ❌ Wrong: Using "SampleProfile-" Prefix
```dart
// OLD (causes mismatch)
final externalId = "SampleProfile-${user.id}";
```

### ✅ Correct: Clean UUID
```dart
// NEW (what we're doing)
final externalId = user.id; // Direct UUID
```

### ❌ Wrong: Different IDs in Database vs Registration
```dart
// BAD: Register with one ID
await registerProfile(externalId: "id-123");

// Save different ID to database
await upsertProfile(sahhaProfileId: "id-456"); // ❌ MISMATCH!
```

### ✅ Correct: Same ID Everywhere
```dart
// GOOD: Use same ID
final id = user.id;
await registerProfile(externalId: id);
await upsertProfile(sahhaProfileId: id); // ✅ MATCH!
```

---

## 📊 Summary

| Check | Status | Evidence |
|-------|--------|----------|
| Profile ID Format | ✅ Clean UUID | `9128fa8d-ce7e-4282-af94-f8629b25c866` |
| Database Match | ✅ Same as user.id | Both use Supabase UUID |
| Sahha Dashboard | ✅ Profile exists | Shows in dashboard |
| External ID Link | ✅ WORKING | ID matches everywhere |
| Profile Activation | ⏳ Pending | Needs 24-48 hours + real data |

---

## 🎯 Next Steps

1. **✅ Deploy Webhook Fix First**
   ```powershell
   # Deploy to fix 401 errors
   supabase functions deploy sahha-webhook
   ```

2. **✅ Configure Sahha Dashboard**
   - Webhook URL: `https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook`

3. **⏰ Wait for Activation**
   - Use app normally for 24-48 hours
   - Walk, sleep, exercise
   - Profile will activate automatically

4. **✅ Click "Activate Profile" Button**
   - In home screen Sahha card
   - After 24 hours of use
   - Triggers manual analysis

---

## 🔗 Related Issues

- **401 Webhook Errors**: See `DEPLOY_NOW.md`
- **Webhook Deployment**: See `deploy_webhook_fix.ps1`
- **Complete 401 Fix Guide**: See `WEBHOOK_401_FIX.md`

---

## ✅ Conclusion

**Your External ID link is WORKING correctly!** ✅

The profile showing "Inactive" is **NOT** because of the external ID link. It's because:
1. Profile needs 24-48 hours of real sensor data
2. Webhooks have 401 errors (need to deploy fix)
3. Manual activation hasn't been triggered

**Priority**: Deploy webhook fix, then wait for natural activation.
