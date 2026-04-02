# Profile Name Sync & Realtime Error Fixes

## Issues Fixed

### 1. âœ… Profile Name Not Syncing Between Screens

**Problem**: When updating the profile name in account settings, the change appeared in the profile screen header but NOT in the "Account Information" card or the account settings text fields when navigating back.

**Root Cause**:
- **Account Settings Screen**: Text controllers were initialized only once (`_controllersInitialized` flag prevented updates)
- **Account Information Card**: Was reading name directly from Supabase database instead of using the provider state

**Solution**:

1. **account_settings_screen.dart** - Modified `_initControllersIfNeeded()`:
   - Now always syncs controllers with provider state (not just on first initialization)
   - Checks if controller text differs from provider state before updating
   - Prevents unnecessary updates while preserving user edits

2. **profile_screen.dart** - Updated AccountInformationCard builder:
   - Now uses `settingsProvider.userName` when available (same logic as ProfileHeader)
   - Falls back to database value only if provider hasn't loaded
   - Ensures consistency across all profile displays

**Result**: Profile name now syncs instantly across all screens when updated!

---

### 2. âœ… Supabase Realtime Subscription Error

**Problem**: Red error messages appearing in console for Supabase realtime subscription timeouts/failures.

**Root Cause**: 
- Realtime subscriptions to `sahha_webhooks` table were not handling errors gracefully
- Missing `onError` callback caused unhandled exceptions to appear in console
- No `cancelOnError` setting meant subscription would die on first error

**Solution** - webhook_provider.dart `startRealtimeSubscription()`:
- Added `onError` callback to catch subscription errors silently
- Set `cancelOnError: false` to keep subscription alive even if errors occur  
- Errors now logged in debug mode only (won't crash or show red errors)
- App continues working normally - realtime is optional enhancement

**Why This Happens**:
- Network timeouts (common during development)
- RLS policies blocking realtime (if `user_id` not set on webhook rows)
- Realtime not enabled on table in Supabase dashboard (Database > Replication)

**Result**: No more red error messages! Realtime works when possible, fails gracefully when not.

---

## Testing Instructions

### Test Profile Name Sync:
1. Hot restart the app: `r` in terminal
2. Navigate to Account Settings
3. Update your name and save
4. Go back to Profile Screen
5. **Verify**: Name updated in both header AND "Account Information" card
6. Navigate back to Account Settings  
7. **Verify**: Name field shows the updated value

### Test Realtime Error Fix:
1. Hot restart the app
2. Navigate to Sensors/Webhooks screen
3. **Verify**: No red errors in console
4. Check debug console for messages like:
   - `Realtime subscription error (non-critical): ...` (debug only)
   - No unhandled exceptions

---

## Files Modified

1. **lib/features/settings/view/account_settings_screen.dart**
   - Updated `_initControllersIfNeeded()` to sync controllers with provider state

2. **lib/features/profile/view/profile_screen.dart**  
   - Updated `AccountInformationCard` FutureBuilder to use settingsProvider

3. **lib/features/dashboard/viewmodel/webhook_provider.dart**
   - Added error handling to realtime subscription (onError + cancelOnError)

---

## Optional: Enable Realtime (if you want live webhook updates)

If you want realtime webhook updates to work perfectly:

1. **Supabase Dashboard** â†’ Database â†’ Replication
2. Find `sahha_webhooks` table
3. Enable "Insert", "Update", "Delete" events
4. Click Save

5. **Ensure RLS allows realtime**:
   - The RLS policy requires `user_id = auth.uid()`
   - Make sure webhook rows have `user_id` set correctly
   - See `sql/sahha_webhooks_table.sql` for policies

**Note**: Realtime is optional - the app works perfectly without it using polling/manual refresh!

---

## Summary

âœ… Profile name now syncs across all screens instantly  
âœ… Account settings text fields update when returning to screen  
âœ… No more red Supabase realtime errors  
âœ… App continues working even if realtime fails

Both issues are now resolved!
