# Unused Constants (Safe to Remove)

This file lists constants that are not currently used in the codebase. You can optionally remove these to keep the code clean.

## AppColors (`lib/core/utils/app_colors.dart`)

### Unused Colors
- `static const Color red = Color(0xFFF1F2CC);`
- `static const Color red1 = Color(0xFDF2F8CC);`
- `static const Color primaryTeal = Color(0xFF1ABC9C);`

**Impact:** None - these colors are not referenced anywhere in the codebase.

**Recommendation:** Remove if you don't plan to use them. Keep if they're part of a design system you might use later.

## Note

All other constants in `AppColors`, `AppTextStyles`, `AppIcons`, `AppAssets`, and `AppImages` are either:
1. Currently in use
2. Part of the public API (exported for potential use)
3. Design system tokens (kept for consistency)

---

**Analysis Date:** February 6, 2026  
**Method:** Searched all .dart files for references to each constant
