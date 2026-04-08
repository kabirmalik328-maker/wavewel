import 'package:afiawellness/features/auth/controller/loading_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../shared/components/animated_fade_slide.dart';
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
          final controller = LoadingScreenController(
            context: context,
            authProvider: authProvider,
          );

          final shouldNavigate = controller.shouldNavigate(
            isOAuthFlow: AuthProvider.oauthInProgress,
            shouldNavigateFromProvider: provider.shouldNavigate,
          );

          if (shouldNavigate && !provider.navigationTriggered) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!context.mounted) {
                return;
              }
              if (provider.navigationTriggered) {
                return;
              }

              provider.markNavigationTriggered();
              final didNavigate = await controller.navigateFromLoading();
              if (!didNavigate && context.mounted) {
                provider.resetNavigationTrigger();
              }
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
