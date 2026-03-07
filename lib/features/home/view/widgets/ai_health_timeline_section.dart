import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../viewmodel/home_provider.dart';

class AiHealthTimelineSection extends StatefulWidget {
  const AiHealthTimelineSection({super.key});

  @override
  State<AiHealthTimelineSection> createState() => _AiHealthTimelineSectionState();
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
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: EdgeInsets.only(left: 6.w),
                        width: active ? 22.w : 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: active ? cards[index].accent : const Color(0xFFD7DFEA),
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              height: 404.h,
              child: PageView.builder(
                controller: _pageController,
                itemCount: cards.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return AnimatedPadding(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.only(
                      right: 10.w,
                      top: index == _currentIndex ? 0 : 16.h,
                      bottom: index == _currentIndex ? 0 : 16.h,
                    ),
                    child: _TimelineCard(data: card, active: index == _currentIndex),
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
    final improvement = trend.length >= 2 ? (trend.last - trend.first).round() : 23;

    return [
      _TimelineCardData(
        title: 'Afia Horizon',
        period: '30 Days',
        accent: const Color(0xFF3598F3),
        light: const Color(0xFFEFF6FF),
        border: const Color(0xFFCFE6FF),
        badge: null,
        icon: Icons.watch_later_outlined,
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
      _TimelineCardData(
        title: 'Afia Today',
        period: 'Live',
        accent: const Color(0xFF33B56A),
        light: const Color(0xFFF1FBF5),
        border: const Color(0xFFCFEFD9),
        badge: 'Live',
        icon: Icons.monitor_heart_outlined,
        score: baseline == 0 ? 87 : baseline,
        scoreDenominator: 100,
        scoreLabel: label == 'Loading...' ? 'Excellent' : label,
        description: 'All vital signs within optimal range. Excellent health state detected.',
        insights: const [],
      ),
      _TimelineCardData(
        title: 'Afia Foresight',
        period: '7 Days',
        accent: const Color(0xFFF0A11F),
        light: const Color(0xFFFFFAEE),
        border: const Color(0xFFF3DCAC),
        badge: null,
        icon: Icons.gps_fixed_rounded,
        score: null,
        scoreDenominator: null,
        scoreLabel: null,
        description: 'Mild stress predicted. 3 relaxation sessions recommended.',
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
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: data.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: data.accent.withValues(alpha: active ? 0.18 : 0.08),
            blurRadius: active ? 36 : 18,
            spreadRadius: 0,
            offset: Offset(0, active ? 16 : 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 46.w,
                        height: 46.w,
                        decoration: BoxDecoration(
                          color: data.light,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: data.accent.withValues(alpha: 0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(data.icon, color: data.accent, size: 24.sp),
                      ),
                      if (data.badge != null)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: data.accent,
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            data.badge!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    data.title,
                    style: AppTextStyles.heading3.copyWith(
                      color: data.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 24.sp,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    data.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.slateTextSecondary,
                      fontSize: 13.sp,
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  if (data.score != null) ...[
                    Expanded(
                      child: Container(
                        height: 100.h,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: data.light,
                          borderRadius: BorderRadius.circular(22.r),
                          border: Border.all(color: data.border, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Health Score',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${data.score}',
                                  style: AppTextStyles.heading2.copyWith(
                                    color: data.accent,
                                    fontSize: 48.sp,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(left: 4.w, bottom: 10.h),
                                  child: Text(
                                    '/${data.scoreDenominator}',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
                                  decoration: BoxDecoration(
                                    color: data.accent,
                                    borderRadius: BorderRadius.circular(999.r),
                                  ),
                                  child: Text(
                                    data.scoreLabel ?? '',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999.r),
                              child: LinearProgressIndicator(
                                minHeight: 10.h,
                                value: (data.score! / (data.scoreDenominator ?? 100)).clamp(0.0, 1.0),
                                backgroundColor: data.border.withValues(alpha: 0.6),
                                valueColor: AlwaysStoppedAnimation<Color>(data.accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.insights.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10.h),
                        itemBuilder: (context, index) {
                          return Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                            decoration: BoxDecoration(
                              color: data.light,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(color: data.border.withValues(alpha: 0.9)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24.w,
                                  height: 24.w,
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
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
      ),
    );
  }
}

class _TimelineCardData {
  const _TimelineCardData({
    required this.title,
    required this.period,
    required this.accent,
    required this.light,
    required this.border,
    required this.badge,
    required this.icon,
    required this.score,
    required this.scoreDenominator,
    required this.scoreLabel,
    required this.description,
    required this.insights,
  });

  final String title;
  final String period;
  final Color accent;
  final Color light;
  final Color border;
  final String? badge;
  final IconData icon;
  final int? score;
  final int? scoreDenominator;
  final String? scoreLabel;
  final String description;
  final List<String> insights;
}
