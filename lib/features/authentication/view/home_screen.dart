import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/config/app_routes.dart';
import '../viewmodel/auth_provider.dart';
import '../../../core/components/animated_fade_slide.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;

        return SafeArea(
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(
              backgroundColor: AppColors.primaryGreen,
              title: Text(
                AppStrings.afiaWellness.tr(),
                style: AppTextStyles.appBarTitle,
              ),
              actions: [
                IconButton(
                  icon: const Icon(AppIcons.logout, color: AppColors.white),
                  onPressed: () async {
                    await authProvider.signOut();
                    if (context.mounted) {
                      context.go(AppRoutes.signin);
                    }
                  },
                ),
              ],
            ),
            body: Center(
              child: AppFadeSlide(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.checkCircle,
                      size: 80.sp,
                      color: AppColors.primaryGreen,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      AppStrings.welcomeToAfiaWellness.tr(),
                      style: AppTextStyles.heading3,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      AppStrings.emailVerifiedSuccessfully.tr(),
                      style: AppTextStyles.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    if (user?.email != null)
                      Text(
                        '${AppStrings.emailLabel.tr()}${user!.email}',
                        style: AppTextStyles.emailText,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
