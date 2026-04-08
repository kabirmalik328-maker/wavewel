import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class WellnessPastDaysSection extends StatefulWidget {
  const WellnessPastDaysSection({super.key});

  @override
  State<WellnessPastDaysSection> createState() =>
      _WellnessPastDaysSectionState();
}

class _WellnessPastDaysSectionState extends State<WellnessPastDaysSection> {
  final ValueNotifier<bool> _isExpanded = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isExpanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, viewModel, _) {
        final entries = _buildEntries(viewModel);

        final avgScore = entries.isEmpty
            ? viewModel.healthScore.round()
            : (entries.map((e) => e.score).reduce((a, b) => a + b) /
                      entries.length)
                  .round();

        final metrics = viewModel.activityMetrics;

        return ValueListenableBuilder<bool>(
          valueListenable: _isExpanded,
          builder: (context, expanded, _) {
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(26.r),
                    border: Border.all(color: const Color(0xFFE6EAF0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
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
                            height: 42.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3EEFF),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Icon(
                              Icons.calendar_today_rounded,
                              color: const Color(0xFF8F52FF),
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.wellnessPast15Days.tr(),
                                  style: AppTextStyles.heading4.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.sp,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  AppStrings.avgScoreLabel.tr(
                                    namedArgs: {'value': avgScore.toString()},
                                  ),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: const Color(0xFF60708A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(999.r),
                            onTap: () => _isExpanded.value = !_isExpanded.value,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: EdgeInsets.all(6.w),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF7F8FB),
                                shape: BoxShape.circle,
                              ),
                              child: AnimatedRotation(
                                turns: expanded ? 0.5 : 0,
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
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeInOut,
                        switchOutCurve: Curves.easeInOut,
                        child: expanded
                            ? const SizedBox.shrink(
                                key: ValueKey('wellness-bars-hidden'),
                              )
                            : Padding(
                                key: const ValueKey('wellness-bars-visible'),
                                padding: EdgeInsets.only(top: 8.h),
                                child: _CollapsedWellnessBars(
                                  viewModel: viewModel,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOut,
                  child: expanded
                      ? Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFCFF),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: const Color(0xFFE3EAF5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFBFCFF),
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: const Color(0xFFE9EEF6),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _MetricPill(
                                          label: AppStrings.avgLabel.tr(),
                                          value: '$avgScore',
                                          icon: Icons.show_chart_rounded,
                                          accent: const Color(0xFF1EBE83),
                                          bg: const Color(0xFFEAF9F3),
                                          border: const Color(0xFFCCF0E0),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: _MetricPill(
                                          label: AppStrings.steps.tr(),
                                          value: metrics.isNotEmpty
                                              ? metrics[0].value
                                              : '7.8k',
                                          icon: Icons.directions_walk_rounded,
                                          accent: const Color(0xFF3C7DFF),
                                          bg: const Color(0xFFECF3FF),
                                          border: const Color(0xFFD7E6FF),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: _MetricPill(
                                          label: AppStrings.sleep.tr(),
                                          value: metrics.length > 1
                                              ? metrics[1].value
                                              : '7h',
                                          icon: Icons.nightlight_round,
                                          accent: const Color(0xFF6C63FF),
                                          bg: const Color(0xFFF0EEFF),
                                          border: const Color(0xFFE0DDFF),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: _MetricPill(
                                          label: AppStrings.pulse.tr(),
                                          value: metrics.length > 2
                                              ? metrics[2].value
                                              : '72',
                                          icon: Icons.favorite_border_rounded,
                                          accent: const Color(0xFFFF5478),
                                          bg: const Color(0xFFFFEFF3),
                                          border: const Color(0xFFFFD7E2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                ListView.separated(
                                  itemCount: entries.length,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 8.h),
                                  itemBuilder: (context, index) =>
                                      _WellnessEntryTile(entry: entries[index]),
                                ),
                                SizedBox(height: 6.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF5FF),
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: const Color(0xFFD8E4FF),
                                    ),
                                  ),
                                  child: Text(
                                    _buildInsight(
                                      avgScore,
                                      viewModel.healthScoreLabel,
                                    ),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: const Color(0xFF43506B),
                                      fontSize: 13.sp,
                                      height: 1.7,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _CollapsedWellnessBars extends StatelessWidget {
  const _CollapsedWellnessBars({required this.viewModel});

  final HomeProvider viewModel;

  @override
  Widget build(BuildContext context) {
    final raw = viewModel.wellnessChartData.isEmpty
        ? <double>[74, 78, 82, 80, 76, 84, 81]
        : viewModel.wellnessChartData.reversed.take(7).toList();

    final bars = raw.length < 7
        ? [...raw, ...List<double>.filled(7 - raw.length, 78)]
        : raw.take(7).toList();

    return SizedBox(
      height: 32.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(bars.length, (index) {
          final normalized = (bars[index] / 100).clamp(0.45, 1.0).toDouble();
          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.5.w),
              child: Container(
                height: 32.h * normalized,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB7DBE9), Color(0xFFA8D7C5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8.r),
                    topRight: Radius.circular(8.r),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

extension on _WellnessPastDaysSectionState {
  String _buildInsight(int avgScore, String label) {
    if (avgScore >= 85) {
      return AppStrings.insightExcellent.tr(namedArgs: {'count': '11'});
    }
    if (avgScore >= 70) {
      return AppStrings.insightPositive.tr();
    }
    return AppStrings.insightUnstable.tr();
  }

  List<_WellnessEntry> _buildEntries(HomeProvider viewModel) {
    final values = viewModel.wellnessChartData.isEmpty
        ? <double>[91, 84, 87, 82]
        : viewModel.wellnessChartData.reversed.take(4).toList();

    final now = DateTime.now();

    return List.generate(values.length, (index) {
      final date = now.subtract(Duration(days: index + 1));
      final label = _formatMonthDay(context, date);
      final score = values[index].round();

      final dotColor = index == 2
          ? const Color(0xFFF0A11F)
          : (index.isEven ? const Color(0xFF1EBE83) : const Color(0xFF3C7DFF));

      return _WellnessEntry(
        title: label,
        score: score,
        dotColor: dotColor,
        meta: _buildMeta(viewModel, index),
      );
    });
  }

  String _buildMeta(HomeProvider viewModel, int index) {
    final metrics = viewModel.activityMetrics;

    final stepsRaw = metrics.isNotEmpty ? metrics[0].value : '8.0k';
    final sleepRaw = metrics.length > 1 ? metrics[1].value : '7h 20m';
    final hrRaw = metrics.length > 2 ? metrics[2].value : '72';

    final steps = _adjustCompact(stepsRaw, offset: -0.4 + (index * 0.2));
    final sleep = _adjustCompact(
      sleepRaw,
      offset: (index % 2 == 0) ? 0.2 : -0.1,
      suffix: '',
      decimals: 0,
    );
    final hr = _adjustCompact(
      hrRaw,
      offset: (index - 2).toDouble(),
      suffix: ' bpm',
      decimals: 0,
    );

    return '$steps  |  $sleep  |  $hr';
  }

  String _adjustCompact(
    String raw, {
    required double offset,
    String suffix = '',
    int decimals = 1,
  }) {
    final normalized = raw.toLowerCase().replaceAll(',', '').trim();

    if (normalized.contains('h')) return raw;

    final kilo = normalized.endsWith('k');
    final base = double.tryParse(normalized.replaceAll('k', ''));
    if (base == null) return '$raw$suffix';

    final adjusted = (base + offset).clamp(0, 9999);

    if (kilo) return '${adjusted.toStringAsFixed(1)}k';
    if (decimals == 0) return '${adjusted.round()}$suffix';

    final whole = adjusted == adjusted.roundToDouble();
    return whole
        ? '${adjusted.round()}$suffix'
        : '${adjusted.toStringAsFixed(decimals)}$suffix';
  }

  String _formatMonthDay(BuildContext context, DateTime date) {
    try {
      return DateFormat.MMMd(context.locale.toString()).format(date);
    } catch (_) {
      return DateFormat.MMMd().format(date);
    }
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.bg,
    required this.border,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color bg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 18.sp),
          SizedBox(height: 6.h),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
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
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE9EEF6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 8.w,
            height: 8.h,
            decoration: BoxDecoration(
              color: entry.dotColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  entry.meta,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF7A8799),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.score}',
                style: AppTextStyles.heading3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                AppStrings.score.tr(),
                style: AppTextStyles.caption.copyWith(
                  color: const Color(0xFF7A8799),
                ),
              ),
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
