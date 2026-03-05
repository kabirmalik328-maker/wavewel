# Sahha User Profile - Quick Reference Card

Ye quick reference card hai jo aapko Sahha authentication methods ka fast overview provide karta hai.

---

## 🚀 Quick Start

```dart
import 'package:afiawellness/core/services/sahha_user_profile_service.dart';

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

## 📖 Method Reference

### 1️⃣ authenticateWithSDK()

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

### 2️⃣ authenticateWithToken()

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

### 3️⃣ authenticateCurrentUser()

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

### 4️⃣ isAuthenticated()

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

### 5️⃣ getProfileToken()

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

### 6️⃣ deauthenticate()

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

### 7️⃣ switchUser()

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

## 🔥 Common Patterns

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

## ⚠️ Important Rules

### External ID

✅ **DO:**
- Use anonymous UUIDs
- Keep it unique per user
- Same ID across devices for same user

❌ **DON'T:**
- Use email addresses
- Use usernames
- Use phone numbers
- Use any personal info

### Security

✅ **DO:**
- Check authentication before accessing features
- Handle errors properly
- Store credentials securely
- Use server for sensitive operations

❌ **DON'T:**
- Hardcode App ID/Secret in production
- Assume user is authenticated
- Ignore error handling
- Expose tokens in logs

---

## 🎯 Decision Tree

**When to use which method?**

```
Need to authenticate?
├─ Have server tokens?
│  └─ Use authenticateWithToken()
├─ Have custom External ID?
│  └─ Use authenticateWithSDK()
└─ Want automatic setup?
   └─ Use authenticateCurrentUser()

Need to check status?
└─ Use isAuthenticated()

Need token for API?
└─ Use getProfileToken()

Need to logout?
├─ Single user?
│  └─ Use deauthenticate()
└─ Switching users?
   └─ Use switchUser()
```

---

## 🧪 Testing

### Access Demo Screen

```dart
// In your app
Navigator.pushNamed(context, '/sahha-profile-demo');

// Or using GoRouter
context.push('/sahha-profile-demo');
```

### Test All Methods

Demo screen provides interactive testing for:
- ✅ All authentication methods
- ✅ Real-time status display
- ✅ Token retrieval
- ✅ User switching
- ✅ Deauthentication

---

## 📊 Return Values Reference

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

## 🐛 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Authentication fails | Check Internet, verify credentials |
| Token is null | Check if authenticated first |
| Can't access features | Call `isAuthenticated()` first |
| Switch user not working | Deauthenticate first, then switch |

---

## 📞 Quick Support

**Files:**
- Service: `lib/core/services/sahha_user_profile_service.dart`
- Demo: `lib/features/authentication/view/sahha_profile_demo_screen.dart`
- Guide: `SAHHA_USER_PROFILE_GUIDE.md`

**External Resources:**
- [Sahha Docs](https://docs.sahha.ai)
- [Dashboard](https://dashboard.sahha.ai)
- [API Reference](https://docs.sahha.ai/reference)

---

## 💡 Pro Tips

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

## ⚡ One-Liners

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

**Happy Coding!** 🚀
