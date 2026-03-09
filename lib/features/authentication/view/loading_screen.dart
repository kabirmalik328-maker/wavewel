import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../settings/view/account_settings_screen.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/loading_screen_providers.dart';
import 'widgets/logo_with_glow_widget.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoadingScreenProvider()..start(),
      child: Consumer2<LoadingScreenProvider, AuthProvider>(
        builder: (context, provider, authProvider, child) {
          final user = SupabaseService.auth.currentUser;
          final isOAuthFlow = AuthProvider.oauthInProgress;

          // OAuth/email verification should not be interrupted by timer redirects.
          if (isOAuthFlow || user != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) {
                return;
              }
              _navigateFromLoading(context, authProvider);
            });
          } else if (provider.shouldNavigate) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) {
                return;
              }
              _navigateFromLoading(context, authProvider);
            });
          }

          return OrientationBuilder(
            builder: (context, orientation) {
              return SafeArea(
                child: Scaffold(
                  backgroundColor: AppColors.backgroundColor,
                  body: Center(
                    child: AppFadeSlide(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const LogoWithGlowWidget(),

                          
                          Text(
                            AppStrings.afia.tr(),
                            style: AppTextStyles.loadingTitle,
                          ),

                          SizedBox(height: 8.h),

                          Text(
                            AppStrings.beWell.tr(),
                            style: AppTextStyles.heading4,
                          ),

                          SizedBox(height: 4.h),

                          Text(
                            AppStrings.yourWellnessCompanion.tr(),
                            style: AppTextStyles.subtitle1,
                          ),

                          SizedBox(height: 48.h),

                          ThreeDotLoader(
                            dotSize: 10.sp,
                            spacing: 12.w,
                            color: AppColors.primaryGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

 Future<void> _navigateFromLoading(
  BuildContext context,
  AuthProvider authProvider,
 ) async {
  final prefs = await SharedPreferences.getInstance();
    await _maybeRequestNotificationPermission(prefs);
    if (!context.mounted) return;

  final user = SupabaseService.auth.currentUser;
  final isOAuthFlow = AuthProvider.oauthInProgress;

  // Keep waiting while OAuth is still in progress and no session has arrived yet.
  if (isOAuthFlow && user == null) {
    return;
  }
  
  final returnAfter = prefs.getString('return_after_loading');
  if (returnAfter != null && returnAfter == AppStrings.accountSettings.tr()) {
    await prefs.remove('return_after_loading');
    if (!context.mounted) return;
    
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AccountSettingsScreen()));
    return;
  }

  final isFirstTime = prefs.getBool('first_time_user') ?? true;

  
  if (isFirstTime) {
    if (!context.mounted) return;
    context.go(AppRoutes.onboarding);
    return;
  }

  
  if (SupabaseService.auth.currentUser == null) {
    if (!context.mounted) return;
    context.go(AppRoutes.signin);
    return;
  }

  final currentUser = SupabaseService.auth.currentUser!;

  final provider = (currentUser.appMetadata['provider']?.toString() ?? '').toLowerCase();
  final isEmailProvider = provider.isEmpty || provider == 'email';
  final verified = currentUser.emailConfirmedAt != null;

  if (isEmailProvider && !verified) {
    if (!context.mounted) return;
    context.go(AppRoutes.emailVerification);
  } else {
    if (!context.mounted) return;
    context.go(AppRoutes.home);
  }
}

Future<void> _maybeRequestNotificationPermission(SharedPreferences prefs) async {
  const promptKey = 'notification_permission_prompted';
  if (prefs.getBool(promptKey) == true) return;

  try {
    await LocalNotificationService.requestNotificationPermission();
  } catch (_) {
    // Best-effort prompt only.
  } finally {
    await prefs.setBool(promptKey, true);
  }
}


}

class ThreeDotLoader extends StatelessWidget {
  final double dotSize;
  final double spacing;
  final Color? color;

  const ThreeDotLoader({
    super.key,
    this.dotSize = 10,
    this.spacing = 12,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? AppColors.primaryGreen;
    return ChangeNotifierProvider(
      create: (_) => DotLoaderProvider()..start(),
      child: Consumer<DotLoaderProvider>(
        builder: (context, provider, child) {
          return SizedBox(
            width: (dotSize * 3) + (spacing * 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _AnimatedDot(
                  active: provider.activeIndex == 0,
                  size: dotSize,
                  color: baseColor,
                ),
                SizedBox(width: spacing),
                _AnimatedDot(
                  active: provider.activeIndex == 1,
                  size: dotSize,
                  color: baseColor,
                ),
                SizedBox(width: spacing),
                _AnimatedDot(
                  active: provider.activeIndex == 2,
                  size: dotSize,
                  color: baseColor,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedDot extends StatelessWidget {
  final bool active;
  final double size;
  final Color color;

  const _AnimatedDot({
    required this.active,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.0 : 0.4,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: active ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: DotWidget(size: size, color: color),
      ),
    );
  }
}

class DotWidget extends StatelessWidget {
  final double size;
  final Color color;

  const DotWidget({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
