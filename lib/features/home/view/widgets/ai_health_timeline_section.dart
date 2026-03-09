import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../viewmodel/home_provider.dart';

class AiHealthTimelineSection extends StatefulWidget {
  const AiHealthTimelineSection({super.key});

  @override
  State<AiHealthTimelineSection> createState() =>
      _AiHealthTimelineSectionState();
}

class _AiHealthTimelineSectionState extends State<AiHealthTimelineSection> {
  late final PageController _pageController;
  int _currentIndex = 1;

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
      builder: (context, provider, _) {
        final cards = _buildCards(provider);

        if (_currentIndex >= cards.length) {
          _currentIndex = cards.isEmpty ? 0 : cards.length - 1;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('AI Health Timeline', style: AppTextStyles.sectionTitle),
                  Row(
                    children: List.generate(cards.length, (index) {
                      final active = index == _currentIndex;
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
                            color: active
                                ? cards[index].accent
                                : const Color(0xFFD7DFEA),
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
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  final isActive = index == _currentIndex;
                  
                  // Calculate position relative to center
                  final offset = index - _currentIndex;
                  
                  // Determine rotation angle
                  double rotationAngle = 0;
                  if (offset < 0) {
                    // Left card - tilt left
                    rotationAngle = -0.05; // ~3 degrees
                  } else if (offset > 0) {
                    // Right card - tilt right
                    rotationAngle = 0.05; // ~3 degrees
                  }

                  return AnimatedPadding(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.only(
                      right: 10.w,
                      top: isActive ? 0 : 16.h,
                      bottom: isActive ? 0 : 16.h,
                    ),
                    child: Transform.rotate(
                      angle: rotationAngle,
                      child: Transform.scale(
                        scale: isActive ? 1.0 : 0.92,
                        child: _TimelineCard(data: card, active: isActive),
                      ),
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

  List<_TimelineCardData> _buildCards(HomeProvider provider) {
    final score = provider.healthScore.round();
    final label = provider.healthScoreLabel;
    final trend = provider.wellnessChartData;

    final baseline = trend.isNotEmpty ? trend.last.round() : score;
    final improvement = trend.length >= 2
        ? (trend.last - trend.first).round()
        : 23;

    return [
      // BLUE
      _TimelineCardData(
        title: 'Afia Horizon',
        period: '30 Days',
        accent: const Color(0xFF3598F3),
        // gradient like design reference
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
        description:
            '${improvement.abs()}% cardiovascular improvement with stable sleep patterns.',
        insights: [
          'Cardio fitness up ${improvement.abs()}%',
          'Avg ${provider.activityMetrics[1].value}${provider.activityMetrics[1].unit.replaceFirst('/', ' ')} maintained',
          'Steps goal met ${trend.isEmpty ? 18 : trend.length}/${trend.isEmpty ? 30 : 30}',
        ],
      ),

      // GREEN (LIVE) - matches your screenshot reference:
      // gradient: #FFFFFF, #F0FBF4, #E6F9EE
      // border: #B2E8C8
      _TimelineCardData(
        title: 'Afia Today',
        period: 'Live',
        accent: const Color(0xFF33B56A),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0FBF4), Color(0xFFE6F9EE)],
        ),
        border: const Color(0xFFB2E8C8),
        iconTileColor: const Color(0xFFEAFBF1),
        badge: 'Live',
        icon: null,
        svgIcon: AppImages.flow,
        score: baseline == 0 ? 87 : baseline,
        scoreDenominator: 100,
        scoreLabel: label == 'Loading...' ? 'Excellent' : label,
        description:
            'All vital signs within optimal range. Excellent health state detected.',
        insights: const [],
      ),

      // ORANGE
      _TimelineCardData(
        title: 'Afia Foresight',
        period: '7 Days',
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
        description:
            'Mild stress increase predicted. 3 relaxation sessions recommended.',
        insights: const [
          '15 min daily meditation',
          'Sleep before 11 PM',
          'Keep hydration above 2.5L',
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
      padding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 22.h),
      decoration: BoxDecoration(
        // Use gradient for card background (matches figma screenshot)
        gradient: data.gradient,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: data.border, width: 1.15),
        boxShadow: [
          // Drop shadow 1: x0 y2 blur8 color #000 6%
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
          // Drop shadow 2: x0 y12 blur40 color #000 10%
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
          // TOP ROW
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
                Padding(
                  padding: EdgeInsets.only(right: 6.w),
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

          // SCROLLABLE CONTENT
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
                  SizedBox(height: 8.h),
                  Container(
                    width: 42.w,
                    height: 3.h,
                    decoration: BoxDecoration(
                      color: data.accent.withValues(alpha: 0.50),
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    data.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.slateTextSecondary,
                      fontSize: 12.5.sp,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 18.h),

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
      height: 44.w,
      decoration: BoxDecoration(
        color: data.iconTileColor, // different for each card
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
              width: 22.sp,
              height: 22.sp,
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
            'Health Score',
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
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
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
                height: 26.w,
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

  /// Card background gradient (different for each card)
  final LinearGradient gradient;

  final Color border;

  /// Icon tile background (different for each card)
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
