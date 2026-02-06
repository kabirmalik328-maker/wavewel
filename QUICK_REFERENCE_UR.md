# قوائك رجوع — Quick Reference Guide

اس quick reference guide میں تمام changes کا خلاصہ ہے جو آپ نے refactoring کے دوران کیے ہیں۔

## کیا تبدیل ہوا؟ (What Changed?)

### 1. **Landscape Support** — تمام screens اب landscape orientation میں responsive ہیں
- Portrait اور landscape دونوں میں بہتر layout
- Automatic padding اور spacing adjustments
- Content width constraints landscape کے لیے

### 2. **Hardcoded Values ختم** — سب colors, sizes, shadows اب utils میں ہیں
- تمام Color(0x...) values → `AppColors` constants
- تمام hardcoded sizes → responsive units (.w, .h, .sp, .r)
- Shadows کے لیے `AppShadows` utility class

### 3. **setState بند** — Provider pattern استعمال
- Password visibility toggle → `authProvider.toggleObscurePasswordSignIn()`
- Remember Me checkbox → `authProvider.setRememberMe(value)`
- Accept Terms checkbox → `authProvider.setAcceptedTerms(value)`

## استعمال کیسے کریں؟ (How to Use?)

### Colors اور Shadows

```dart
// ❌ پرانا طریقہ (Old way)
Container(
  color: Color(0xFF009966),
  boxShadow: [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 8,
    ),
  ],
)

// ✅ نیا طریقہ (New way)
Container(
  color: AppColors.primaryGreen,
  boxShadow: AppShadows.cardShadow,
)
```

### Responsive Sizes

```dart
// ❌ پرانا طریقہ (Old way)
SizedBox(width: 24, height: 24)
Container(width: 300, height: 400)
BorderSide(width: 1)

// ✅ نیا طریقہ (New way)
SizedBox(width: 24.w, height: 24.h)
Container(width: 300.w, height: 400.h)
BorderSide(width: 1.w)
```

### State Management

```dart
// ❌ پرانا طریقہ (Old way)
class MyScreen extends StatefulWidget {
  bool _obscurePassword = true;
  
  IconButton(
    onPressed: () {
      setState(() {
        _obscurePassword = !_obscurePassword;
      });
    },
  )
}

// ✅ نیا طریقہ (New way)
class MyScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    
    IconButton(
      onPressed: authProvider.toggleObscurePasswordSignIn,
    )
  }
}
```

### Landscape Support

```dart
// نئے screen بناتے وقت یہ pattern استعمال کریں
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      padding: AppResponsive.getResponsivePadding(context), // ✅
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppResponsive.getMaxWidth(context), // ✅
          ),
          child: YourContent(),
        ),
      ),
    ),
  );
}
```

## نئی Files

1. **`lib/core/utils/app_shadows.dart`** — Shadow definitions
2. **`lib/core/utils/utils.dart`** — Central export file
3. **`REFACTORING_SUMMARY.md`** — تفصیلی documentation
4. **`UNUSED_CONSTANTS.md`** — استعمال نہیں ہونے والے constants کی list

## Import کیسے کریں؟

```dart
// ایک import سے سب کچھ
import 'package:afiawellness/core/utils/utils.dart';

// اب استعمال کریں:
AppColors.primaryGreen
AppShadows.cardShadow
AppTextStyles.heading1
AppResponsive.isLandscape(context)
```

## Provider State کے Functions

### AuthProvider میں نئے methods:

```dart
// Password visibility
authProvider.toggleObscurePasswordSignIn()      // Sign-in screen
authProvider.toggleObscurePasswordSignUp()      // Sign-up screen
authProvider.obscurePasswordSignIn             // getter (bool)
authProvider.obscurePasswordSignUp             // getter (bool)

// Checkboxes
authProvider.setRememberMe(true/false)
authProvider.setAcceptedTerms(true/false)
authProvider.rememberMe                        // getter (bool)
authProvider.acceptedTerms                     // getter (bool)
```

## Testing Checklist

- [ ] App portrait میں چل رہی ہے؟
- [ ] App landscape میں چل رہی ہے؟
- [ ] Password visibility toggle کام کر رہا ہے؟
- [ ] Remember Me checkbox کام کر رہا ہے؟
- [ ] Accept Terms checkbox کام کر رہا ہے؟
- [ ] تمام colors صحیح show ہو رہے ہیں؟
- [ ] Shadows design کے مطابق ہیں؟
- [ ] Google OAuth کام کر رہا ہے؟
- [ ] Apple OAuth کام کر رہا ہے؟
- [ ] Biometric authentication کام کر رہی ہے؟

## اگر کوئی مسئلہ آئے (Troubleshooting)

### Error: "Undefined name 'AppShadows'"
**حل:** Import کریں:
```dart
import 'package:afiawellness/core/utils/app_shadows.dart';
// یا
import 'package:afiawellness/core/utils/utils.dart';
```

### Error: "The method 'toggleObscurePasswordSignIn' isn't defined"
**حل:** Make sure you're using `context.watch<AuthProvider>()` یا `context.read<AuthProvider>()`

### Layout landscape میں ٹھیک نہیں
**حل:** Check کریں کہ آپ نے `AppResponsive.getResponsivePadding(context)` اور `AppResponsive.getMaxWidth(context)` استعمال کیا ہے

## فوائد (Benefits)

- ✅ **Maintainability** — ایک جگہ سے سب کچھ update کریں
- ✅ **Consistency** — ہر جگہ same colors, shadows, styles
- ✅ **Readability** — Code آسان پڑھنے کے لیے
- ✅ **Landscape Support** — Tablet اور landscape mode support
- ✅ **Better Testing** — Provider pattern سے testing آسان
- ✅ **Performance** — setState کی بجائے optimized updates

---

**تاریخ:** 6 فروری 2026  
**اثر:** بہتر code quality اور landscape responsiveness
