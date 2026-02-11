import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/auth_callback_provider.dart';
import '../../../core/components/animated_fade_slide.dart';

class AuthCallbackScreen extends StatelessWidget {
  const AuthCallbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthCallbackProvider(
        authProvider: context.read<AuthProvider>(),
      )..start(),
      child: Consumer<AuthCallbackProvider>(
        builder: (context, provider, child) {
          final target = provider.target;
          if (target != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) {
                return;
              }
              context.push(target);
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
                          CircularProgressIndicator(
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            AppStrings.loading.tr(),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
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
