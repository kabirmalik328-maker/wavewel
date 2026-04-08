import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
// import '../../viewmodel/home_provider.dart';

class AiHealthTimelineSection extends StatefulWidget {
  const AiHealthTimelineSection({super.key});

  @override
  State<AiHealthTimelineSection> createState() =>
      _AiHealthTimelineSectionState();
}

class _AiHealthTimelineSectionState extends State<AiHealthTimelineSection> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.84, initialPage: 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, viewModel, _) {
        final cards = _buildCards(viewModel);
        final currentIndex = viewModel.aiHealthTimelineIndex;

        final safeIndex = currentIndex >= cards.length
            ? (cards.isEmpty ? 0 : cards.length - 1)
            : currentIndex;

        if (safeIndex != currentIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            viewModel.setAiHealthTimelineIndex(safeIndex);
            if (_pageController.hasClients) {
              _pageController.jumpToPage(safeIndex);
            }
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.aiHealthTimeline.tr(),
                    style: AppTextStyles.sectionTitle,
                  ),
                  Row(
                    children: List.generate(cards.length, (index) {
                      final active = index == safeIndex;
                      return GestureDetector(
                        onTap: () {
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: EdgeInsets.only(left: 6.w),
                          width: active ? 22.w : 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            gradient: active ? AppColors.signInGradient : null,
                            color: active ? null : Color(0xffcad5e2),

                            borderRadius: BorderRadius.circular(999.r),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              height: 350.h,
              width: double.infinity,
              child: PageView.builder(
                controller: _pageController,
                itemCount: cards.length,
                onPageChanged: (index) {
                  if (!mounted || viewModel.aiHealthTimelineIndex == index) {
                    return;
                  }
                  viewModel.setAiHealthTimelineIndex(index);
                },
                itemBuilder: (context, index) {
                  final card = cards[index];
                  final currentIndex = safeIndex;
                  final isActive = index == currentIndex;

                  return AnimatedPadding(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.only(
                      right: 10.w,
                      top: isActive ? 0 : 16.h,
                      bottom: isActive ? 0 : 16.h,
                    ),
                    child: RepaintBoundary(
                      child: _TimelineCard(data: card, active: isActive),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  List<_TimelineCardData> _buildCards(HomeProvider viewModel) {
    final score = viewModel.healthScore.round();
    final label = viewModel.healthScoreLabel;
    final trend = viewModel.wellnessChartData;

    final baseline = trend.isNotEmpty ? trend.last.round() : score;
    final improvement = trend.length >= 2
        ? (trend.last - trend.first).round()
        : 23;

    return [
      _TimelineCardData(
        title: AppStrings.timelineHorizon.tr(),
        period: AppStrings.thirtyDays.tr(),
        accent: const Color(0xFF3598F3),

        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF2F8FF), Color(0xFFE8F3FF)],
        ),
        border: const Color(0xFFCCE3FF),
        iconTileColor: const Color(0xFFE6F2FF),
        badge: null,
        icon: Icons.watch_later_outlined,
        svgIcon: null,
        score: null,
        scoreDenominator: null,
        scoreLabel: null,
        description: AppStrings.timelineHorizonDesc.tr(
          namedArgs: {'pct': '${improvement.abs()}'},
        ),
        insights: [
          AppStrings.timelineHorizonInsight1.tr(
            namedArgs: {'pct': '${improvement.abs()}'},
          ),
          AppStrings.timelineHorizonInsight2.tr(
            namedArgs: {
              'value': viewModel.activityMetrics[1].value,
              'unit': viewModel.activityMetrics[1].unit.replaceFirst('/', ' '),
            },
          ),
          AppStrings.timelineHorizonInsight3.tr(
            namedArgs: {
              'met': '${trend.isEmpty ? 18 : trend.length}',
              'total': '${trend.isEmpty ? 30 : 30}',
            },
          ),
        ],
      ),

      _TimelineCardData(
        title: AppStrings.timelineToday.tr(),
        period: AppStrings.live.tr(),
        accent: const Color(0xFF33B56A),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0FBF4), Color(0xFFE6F9EE)],
        ),
        border: const Color(0xFFB2E8C8),
        iconTileColor: const Color(0xFFEAFBF1),
        badge: AppStrings.live.tr(),
        icon: null,
        svgIcon: AppImages.flow,
        score: baseline == 0 ? 87 : baseline,
        scoreDenominator: 100,
        scoreLabel: label == 'Loading...' ? AppStrings.excellent.tr() : label,
        description: AppStrings.timelineTodayDesc.tr(),
        insights: const [],
      ),

      _TimelineCardData(
        title: AppStrings.timelineForesight.tr(),
        period: AppStrings.sevenDays.tr(),
        accent: const Color(0xFFF0A11F),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFF6E5), Color(0xFFFFF0CC)],
        ),
        border: const Color(0xFFF3DCAC),
        iconTileColor: const Color(0xFFFFF1D6),
        badge: null,
        icon: null,
        svgIcon: AppImages.target,
        score: null,
        scoreDenominator: null,
        scoreLabel: null,
        description: AppStrings.timelineForesightDesc.tr(),
        insights: [
          AppStrings.timelineForesightInsight1.tr(),
          AppStrings.timelineForesightInsight2.tr(),
          AppStrings.timelineForesightInsight3.tr(),
        ],
      ),
    ];
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.data, required this.active});

  final _TimelineCardData data;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 18.h),
      decoration: BoxDecoration(
        gradient: data.gradient,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: data.border, width: 1.15),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),

          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.10),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CardIconTile(data: data),
              if (data.badge != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: data.accent,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    data.badge!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.sp,
                    ),
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: data.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999.r),
                    border: Border.all(
                      color: data.accent.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Text(
                    data.period,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: data.accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 16.h),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTextStyles.heading3.copyWith(
                      color: data.accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 22.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(
                    width: 42.w,
                    height: 3.h,
                    decoration: BoxDecoration(
                      color: data.accent.withValues(alpha: 0.50),
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    data.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.slateTextSecondary,
                      fontSize: 12.5.sp,
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 34.h),

                  if (data.score != null) ...[
                    _ScorePanel(data: data),
                  ] else ...[
                    _InsightsList(data: data),
                  ],

                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardIconTile extends StatelessWidget {
  const _CardIconTile({required this.data});
  final _TimelineCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.h,
      decoration: BoxDecoration(
        color: data.iconTileColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.10),
            blurRadius: 2,
            spreadRadius: -1,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.10),
            blurRadius: 3,
            spreadRadius: 0,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: data.svgIcon != null
          ? SvgPicture.asset(
              data.svgIcon!,
              width: 22.w,
              height: 22.h,
              colorFilter: ColorFilter.mode(data.accent, BlendMode.srcIn),
            )
          : Icon(data.icon, color: data.accent, size: 22.sp),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel({required this.data});
  final _TimelineCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: const Color(0x1027AE60),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: data.border, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.healthScoreLabel.tr(),
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${data.score}',
                style: AppTextStyles.heading2.copyWith(
                  color: data.accent,
                  fontSize: 40.sp,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
                child: Text(
                  '/${data.scoreDenominator ?? 100}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: data.accent,
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Text(
                  data.scoreLabel ?? '',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(999.r),
            child: LinearProgressIndicator(
              minHeight: 7.h,
              value: (data.score! / (data.scoreDenominator ?? 100)).clamp(
                0.0,
                1.0,
              ),
              backgroundColor: data.border.withValues(alpha: 0.55),
              valueColor: AlwaysStoppedAnimation<Color>(data.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightsList extends StatelessWidget {
  const _InsightsList({required this.data});
  final _TimelineCardData data;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.insights.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(color: data.border.withValues(alpha: 0.95)),
          ),
          child: Row(
            children: [
              Container(
                width: 26.w,
                height: 26.h,
                decoration: BoxDecoration(
                  color: data.accent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  data.insights[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.slateText,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TimelineCardData {
  const _TimelineCardData({
    required this.title,
    required this.period,
    required this.accent,
    required this.gradient,
    required this.border,
    required this.iconTileColor,
    required this.badge,
    required this.icon,
    required this.svgIcon,
    required this.score,
    required this.scoreDenominator,
    required this.scoreLabel,
    required this.description,
    required this.insights,
  });

  final String title;
  final String period;

  final Color accent;

  final LinearGradient gradient;

  final Color border;

  final Color iconTileColor;

  final String? badge;

  final IconData? icon;
  final String? svgIcon;

  final int? score;
  final int? scoreDenominator;
  final String? scoreLabel;

  final String description;
  final List<String> insights;
}
