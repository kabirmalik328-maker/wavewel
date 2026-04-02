# MVVM Structure Applied

This project now follows the requested MVVM folder pattern directly.

## Active Structure

- `lib/app/`
- `lib/core/`
- `lib/features/auth/`
- `lib/features/dashboard/`
- `lib/features/notifications/`
- `lib/features/profile/`
- `lib/features/settings/`
- `lib/shared/`

## Notes

- Old duplicate feature folders such as `authentication`, `home`, `menu`, `plans`, `wearables`, `sensors`, `exercise`, and `demographics` were merged into the allowed MVVM structure.
- `controllers/` folders were removed from features and their files were moved under `viewmodel/`.
- Shared reusable UI and services were moved under `lib/shared/`.
- App configuration and routing files were aligned under `lib/app/`.

## Compatibility Files

Some lightweight bridge files remain inside allowed folders, for example:

- `features/auth/view/login_screen.dart`
- `features/auth/viewmodel/auth_viewmodel.dart`
- `features/auth/services/auth_api_service.dart`
- `features/dashboard/view/dashboard_screen.dart`

These keep imports stable while preserving the requested folder pattern.
