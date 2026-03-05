# Sahha User Profile Management Guide

Complete guide for managing Sahha User Profiles in your Flutter application.

## 📋 Table of Contents

1. [Overview](#overview)
2. [Installation](#installation)
3. [Core Concepts](#core-concepts)
4. [Authentication Methods](#authentication-methods)
5. [Usage Examples](#usage-examples)
6. [Best Practices](#best-practices)
7. [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

Sahha SDK user profiles ko manage karne ke liye powerful methods provide karta hai. Is guide mein aap seekhenge:

- ✅ User profiles ko kaise authenticate karen
- ✅ External IDs ko kaise properly use karen
- ✅ Authentication status kaise check karen
- ✅ Profile tokens kaise retrieve karen
- ✅ Users ke beech kaise switch karen

## 📦 Installation

### Files Created

Ye guide implement karne ke liye ye files create ki gayi hain:

1. **`lib/core/services/sahha_user_profile_service.dart`**
   - Main service file with all authentication methods
   - Production-ready code with proper error handling
   - Detailed documentation in Urdu/English

2. **`lib/features/authentication/view/sahha_profile_demo_screen.dart`**
   - Interactive demo screen
   - Testing aur development ke liye
   - All methods ka live demonstration

3. **`SAHHA_USER_PROFILE_GUIDE.md`** (ye file)
   - Complete documentation
   - Usage examples
   - Best practices

### Import in Your Code

```dart
import 'package:afiawellness/core/services/sahha_user_profile_service.dart';
```

---

## 🔑 Core Concepts

### External ID

**External ID** ek unique identifier hai jo aap apne har user ko dete hain. Ye ID:

- ✅ **Unique** honi chahiye har user ke liye
- ✅ **Anonymous** honi chahiye (UUID format recommended)
- ✅ **Consistent** honi chahiye (same user = same ID across devices)
- ❌ **Personal info nahi** (email, username, etc.)

**Good Examples:**
```
123e4567-e89b-12d3-a456-426614174000
abcd1234-5678-90ef-ghij-klmnopqrstuv
user-9f8c7d6e-4a3b-2c1d-0e9f-8a7b6c5d4e3f
```

**Bad Examples (DO NOT USE):**
```
john.doe@email.com          ❌ (Email)
user_johndoe123             ❌ (Username)
+1234567890                 ❌ (Phone number)
```

### App ID & App Secret

Ye credentials aapko Sahha Dashboard se milte hain:

1. Login to [Sahha Dashboard](https://dashboard.sahha.ai)
2. Navigate to **API Keys** tab
3. Copy your `appId` and `appSecret`

⚠️ **Security Warning:**
- Production mein in values ko code mein directly store **na** karein
- Server se fetch karein aur securely store karein
- `.gitignore` mein add karein agar local file mein rakhen

---

## 🔐 Authentication Methods

### Method 1: Authenticate with SDK

**Use Case:** Simple authentication using External ID

```dart
Future<void> authenticateUser() async {
  final success = await SahhaUserProfileService.authenticateWithSDK(
    externalId: '123e4567-e89b-12d3-a456-426614174000',
  );
  
  if (success) {
    print('✅ User authenticated!');
  } else {
    print('❌ Authentication failed');
  }
}
```

**Parameters:**
- `externalId` (required): Unique user identifier
- `appId` (optional): Override default App ID
- `appSecret` (optional): Override default App Secret

**Returns:** `bool` - true if successful

---

### Method 2: Authenticate with Token

**Use Case:** Server-generated tokens use karna

```dart
Future<void> authenticateWithServerTokens() async {
  // Step 1: Server se tokens fetch karein
  final response = await yourServerAPI.getSahhaTokens(userId);
  
  // Step 2: SDK ko tokens pass karein
  final success = await SahhaUserProfileService.authenticateWithToken(
    profileToken: response['profileToken'],
    refreshToken: response['refreshToken'],
  );
  
  if (success) {
    print('✅ Authenticated with tokens!');
  }
}
```

**Parameters:**
- `profileToken` (required): Profile access token
- `refreshToken` (required): Token refresh key

**Returns:** `bool` - true if successful

---

### Method 3: Authenticate Current User

**Use Case:** Currently logged-in Supabase user ko automatically authenticate karna

```dart
Future<void> authenticateCurrentUser() async {
  final result = await SahhaUserProfileService.authenticateCurrentUser();
  
  if (result['success']) {
    print('✅ Success!');
    print('External ID: ${result['externalId']}');
    print('User ID: ${result['userId']}');
  } else {
    print('❌ Error: ${result['error']}');
  }
}
```

**What it does:**
1. Current Supabase user ko check karta hai
2. User ID se External ID generate karta hai
3. Sahha SDK configure aur authenticate karta hai
4. Status verify karta hai

**Returns:** `Map<String, dynamic>` with keys:
- `success` (bool)
- `externalId` (String)
- `userId` (String)
- `error` (String) - if failed

---

### Method 4: Check Authentication

**Use Case:** User authenticated hai ya nahi check karna

```dart
Future<void> checkAuthStatus() async {
  final isAuthenticated = await SahhaUserProfileService.isAuthenticated();
  
  if (isAuthenticated) {
    print('✅ User is authenticated');
    // Access Sahha features
  } else {
    print('❌ User not authenticated');
    // Show authentication screen
  }
}
```

**Returns:** `bool` - true if authenticated

**Use this:**
- Before accessing Sahha features
- On app startup
- After login/logout

---

### Method 5: Get Profile Token

**Use Case:** Current user ka profile token retrieve karna

```dart
Future<void> getToken() async {
  final token = await SahhaUserProfileService.getProfileToken();
  
  if (token != null) {
    print('Profile Token: $token');
    // Use token for API calls
  } else {
    print('No token available');
  }
}
```

**Returns:** `String?` - token if available, null otherwise

**Use this token for:**
- Direct API calls to Sahha
- Custom integrations
- Server-side processing

---

### Method 6: Deauthenticate

**Use Case:** Current user ko logout karna

```dart
Future<void> logoutUser() async {
  final success = await SahhaUserProfileService.deauthenticate();
  
  if (success) {
    print('✅ User logged out');
  }
}
```

**Returns:** `bool` - true if successful

**Use this:**
- During logout
- Before switching users
- When clearing app data

---

### Method 7: Switch User

**Use Case:** Ek user se doosre user pe switch karna

```dart
Future<void> switchToNewUser() async {
  final result = await SahhaUserProfileService.switchUser(
    newExternalId: 'new-user-uuid',
  );
  
  if (result['success']) {
    print('✅ Switched to new user!');
  } else {
    print('❌ Error: ${result['error']}');
  }
}
```

**What it does:**
1. Current user ko deauthenticate karta hai
2. new user ko authenticate karta hai
3. SDK automatically tokens manage karta hai

**Returns:** `Map<String, dynamic>` with keys:
- `success` (bool)
- `externalId` (String)
- `error` (String) - if failed

---

## 💡 Usage Examples

### Example 1: Login Flow

```dart
class LoginScreen extends StatefulWidget {
  // ... widget code
}

class _LoginScreenState extends State<LoginScreen> {
  Future<void> handleLogin() async {
    // Step 1: Login to Supabase
    final response = await Supabase.instance.client.auth.signInWithPassword(
      email: emailController.text,
      password: passwordController.text,
    );
    
    if (response.user != null) {
      // Step 2: Authenticate with Sahha
      final sahhaResult = await SahhaUserProfileService.authenticateCurrentUser();
      
      if (sahhaResult['success']) {
        // Step 3: Navigate to home
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        showError('Sahha authentication failed');
      }
    }
  }
}
```

---

### Example 2: App Startup

```dart
class SplashScreen extends StatefulWidget {
  // ... widget code
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }
  
  Future<void> _initialize() async {
    // Check Supabase session
    final session = Supabase.instance.client.auth.currentSession;
    
    if (session != null) {
      // User is logged in - check Sahha authentication
      final isAuthenticated = await SahhaUserProfileService.isAuthenticated();
      
      if (!isAuthenticated) {
        // Re-authenticate with Sahha
        await SahhaUserProfileService.authenticateCurrentUser();
      }
      
      // Navigate to home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // Navigate to login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }
}
```

---

### Example 3: Profile Screen

```dart
class ProfileScreen extends StatefulWidget {
  // ... widget code
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _profileToken;
  bool _isAuthenticated = false;
  
  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }
  
  Future<void> _loadProfileData() async {
    final isAuth = await SahhaUserProfileService.isAuthenticated();
    final token = await SahhaUserProfileService.getProfileToken();
    
    setState(() {
      _isAuthenticated = isAuth;
      _profileToken = token;
    });
  }
  
  Future<void> _handleLogout() async {
    // Logout from Sahha
    await SahhaUserProfileService.deauthenticate();
    
    // Logout from Supabase
    await Supabase.instance.client.auth.signOut();
    
    // Navigate to login
    Navigator.pushReplacementNamed(context, '/login');
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Column(
        children: [
          ListTile(
            title: Text('Sahha Status'),
            subtitle: Text(_isAuthenticated ? 'Authenticated' : 'Not Authenticated'),
            trailing: Icon(
              _isAuthenticated ? Icons.check_circle : Icons.cancel,
              color: _isAuthenticated ? Colors.green : Colors.red,
            ),
          ),
          if (_profileToken != null)
            ListTile(
              title: Text('Profile Token'),
              subtitle: Text('Available'),
              trailing: Icon(Icons.vpn_key),
            ),
          ElevatedButton(
            onPressed: _handleLogout,
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }
}
```

---

### Example 4: Before Accessing Sensors

```dart
class SensorsScreen extends StatefulWidget {
  // ... widget code
}

class _SensorsScreenState extends State<SensorsScreen> {
  Future<void> enableSensors() async {
    // ALWAYS check authentication first
    final isAuthenticated = await SahhaUserProfileService.isAuthenticated();
    
    if (!isAuthenticated) {
      // Show authentication dialog
      final shouldAuth = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Authentication Required'),
          content: Text('Please authenticate to access health sensors'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Authenticate'),
            ),
          ],
        ),
      );
      
      if (shouldAuth == true) {
        final result = await SahhaUserProfileService.authenticateCurrentUser();
        if (!result['success']) {
          showError('Authentication failed');
          return;
        }
      } else {
        return;
      }
    }
    
    // Now safe to access sensors
    await SahhaSensorsService.enableSensors([
      SahhaSensor.sleep,
      SahhaSensor.steps,
    ]);
  }
}
```

---

## ✅ Best Practices

### 1. External ID Generation

```dart
// ✅ GOOD: Anonymous UUID
import 'package:uuid/uuid.dart';

String generateExternalId() {
  return const Uuid().v4();
  // Output: "123e4567-e89b-12d3-a456-426614174000"
}

// ❌ BAD: Using personal information
String badExternalId(User user) {
  return user.email; // NEVER DO THIS!
}
```

---

### 2. Check Before Access

```dart
// ✅ GOOD: Always check authentication first
Future<void> accessSahhaFeature() async {
  final isAuth = await SahhaUserProfileService.isAuthenticated();
  
  if (!isAuth) {
    // Handle unauthenticated state
    return;
  }
  
  // Safe to proceed
  final data = await SahhaService.fetchData();
}

// ❌ BAD: Assuming user is authenticated
Future<void> badAccessPattern() async {
  // This will fail if user not authenticated!
  final data = await SahhaService.fetchData();
}
```

---

### 3. Error Handling

```dart
// ✅ GOOD: Proper error handling
Future<void> authenticateUser() async {
  try {
    final success = await SahhaUserProfileService.authenticateWithSDK(
      externalId: userId,
    );
    
    if (success) {
      // Handle success
    } else {
      // Handle failure
      showError('Authentication failed');
    }
  } catch (e) {
    // Handle exception
    showError('Error: $e');
  }
}

// ❌ BAD: No error handling
Future<void> badAuthenticate() async {
  await SahhaUserProfileService.authenticateWithSDK(externalId: userId);
  // What if it fails? No way to know!
}
```

---

### 4. Logout Flow

```dart
// ✅ GOOD: Complete logout
Future<void> completeLogout() async {
  // 1. Deauthenticate from Sahha
  await SahhaUserProfileService.deauthenticate();
  
  // 2. Logout from Supabase
  await Supabase.instance.client.auth.signOut();
  
  // 3. Clear local data
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  
  // 4. Navigate to login
  Navigator.pushReplacementNamed(context, '/login');
}

// ❌ BAD: Incomplete logout
Future<void> badLogout() async {
  await Supabase.instance.client.auth.signOut();
  // Forgot to deauthenticate Sahha!
}
```

---

### 5. Security

```dart
// ✅ GOOD: Fetch credentials from server
Future<void> secureAuthentication() async {
  final credentials = await yourServer.getSahhaCredentials();
  
  await SahhaUserProfileService.authenticateWithSDK(
    externalId: credentials.externalId,
  );
}

// ❌ BAD: Hardcoded credentials
const String APP_ID = 'my-app-id';  // DON'T DO THIS!
const String APP_SECRET = 'my-secret';  // NEVER DO THIS!
```

---

## 🧪 Testing

### Demo Screen

Testing ke liye demo screen use karein:

```dart
// Navigate to demo screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => SahhaProfileDemoScreen(),
  ),
);
```

Demo screen mein aap kar sakte hain:
- ✅ All authentication methods test kar sakte hain
- ✅ Real-time status dekh sakte hain
- ✅ Different External IDs try kar sakte hain
- ✅ Token retrieval test kar sakte hain

---

## 🐛 Troubleshooting

### Problem 1: Authentication Fails

**Symptoms:**
```
❌ Authentication failed
```

**Solutions:**
1. Check Internet connection
2. Verify App ID and App Secret
3. Ensure External ID is valid (1-100 characters)
4. Check Sahha Dashboard for errors

---

### Problem 2: Token is Null

**Symptoms:**
```
❌ Profile token is null
```

**Solutions:**
1. User may not be authenticated
2. Call `isAuthenticated()` first to check
3. Re-authenticate if needed
4. Check network connectivity

---

### Problem 3: Can't Access Sahha Features

**Symptoms:**
```
Error: User not authenticated
```

**Solutions:**
```dart
// Always check authentication first
final isAuth = await SahhaUserProfileService.isAuthenticated();

if (!isAuth) {
  await SahhaUserProfileService.authenticateCurrentUser();
}

// Now safe to proceed
```

---

### Problem 4: Switch User Not Working

**Symptoms:**
```
❌ Switch user failed
```

**Solutions:**
```dart
// Ensure proper deauthentication first
await SahhaUserProfileService.deauthenticate();

// Wait a moment
await Future.delayed(Duration(milliseconds: 500));

// Then authenticate new user
await SahhaUserProfileService.authenticateWithSDK(
  externalId: newUserId,
);
```

---

## 📚 Additional Resources

- [Sahha Official Documentation](https://docs.sahha.ai)
- [Sahha Dashboard](https://dashboard.sahha.ai)
- [Sahha API Reference](https://docs.sahha.ai/reference)
- [Flutter SDK GitHub](https://github.com/sahha-ai/sahha-flutter)

---

## 🎓 Summary

**Essential Methods:**

| Method | Use Case | Returns |
|--------|----------|---------|
| `authenticateWithSDK()` | Login with External ID | `bool` |
| `authenticateWithToken()` | Login with server tokens | `bool` |
| `authenticateCurrentUser()` | Auto-login current user | `Map` |
| `isAuthenticated()` | Check auth status | `bool` |
| `getProfileToken()` | Get current token | `String?` |
| `deauthenticate()` | Logout user | `bool` |
| `switchUser()` | Change users | `Map` |

**Quick Start:**

```dart
// 1. Login to Supabase
await Supabase.instance.client.auth.signInWithPassword(...);

// 2. Authenticate with Sahha
final result = await SahhaUserProfileService.authenticateCurrentUser();

// 3. Check status
final isAuth = await SahhaUserProfileService.isAuthenticated();

// 4. Access Sahha features
if (isAuth) {
  // Safe to use Sahha!
}
```

---

## ✨ Conclusion

Ab aap complete Sahha User Profile management kar sakte hain! 

Key Points:
- ✅ Always use anonymous External IDs
- ✅ Check authentication before accessing features
- ✅ Handle errors properly
- ✅ Keep credentials secure
- ✅ Test with demo screen

Happy Coding! 🚀
