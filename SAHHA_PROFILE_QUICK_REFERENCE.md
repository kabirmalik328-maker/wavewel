# Sahha User Profile - Quick Reference Card

Ye quick reference card hai jo aapko Sahha authentication methods ka fast overview provide karta hai.

---

## ðŸš€ Quick Start

```dart
import 'package:afiawellness/shared/services/sahha_user_profile_service.dart';

// Step 1: Authenticate current user
final result = await SahhaUserProfileService.authenticateCurrentUser();

// Step 2: Check status
final isAuth = await SahhaUserProfileService.isAuthenticated();

// Step 3: Access Sahha features
if (isAuth) {
  // Ready to use!
}
```

---

## ðŸ“– Method Reference

### 1ï¸âƒ£ authenticateWithSDK()

**Purpose:** External ID se authenticate karein

```dart
final success = await SahhaUserProfileService.authenticateWithSDK(
  externalId: 'your-uuid-here',
);
// Returns: bool
```

**Use When:**
- Manual authentication chahiye
- Custom External ID use karni hai
- Server se credentials mil rahe hain

---

### 2ï¸âƒ£ authenticateWithToken()

**Purpose:** Server-generated tokens se authenticate karein

```dart
final success = await SahhaUserProfileService.authenticateWithToken(
  profileToken: 'token-here',
  refreshToken: 'refresh-here',
);
// Returns: bool
```

**Use When:**
- Server pe token generate ho raha hai
- Pre-generated tokens available hain
- API-first authentication flow hai

---

### 3ï¸âƒ£ authenticateCurrentUser()

**Purpose:** Current Supabase user ko automatically authenticate karein

```dart
final result = await SahhaUserProfileService.authenticateCurrentUser();
// Returns: Map {success, externalId, userId, error}
```

**Use When:**
- Login ke baad
- App startup pe
- Quick setup chahiye

---

### 4ï¸âƒ£ isAuthenticated()

**Purpose:** Check karein kya user authenticated hai

```dart
final isAuth = await SahhaUserProfileService.isAuthenticated();
// Returns: bool
```

**Use When:**
- Feature access se pehle (ALWAYS!)
- App startup pe
- After logout/login

---

### 5ï¸âƒ£ getProfileToken()

**Purpose:** Current profile token retrieve karein

```dart
final token = await SahhaUserProfileService.getProfileToken();
// Returns: String? (null if not authenticated)
```

**Use When:**
- API calls ke liye token chahiye
- Custom integration kar rahe hain
- Server ko token bhejni hai

---

### 6ï¸âƒ£ deauthenticate()

**Purpose:** Current user ko logout karein

```dart
final success = await SahhaUserProfileService.deauthenticate();
// Returns: bool
```

**Use When:**
- Logout flow mein
- User switch se pehle
- App data clear kar rahe hain

---

### 7ï¸âƒ£ switchUser()

**Purpose:** Ek user se doosre pe switch karein

```dart
final result = await SahhaUserProfileService.switchUser(
  newExternalId: 'new-user-uuid',
);
// Returns: Map {success, externalId, error}
```

**Use When:**
- Multi-user app hai
- Account switching supported hai
- Admin mode mein

---

## ðŸ”¥ Common Patterns

### Login Flow

```dart
// After Supabase login
await SahhaUserProfileService.authenticateCurrentUser();
```

### Logout Flow

```dart
await SahhaUserProfileService.deauthenticate();
await Supabase.instance.client.auth.signOut();
```

### Check & Authenticate

```dart
final isAuth = await SahhaUserProfileService.isAuthenticated();
if (!isAuth) {
  await SahhaUserProfileService.authenticateCurrentUser();
}
```

### Before Accessing Features

```dart
Future<void> useSahhaFeature() async {
  // ALWAYS check first!
  final isAuth = await SahhaUserProfileService.isAuthenticated();
  if (!isAuth) {
    throw Exception('Not authenticated');
  }
  
  // Now safe to proceed
  final data = await SahhaService.getData();
}
```

---

## âš ï¸ Important Rules

### External ID

âœ… **DO:**
- Use anonymous UUIDs
- Keep it unique per user
- Same ID across devices for same user

âŒ **DON'T:**
- Use email addresses
- Use usernames
- Use phone numbers
- Use any personal info

### Security

âœ… **DO:**
- Check authentication before accessing features
- Handle errors properly
- Store credentials securely
- Use server for sensitive operations

âŒ **DON'T:**
- Hardcode App ID/Secret in production
- Assume user is authenticated
- Ignore error handling
- Expose tokens in logs

---

## ðŸŽ¯ Decision Tree

**When to use which method?**

```
Need to authenticate?
â”œâ”€ Have server tokens?
â”‚  â””â”€ Use authenticateWithToken()
â”œâ”€ Have custom External ID?
â”‚  â””â”€ Use authenticateWithSDK()
â””â”€ Want automatic setup?
   â””â”€ Use authenticateCurrentUser()

Need to check status?
â””â”€ Use isAuthenticated()

Need token for API?
â””â”€ Use getProfileToken()

Need to logout?
â”œâ”€ Single user?
â”‚  â””â”€ Use deauthenticate()
â””â”€ Switching users?
   â””â”€ Use switchUser()
```

---

## ðŸ§ª Testing

### Access Demo Screen

```dart
// In your app
Navigator.pushNamed(context, '/sahha-profile-demo');

// Or using GoRouter
context.push('/sahha-profile-demo');
```

### Test All Methods

Demo screen provides interactive testing for:
- âœ… All authentication methods
- âœ… Real-time status display
- âœ… Token retrieval
- âœ… User switching
- âœ… Deauthentication

---

## ðŸ“Š Return Values Reference

| Method | Success | Failure |
|--------|---------|---------|
| `authenticateWithSDK()` | `true` | `false` |
| `authenticateWithToken()` | `true` | `false` |
| `authenticateCurrentUser()` | `{success: true, externalId: "...", userId: "..."}` | `{success: false, error: "..."}` |
| `isAuthenticated()` | `true` | `false` |
| `getProfileToken()` | `"token..."` | `null` |
| `deauthenticate()` | `true` | `false` |
| `switchUser()` | `{success: true, externalId: "..."}` | `{success: false, error: "..."}` |

---

## ðŸ› Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Authentication fails | Check Internet, verify credentials |
| Token is null | Check if authenticated first |
| Can't access features | Call `isAuthenticated()` first |
| Switch user not working | Deauthenticate first, then switch |

---

## ðŸ“ž Quick Support

**Files:**
- Service: `lib/shared/services/sahha_user_profile_service.dart`
- Demo: `lib/features/auth/view/sahha_profile_demo_screen.dart`
- Guide: `SAHHA_USER_PROFILE_GUIDE.md`

**External Resources:**
- [Sahha Docs](https://docs.sahha.ai)
- [Dashboard](https://dashboard.sahha.ai)
- [API Reference](https://docs.sahha.ai/reference)

---

## ðŸ’¡ Pro Tips

1. **Always check authentication** before accessing Sahha features
2. **Use try-catch** for error handling
3. **Test with demo screen** during development
4. **Keep External IDs anonymous** (UUIDs)
5. **Deauthenticate** properly during logout
6. **Check token availability** before API calls
7. **Handle network errors** gracefully

---

**Last Updated:** Mar 5, 2026  
**Version:** 1.0.0

---

## âš¡ One-Liners

```dart
// Quick authenticate
await SahhaUserProfileService.authenticateCurrentUser();

// Quick check
if (await SahhaUserProfileService.isAuthenticated()) { /* ... */ }

// Quick logout
await SahhaUserProfileService.deauthenticate();

// Quick switch
await SahhaUserProfileService.switchUser(newExternalId: 'uuid');

// Quick token
final token = await SahhaUserProfileService.getProfileToken();
```

---

**Happy Coding!** ðŸš€
