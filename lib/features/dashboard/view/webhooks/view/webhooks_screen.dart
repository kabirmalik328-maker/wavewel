import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/dashboard/view/webhooks/viewmodel/webhook_viewmodel.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';

class WebhooksScreen extends StatefulWidget {
  const WebhooksScreen({super.key});

  @override
  State<WebhooksScreen> createState() => _WebhooksScreenState();
}

class _WebhooksScreenState extends State<WebhooksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadWebhooks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadWebhooks() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    final externalId = user.id;
    final provider = context.read<WebhookProvider>();
    await provider.fetchWebhookEvents(externalId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('webhooks'.tr(), style: AppTextStyles.headerMedium),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadWebhooks),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryGreen,
          tabs: [
            Tab(text: 'scores'.tr()),
            Tab(text: 'biomarkers'.tr()),
            Tab(text: 'archetypes'.tr()),
            Tab(text: 'data_logs'.tr()),
          ],
        ),
      ),
      body: Consumer<WebhookProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48.sp,
                    color: AppColors.error,
                  ),
                  SizedBox(height: 16.h),
                  Text(provider.error!, style: AppTextStyles.bodyMedium),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: _loadWebhooks,
                    child: Text('retry'.tr()),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildScoresTab(provider),
              _buildBiomarkersTab(provider),
              _buildArchetypesTab(provider),
              _buildDataLogsTab(provider),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    );
  }

  Widget _buildScoresTab(WebhookProvider provider) {
    if (provider.scoreEvents.isEmpty) {
      return _buildEmptyState('no_score_events'.tr());
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: provider.scoreEvents.length,
      itemBuilder: (context, index) {
        final event = provider.scoreEvents[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      event.type.toUpperCase(),
                      style: AppTextStyles.labelMedium,
                    ),
                    _buildStateChip(event.state),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '${'score'.tr()}: ${(event.score * 100).toStringAsFixed(1)}%',
                  style: AppTextStyles.headingSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  '${'date'.tr()}: ${_formatDate(event.scoreDateTime)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (event.factors.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text('factors'.tr(), style: AppTextStyles.labelMedium),
                  SizedBox(height: 4.h),
                  ...event.factors.map(
                    (factor) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Text(
                        'ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ ${factor.name}: ${factor.value} ${factor.unit}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBiomarkersTab(WebhookProvider provider) {
    if (provider.biomarkerEvents.isEmpty) {
      return _buildEmptyState('no_biomarker_events'.tr());
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: provider.biomarkerEvents.length,
      itemBuilder: (context, index) {
        final event = provider.biomarkerEvents[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      event.type.toUpperCase(),
                      style: AppTextStyles.labelMedium,
                    ),
                    Chip(
                      label: Text(
                        event.category,
                        style: TextStyle(fontSize: 10.sp),
                      ),
                      backgroundColor: AppColors.lightGreen,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '${event.value} ${event.unit}',
                  style: AppTextStyles.headingSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  '${'period'.tr()}: ${event.periodicity}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${'aggregation'.tr()}: ${event.aggregation}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${'date'.tr()}: ${_formatDate(event.startDateTime)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildArchetypesTab(WebhookProvider provider) {
    if (provider.archetypeEvents.isEmpty) {
      return _buildEmptyState('no_archetype_events'.tr());
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: provider.archetypeEvents.length,
      itemBuilder: (context, index) {
        final event = provider.archetypeEvents[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.name.toUpperCase(),
                  style: AppTextStyles.labelMedium,
                ),
                SizedBox(height: 8.h),
                Text(event.value, style: AppTextStyles.headingSmall),
                SizedBox(height: 8.h),
                Text(
                  '${'period'.tr()}: ${event.periodicity}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${'date_range'.tr()}: ${_formatDate(event.startDateTime)} - ${_formatDate(event.endDateTime)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDataLogsTab(WebhookProvider provider) {
    if (provider.dataLogEvents.isEmpty) {
      return _buildEmptyState('no_data_log_events'.tr());
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: provider.dataLogEvents.length,
      itemBuilder: (context, index) {
        final event = provider.dataLogEvents[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      event.dataType.toUpperCase(),
                      style: AppTextStyles.labelMedium,
                    ),
                    Chip(
                      label: Text(
                        event.logType,
                        style: TextStyle(fontSize: 10.sp),
                      ),
                      backgroundColor: AppColors.lightGreen,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '${event.dataLogs.length} ${'logs'.tr()}',
                  style: AppTextStyles.headingSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  '${'received'.tr()}: ${_formatDate(event.receivedAtUtc)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (event.dataLogs.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    '${'latest_log'.tr()}:',
                    style: AppTextStyles.labelMedium,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${event.dataLogs.first.value} ${event.dataLogs.first.unit}',
                    style: AppTextStyles.bodySmall,
                  ),
                  Text(
                    '${'source'.tr()}: ${event.dataLogs.first.source}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64.sp,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateChip(String state) {
    Color color;
    switch (state.toLowerCase()) {
      case 'high':
        color = AppColors.primaryGreen;
        break;
      case 'medium':
        color = AppColors.warning;
        break;
      case 'low':
        color = AppColors.error;
        break;
      default:
        color = AppColors.textSecondary;
    }

    return Chip(
      label: Text(
        state.toUpperCase(),
        style: TextStyle(fontSize: 10.sp, color: Colors.white),
      ),
      backgroundColor: color,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('MMM dd, yyyy HH:mm').format(date);
    } catch (e) {
      return isoDate;
    }
  }
}