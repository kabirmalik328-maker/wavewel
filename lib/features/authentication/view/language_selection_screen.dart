import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../../../core/components/gradient_button.dart';
import '../viewmodel/language_provider.dart';
import 'widgets/globe_icon_widget.dart';
import 'package:afiawellness/core/utils/language_screen_helper.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return SafeArea(
          child: ResponsiveScaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: AppFadeSlide(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const GlobeIconWidget(),
                      SizedBox(height: 30.h),
                      Text(
                        AppStrings.chooseLanguage.tr(),
                        style: AppTextStyles.languageScreenTitle,
                        textAlign: TextAlign.center,
                        
                      ),

                      SizedBox(height: 6.h),

                      Text(
                        AppStrings.selectYourLanguage.tr(),
                        style: AppTextStyles.subtitle,
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 30.h),

                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          return _LanguageOption(
                            code: 'GB',
                            title: AppStrings.english
                                .tr(), // English / الإنجليزية
                            subtitle: 'english_in_english'
                                .tr(), // English always
                            isSelected:
                                languageProvider.selectedLanguage == 'en',
                            onTap: () async {
                              await languageProvider.setLanguage('en');
                              await context.setLocale(const Locale('en'));
                            },
                          );
                        },
                      ),

                      // SizedBox(height: 16.h),

                      // Consumer<LanguageProvider>(
                      //   builder: (context, languageProvider, child) {
                      //     return _LanguageOption(
                      //       code: 'PK',
                      //       title: 'اردو',
                      //       subtitle: 'Urdu',
                      //       isSelected: languageProvider.selectedLanguage == 'ur',
                      //       onTap: () async {
                      //         await languageProvider.setLanguage('ur');
                      //         if (!mounted) return;
                      //         await context.setLocale(const Locale('ur'));
                      //         if (!mounted) return;
                      //         context.push(AppRoutes.loading);
                      //       },
                      //     );
                      //   },
                      // ),
                      SizedBox(height: 16.h),

                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          return _LanguageOption(
                            code: 'SA',
                            title: AppStrings.arabic
                                .tr(), // العربية when locale=ar
                            subtitle: 'arabic_in_english'.tr(), // Arabic always
                            isSelected:
                                languageProvider.selectedLanguage == 'ar',
                            onTap: () async {
                              await languageProvider.setLanguage('ar');
                              await context.setLocale(const Locale('ar'));
                            },
                          );
                        },
                      ),
                      SizedBox(height: 28.h),

                      // Next button — applies selected language and proceeds
                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          return AppFadeSlide(
                            delay: const Duration(milliseconds: 120),
                            child: GradientButton(
                              text: AppStrings.next.tr(),
                              iconTrailing: true,
                              icon: Icon(
                                AppIcons.arrowForward,
                                color: AppColors.white,
                                size: AppResponsive.getIconSize(context, 20.sp),
                              ),
                              gradient: AppColors.signInGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.signInShadow.withOpacity(
                                    0.20,
                                  ),
                                  offset: Offset(0, 4.h),
                                  blurRadius: 6.r,
                                  spreadRadius: -4.r,
                                ),
                                BoxShadow(
                                  color: AppColors.signInShadow.withOpacity(
                                    0.20,
                                  ),
                                  offset: Offset(0, 10.h),
                                  blurRadius: 15.r,
                                  spreadRadius: -3.r,
                                ),
                              ],
                              onPressed: () async {
                                final selected = languageProvider.selectedLanguage;
                                if (selected == 'en' || selected == 'ar') {
                                  // Mark language screen as seen
                                  await LanguageScreenHelper.setLanguageScreenSeen();
                                  if (!mounted) return;
                                  context.go(AppRoutes.signin);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'please_select_language'.tr(),
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              // selected: soft green vertical gradient background
              gradient: isSelected ? AppColors.languageSelectedGradient : null,
              color: isSelected ? null : AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              // top border when selected, otherwise light border all around
              border: isSelected
                  ? Border.all(
                      color: AppColors.signInGradientStart,
                      width: 1.8.w,
                    )
                  : Border.all(color: AppColors.cardBorderGray, width: 1.8.w),
              // two-layered shadows for selected state to match design
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.signInShadow.withOpacity(0.10),
                        offset: Offset(0, 4.h),
                        blurRadius: 6.r,
                        spreadRadius: -4.r,
                      ),
                      BoxShadow(
                        color: AppColors.signInShadow.withOpacity(0.10),
                        offset: Offset(0, 10.h),
                        blurRadius: 15.r,
                        spreadRadius: -3.r,
                      ),
                    ]
                  : [
                      // BoxShadow(
                      //   color: AppColors.cardShadow,
                      //   blurRadius: 8.r,
                      //   spreadRadius: 2.r,
                      //   offset: Offset(0, 6.h),
                      // ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  width: 47.99.w,
                  height: 47.99.h,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.10),
                        offset: Offset(0, 1.h),
                        blurRadius: 2.r,
                        spreadRadius: -1.r,
                      ),
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.10),
                        offset: Offset(0, 1.h),
                        blurRadius: 3.r,
                        spreadRadius: 0.r,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      code == 'GB' ? AppImages.gbFlag : AppImages.saFlag,
                      width: 28.w,
                      height: 28.h,
                    ),
                  ),
                ),

                SizedBox(width: 16.w),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.languageOptionTitle),
                      Text(
                        subtitle,
                        style: AppTextStyles.languageOptionSubtitle,
                      ),
                    ],
                  ),
                ),

                if (isSelected)
                  Container(
                    width: 36.w,
                    height: 36.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryGreen,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGreen.withAlpha(30),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    child: Center(
                      child: SizedBox(
                        width: 14.w,
                        height: 10.h,
                        child: SvgPicture.asset(
                          AppImages.tick,
                          fit: BoxFit.contain,
                          colorFilter: const ColorFilter.mode(
                            AppColors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
