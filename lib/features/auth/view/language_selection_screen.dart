import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_responsive.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/utils/app_colors.dart';
import '../../../shared/services/notification_service.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/components/animated_fade_slide.dart';
import '../../../shared/components/responsive_scaffold.dart';
import '../../../shared/components/gradient_button.dart';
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
  void initState() {
    super.initState();
    _ensureIntroDefaults();
  }

  Future<void> _ensureIntroDefaults() async {
    final hasSeenScreen = await LanguageScreenHelper.hasSeenLanguageScreen();
    if (!mounted || hasSeenScreen) return;

    final languageProvider = context.read<LanguageProvider>();
    if (languageProvider.selectedLanguage != 'en') {
      await languageProvider.setLanguage('en');
    }

    if (!mounted) return;
    if (context.locale.languageCode != 'en') {
      await context.setLocale(const Locale('en'));
    }
  }

  String _screenTitle() => AppStrings.chooseLanguage.tr();

  String _screenSubtitle() =>
      '\u0627\u062E\u062A\u0631 \u0644\u063A\u062A\u0643 \u0627\u0644\u0645\u0641\u0636\u0644\u0629';

  String _languageTitle(String code) {
    if (code == 'en') return AppStrings.english.tr();
    if (code == 'ar') return AppStrings.arabic_native.tr();
    return '';
  }

  String _languageSubtitle(String code) {
    if (code == 'en') return AppStrings.international.tr();
    if (code == 'ar') return AppStrings.arabic_in_english.tr();
    return '';
  }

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
                        _screenTitle(),
                        style: AppTextStyles.languageScreenTitle,
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 6.h),

                      Text(
                        _screenSubtitle(),
                        style: AppTextStyles.subtitle,
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 30.h),

                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          return _LanguageOption(
                            code: 'GB',
                            title: _languageTitle('en'),
                            subtitle: _languageSubtitle('en'),
                            isSelected:
                                languageProvider.selectedLanguage == 'en',
                            onTap: () async {
                              await languageProvider.setLanguage('en');
                              if (!mounted) return;
                              await context.setLocale(const Locale('en'));
                            },
                          );
                        },
                      ),

                      SizedBox(height: 16.h),

                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          return _LanguageOption(
                            code: 'SA',
                            title: _languageTitle('ar'),
                            subtitle: _languageSubtitle('ar'),
                            isSelected:
                                languageProvider.selectedLanguage == 'ar',
                            onTap: () async {
                              await languageProvider.setLanguage('ar');
                              if (!mounted) return;
                              await context.setLocale(const Locale('ar'));
                            },
                          );
                        },
                      ),
                      SizedBox(height: 28.h),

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
                                final selected =
                                    languageProvider.selectedLanguage;
                                if (selected == 'en' || selected == 'ar') {
                                  await context.setLocale(
                                    selected == 'ar'
                                        ? const Locale('ar')
                                        : const Locale('en'),
                                  );
                                  await LanguageScreenHelper.setLanguageScreenSeen();
                                  if (!mounted) return;
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context, selected);
                                    return;
                                  }

                                  context.go(AppRoutes.loading);
                                } else {
                                  NotificationService.show(
                                    context,
                                    'please_select_language'.tr(),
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
              gradient: isSelected ? AppColors.languageSelectedGradient : null,
              color: isSelected ? null : AppColors.white,
              borderRadius: BorderRadius.circular(16.r),

              border: isSelected
                  ? Border.all(
                      color: AppColors.signInGradientStart,
                      width: 1.8.w,
                    )
                  : Border.all(color: AppColors.cardBorderGray, width: 1.8.w),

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
                  : [],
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
