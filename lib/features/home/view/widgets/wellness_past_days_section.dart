import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../viewmodel/home_provider.dart';

class WellnessPastDaysSection extends StatefulWidget {
  const WellnessPastDaysSection({super.key});

  @override
  State<WellnessPastDaysSection> createState() => _WellnessPastDaysSectionState();
}

class _WellnessPastDaysSectionState extends State<WellnessPastDaysSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        final entries = _buildEntries(provider);
        final avgScore = entries.isEmpty
            ? provider.healthScore.round()
            : (entries.map((e) => e.score).reduce((a, b) => a + b) / entries.length).round();
        final metrics = provider.activityMetrics;

        return Container(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(26.r),
            border: Border.all(color: AppColors.cardBorderGray.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EEFF),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(Icons.calendar_today_rounded, color: const Color(0xFF8F52FF), size: 20.sp),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Wellness - Past 15 Days', style: AppTextStyles.heading4.copyWith(fontWeight: FontWeight.w700)),
                        SizedBox(height: 2.h),
                        Text('Avg Score: $avgScore', style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF60708A))),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999.r),
                    onTap: () => setState(() => _isExpanded = !_isExpanded),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: _isExpanded ? const Color(0xFFF1F5FF) : const Color(0xFFF7F8FB),
                        shape: BoxShape.circle,
                      ),
                      child: AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.slateTextSecondary,
                          size: 22.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _MiniMetricCard(label: 'Avg', value: '$avgScore', accent: const Color(0xFF1EBE83), tint: const Color(0xFFEAF9F3), icon: Icons.show_chart_rounded)),
                              SizedBox(width: 8.w),
                              Expanded(child: _MiniMetricCard(label: 'Steps', value: metrics[0].value, accent: const Color(0xFF3C7DFF), tint: const Color(0xFFECF3FF), icon: Icons.directions_walk_rounded)),
                              SizedBox(width: 8.w),
                              Expanded(child: _MiniMetricCard(label: 'Sleep', value: metrics[1].value, accent: const Color(0xFF6C63FF), tint: const Color(0xFFF0EEFF), icon: Icons.nightlight_round)),
                              SizedBox(width: 8.w),
                              Expanded(child: _MiniMetricCard(label: 'HR', value: metrics[2].value, accent: const Color(0xFFFF5478), tint: const Color(0xFFFFEFF3), icon: Icons.favorite_border_rounded)),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          ListView.separated(
                            itemCount: entries.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            separatorBuilder: (_, __) => SizedBox(height: 10.h),
                            itemBuilder: (context, index) => _WellnessEntryTile(entry: entries[index]),
                          ),
                          SizedBox(height: 14.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5FF),
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(color: const Color(0xFFD8E4FF)),
                            ),
                            child: Text(
                              _buildInsight(avgScore, provider.healthScoreLabel),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: const Color(0xFF43506B),
                                fontSize: 13.sp,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      )
                    : _CollapsedWellnessPreview(
                        avgScore: avgScore,
                        insight: _buildInsight(avgScore, provider.healthScoreLabel),
                        leadingEntry: entries.isNotEmpty ? entries.first : null,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildInsight(int avgScore, String label) {
    if (avgScore >= 85) {
      return 'Your recent activity patterns show consistent performance with strong recovery and stable wellness signals.';
    }
    if (avgScore >= 70) {
      return 'Your momentum is positive. Keep sleep and movement steady to push this trend into an excellent range.';
    }
    return 'Your recent patterns suggest some instability. Prioritize recovery, sleep consistency, and lighter stress days.';
  }

  List<_WellnessEntry> _buildEntries(HomeProvider provider) {
    final values = provider.wellnessChartData.isEmpty
        ? <double>[82, 87, 84, 91, 88]
        : provider.wellnessChartData.reversed.take(5).toList();
    final now = DateTime.now();

    return List.generate(values.length, (index) {
      final date = now.subtract(Duration(days: index));
      final label = index == 0
          ? 'Today'
          : index == 1
              ? 'Yesterday'
              : _formatMonthDay(date);
      final score = values[index].round();
      final dotColor = index.isEven ? const Color(0xFF1EBE83) : const Color(0xFF3C7DFF);

      return _WellnessEntry(
        title: label,
        score: score,
        dotColor: dotColor,
        meta: _buildMeta(provider, index),
      );
    });
  }

  String _buildMeta(HomeProvider provider, int index) {
    final metrics = provider.activityMetrics;
    final steps = _adjustCompact(metrics[0].value, offset: -0.4 + (index * 0.3));
    final sleep = _adjustCompact(metrics[1].value, offset: (index % 2 == 0) ? 0.2 : -0.1, suffix: 'h');
    final hr = _adjustCompact(metrics[2].value, offset: (index - 2).toDouble(), suffix: ' bpm', decimals: 0);
    return '$steps  •  $sleep  •  $hr';
  }

  String _adjustCompact(String raw, {required double offset, String suffix = '', int decimals = 1}) {
    final normalized = raw.toLowerCase().replaceAll(',', '').trim();
    final kilo = normalized.endsWith('k');
    final base = double.tryParse(normalized.replaceAll('k', ''));
    if (base == null) return '$raw$suffix';
    final adjusted = (base + offset).clamp(0, 9999);
    if (kilo) {
      return '${adjusted.toStringAsFixed(1)}k';
    }
    if (decimals == 0) {
      return adjusted.round().toString();
    }
    final whole = adjusted == adjusted.roundToDouble();
    return whole ? adjusted.round().toString() + suffix : '${adjusted.toStringAsFixed(decimals)}$suffix';
  }

  String _formatMonthDay(DateTime date) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _CollapsedWellnessPreview extends StatelessWidget {
  const _CollapsedWellnessPreview({
    required this.avgScore,
    required this.insight,
    required this.leadingEntry,
  });

  final int avgScore;
  final String insight;
  final _WellnessEntry? leadingEntry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE4EBFA)),
      ),
      child: Row(
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF9F3),
              borderRadius: BorderRadius.circular(16.r),
            ),
            alignment: Alignment.center,
            child: Text(
              '$avgScore',
              style: AppTextStyles.heading4.copyWith(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1EBE83),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leadingEntry == null ? 'Recent wellness snapshot' : '${leadingEntry!.title} snapshot',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  insight,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF60708A),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetricCard extends StatelessWidget {
  const _MiniMetricCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.tint,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final Color tint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 18.sp),
          SizedBox(height: 8.h),
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          SizedBox(height: 4.h),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _WellnessEntryTile extends StatelessWidget {
  const _WellnessEntryTile({required this.entry});

  final _WellnessEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFCFD),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFF0F2F5)),
      ),
      child: Row(
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(color: entry.dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
                SizedBox(height: 4.h),
                Text(entry.meta, style: AppTextStyles.caption.copyWith(color: const Color(0xFF7A8799))),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${entry.score}', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w800)),
              Text('score', style: AppTextStyles.caption.copyWith(color: const Color(0xFF7A8799))),
            ],
          ),
        ],
      ),
    );
  }
}

class _WellnessEntry {
  const _WellnessEntry({
    required this.title,
    required this.meta,
    required this.score,
    required this.dotColor,
  });

  final String title;
  final String meta;
  final int score;
  final Color dotColor;
}
