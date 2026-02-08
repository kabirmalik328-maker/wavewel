import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/gradient_button.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/onboarding_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Consumer<OnboardingProvider>(
            builder: (context, onboardingProvider, child) {
              return Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: TextButton(
                      onPressed: () => context.go(AppRoutes.signin),
                      child: Text(
                        AppStrings.skip.tr(),
                        style: AppTextStyles.skip,
                      ),
                    ),
                  ),

                  SizedBox(height: 40.h),

                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        debugPrint('Page changed to: $index');
                        onboardingProvider.setPage(index);
                      },
                      children: [
                        _OnboardingPage(
                          svgAsset: AppImages.like,
                          iconColor: AppColors.onboardingPink,
                          backgroundColor: AppColors.lightPinkBackground,
                          title: AppStrings.monitorYourHealth.tr(),
                          description: AppStrings.monitorYourHealthDesc.tr(),
                          outerGradientColors: [
                            AppColors.onboardingOuterPinkStart,
                            AppColors.onboardingOuterPinkEnd,
                          ],
                          innerGradientColors: [
                            AppColors.onboardingInnerPinkStart,
                            AppColors.onboardingInnerPinkEnd,
                          ],
                        ),
                        _OnboardingPage(
                          svgAsset: AppImages.flow,
                          iconColor: AppColors.primaryGreen,
                          backgroundColor: AppColors.lightGreenBackground,
                          title: AppStrings.stayActiveHealthy.tr(),
                          description: AppStrings.stayActiveHealthyDesc.tr(),
                          outerGradientColors: [
                            AppColors.onboardingOuterGreenStart,
                            AppColors.onboardingOuterGreenEnd,
                          ],
                          innerGradientColors: [
                            AppColors.onboardingInnerGreenStart,
                            AppColors.onboardingInnerGreenEnd,
                          ],
                        ),
                        _OnboardingPage(
                          svgAsset: AppImages.person,
                          iconColor: AppColors.primaryBlue,
                          backgroundColor: AppColors.lightBlueBackground,
                          title: AppStrings.careForFamily.tr(),
                          description: AppStrings.careForFamilyDesc.tr(),
                          outerGradientColors: [
                            AppColors.onboardingOuterBlueStart,
                            AppColors.onboardingOuterBlueEnd,
                          ],
                          innerGradientColors: [
                            AppColors.onboardingInnerBlueStart,
                            AppColors.onboardingInnerBlueEnd,
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => Container(
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        height: 8.h,
                        width: onboardingProvider.currentPage == index
                            ? 24.w
                            : 8.w,
                        decoration: BoxDecoration(
                          gradient: onboardingProvider.currentPage == index
                              ? AppColors.primaryGradient
                              : null,
                          color: onboardingProvider.currentPage == index
                              ? null
                              : AppColors.borderLight,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: GradientButton(
                      text: onboardingProvider.currentPage == 2
                          ? AppStrings.getStarted.tr()
                          : AppStrings.continue_.tr(),
                      onPressed: () {
                        debugPrint(
                          'Get Started pressed - Current page: ${onboardingProvider.currentPage}',
                        );
                        if (onboardingProvider.currentPage == 2) {
                          debugPrint('Navigating to signin screen');
                          context.go(AppRoutes.signin);
                        } else {
                          debugPrint('Going to next page');
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      icon: Icon(
                        AppIcons.arrowForward,
                        color: AppColors.white,
                        size: 20.sp,
                      ),
                      gradient: AppColors.signInGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.signInShadow.withOpacity(0.20),
                          offset: Offset(0, 4.h),
                          blurRadius: 6.r,
                          spreadRadius: -4.r,
                        ),
                        BoxShadow(
                          color: AppColors.signInShadow.withOpacity(0.20),
                          offset: Offset(0, 10.h),
                          blurRadius: 15.r,
                          spreadRadius: -3.r,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),
                ],
              );
            },
          ),
        ),
      );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String svgAsset;
  final Color iconColor;
  final Color backgroundColor;
  final String title;
  final String description;
  final List<Color> outerGradientColors;
  final List<Color> innerGradientColors;

  const _OnboardingPage({
    required this.svgAsset,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.description,
    required this.outerGradientColors,
    required this.innerGradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight =
              (constraints.maxHeight.isFinite && constraints.maxHeight > 0)
              ? constraints.maxHeight
              : MediaQuery.of(context).size.height;
          final availableWidth =
              (constraints.maxWidth.isFinite && constraints.maxWidth > 0)
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width;

          // Base outer size uses a portion of the smaller dimension so it looks similar in portrait and landscape
          final double baseOuter = (availableHeight * 0.40).clamp(
            80.0,
            availableWidth * 0.6,
          );
          final double outerSize = baseOuter.clamp(80.0, 240.0);
          final double innerSize = (outerSize * 0.66).clamp(56.0, outerSize);
          final double iconSize = (innerSize * 0.50).clamp(28.0, 120.0);

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Two stacked circular backgrounds behind the icon for a layered look
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: outerSize,
                        width: outerSize,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: (outerSize * 0.03).clamp(2.0, 12.0),
                              spreadRadius: -(outerSize * 0.01).clamp(0.5, 6.0),
                              offset: Offset(
                                0,
                                (outerSize * 0.013).clamp(2.0, 12.0),
                              ),
                            ),
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: (outerSize * 0.04).clamp(4.0, 20.0),
                              spreadRadius: -(outerSize * 0.005).clamp(
                                0.5,
                                4.0,
                              ),
                              offset: Offset(
                                0,
                                (outerSize * 0.026).clamp(4.0, 20.0),
                              ),
                            ),
                          ],
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: outerGradientColors,
                          ),
                        ),
                      ),
                      Container(
                        height: innerSize,
                        width: innerSize,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: (innerSize * 0.04).clamp(2.0, 16.0),
                              spreadRadius: -(innerSize * 0.04).clamp(0.5, 6.0),
                              offset: Offset(
                                0,
                                (innerSize * 0.04).clamp(4.0, 16.0),
                              ),
                            ),
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: (innerSize * 0.15).clamp(6.0, 40.0),
                              spreadRadius: -(innerSize * 0.03).clamp(0.5, 6.0),
                              offset: Offset(
                                0,
                                (innerSize * 0.10).clamp(6.0, 40.0),
                              ),
                            ),
                          ],
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: innerGradientColors,
                          ),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            svgAsset,
                            width: iconSize.sp,
                            height: iconSize.sp,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: (availableHeight * 0.04).clamp(8.0, 48.0)),

                  Text(
                    title,
                    style: AppTextStyles.heading1.copyWith(
                      fontSize: (availableHeight * 0.05).clamp(18.0, 30.0),
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 44.w),
                    child: Text(
                      description,
                      style: AppTextStyles.subtitle1.copyWith(
                        fontSize: 16.sp,
                        height: 1.6,
                        color: AppColors.textSecondary.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
