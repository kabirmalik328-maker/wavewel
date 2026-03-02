import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../sensors/viewmodel/webhook_provider.dart';
import '../../../../core/services/supabase_service.dart';

/// Card displaying recent webhook scores data on home screen
class WebhookScoresCard extends StatefulWidget {
  const WebhookScoresCard({super.key});

  @override
  State<WebhookScoresCard> createState() => _WebhookScoresCardState();
}

class _WebhookScoresCardState extends State<WebhookScoresCard> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Defer data loading until after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWebhookData();
    });
  }

  Future<void> _loadWebhookData() async {
    if (!mounted || _loading) return;

    final user = SupabaseService.currentUser;
    if (user == null) return;

    if (mounted) {
      setState(() {
        _loading = true;
      });
    }

    try {
      final webhookProvider = context.read<WebhookProvider>();
      await webhookProvider.fetchScoreEvents(user.id);
    } catch (e) {
      // Handle error silently - service already logs
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WebhookProvider>(
      builder: (context, provider, child) {
        final scoreEvents = provider.scoreEvents;
        final latestScore = scoreEvents.isNotEmpty ? scoreEvents.first : null;

        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFEAF6F2),
                Color(0xFFF8FAFB),
              ],
            ),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.primaryGreen.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Health Insights',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (_loading)
                    SizedBox(
                      width: 16.w,
                      height: 16.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryGreen,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              
              if (latestScore != null) ...[
                // Display main score value (type and percent)
                _buildScoreItem(
                  '${_capitalize(latestScore.type)} Score',
                  '${(latestScore.score * 100).toStringAsFixed(0)}%',
                  _getScoreColor(latestScore.score),
                ),
                SizedBox(height: 8.h),
                // Show up to two factor names + their contribution
                ..._buildFactorItems(latestScore.factors),
                SizedBox(height: 8.h),
                Text(
                  'Updated: ${_formatDate(DateTime.tryParse(latestScore.createdAtUtc))}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11.sp,
                  ),
                ),
              ] else ...[
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Text(
                      _loading 
                          ? 'Loading health data...'
                          : 'No health insights available yet',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFactorItems(List<dynamic>? factors) {
    if (factors == null || factors.isEmpty) return [Container()];
    final items = <Widget>[];
    final max = factors.length < 2 ? factors.length : 2;
    for (var i = 0; i < max; i++) {
      final f = factors[i];
      final name = (f?.name ?? f?['name'] ?? '');
      final val = f is Map ? (f['score']?.toString() ?? '') : (f?.score?.toString() ?? '');
      items.add(_buildScoreItem(name.toString(), val.toString(), AppColors.textSecondary));
      if (i < max - 1) items.add(SizedBox(height: 6.h));
    }
    return items;
  }

  String _capitalize(String? s) {
    if (s == null || s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1);
  }

  Color _getScoreColor(double score) {
    if (score >= 0.8) return AppColors.stableGreen;
    if (score >= 0.6) return AppColors.primaryGreen;
    if (score >= 0.4) return AppColors.attentionOrange;
    return const Color(0xFFE53E3E); // Red color for low scores
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }
}
