import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/auth/view/widgets/logo_with_glow_widget.dart';
import 'package:afiawellness/features/dashboard/view/exercise/view/widgets/exercise_preview.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ExerciseScreen extends StatelessWidget {
  final bool showBottomNavigation;

  const ExerciseScreen({super.key, this.showBottomNavigation = true});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final hasParentScaffold = Scaffold.maybeOf(context) != null;
    final shouldShowBottomNavigation =
        showBottomNavigation && !hasParentScaffold;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoWithGlowWidget(),

                SizedBox(height: 18.h),

                Text(
                  AppStrings.exercise.tr(),
                  style: AppTextStyles.heading3.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  AppStrings.comingSoon.tr(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.activityCardTextGray,
                  ),
                ),

                SizedBox(height: 12.h),

                GestureDetector(
                  onTap: () {
                    showGeneralDialog(
                      context: context,
                      barrierDismissible: true,
                      barrierLabel: AppStrings.preview.tr(),
                      barrierColor: AppColors.black.withOpacity(0.54),
                      transitionDuration: const Duration(milliseconds: 300),
                      pageBuilder: (context, a1, a2) {
                        return const ExercisePreview();
                      },
                      transitionBuilder: (context, a1, a2, child) {
                        return FadeTransition(
                          opacity: CurvedAnimation(
                            parent: a1,
                            curve: Curves.easeOut,
                          ),
                          child: child,
                        );
                      },
                    );
                  },
                  child: Text(
                    AppStrings.tapToPreview.tr(),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.stableGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: shouldShowBottomNavigation
          ? const AppBottomNavigation(currentIndex: 2)
          : null,
    );
  }
}

