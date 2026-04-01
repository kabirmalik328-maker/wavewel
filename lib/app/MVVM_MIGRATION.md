# MVVM Structure Applied (Non-Breaking)

This project now includes the requested MVVM scaffold:

- `lib/app/`
- `lib/core/constants`, `lib/core/errors`, `lib/core/network`, `lib/core/di`, `lib/core/base`, `lib/core/logger`
- `lib/features/auth/` (adapter to existing `features/authentication`)
- `lib/features/dashboard/` (adapter to existing `features/home`)
- `lib/shared/widgets`, `lib/shared/components`, `lib/shared/services`, `lib/shared/extensions`

## Current Strategy

This migration is **non-breaking**:

- Existing code and screens are unchanged.
- New folders expose compatibility exports to old modules.
- You can migrate imports gradually.

## Phase 2 Status (April 1, 2026)

- Added missing compatibility wrappers under:
  - `lib/features/auth/*`
  - `lib/features/dashboard/*`
  - `lib/app/routes/app_routes.dart`
- Project imports were shifted to MVVM paths:
  - `features/authentication/*` -> `features/auth/*`
  - `features/home/*` -> `features/dashboard/*`
  - `core/config/app_router.dart` -> `app/routes/app_router.dart`
  - `core/config/app_routes.dart` -> `app/routes/app_routes.dart`

This keeps runtime behavior unchanged while aligning app usage with the MVVM folder contract.

## Import Examples

Use new MVVM path:

```dart
import 'package:afiawellness/features/auth/view/login_screen.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/dashboard_screen.dart';
```

These currently map to existing working files under:

- `features/authentication/*`
- `features/home/*`

## Next Step (Optional)

After team alignment, we can move source files physically from old folders to new folders in phases:

1. Auth module
2. Dashboard module
3. Notifications and Settings cleanup
4. Remove legacy adapter exports
