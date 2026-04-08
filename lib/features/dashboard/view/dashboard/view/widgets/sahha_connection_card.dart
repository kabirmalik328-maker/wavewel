import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaConnectionCardViewModel extends ChangeNotifier {
  bool loading = true;
  bool isConnected = false;
  String? profileId;
  bool reconnecting = false;
  bool retryingActivation = false;
  bool refreshingData = false;

  Future<void> checkConnection() async {
    loading = true;
    notifyListeners();

    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        isConnected = false;
        profileId = null;
        return;
      }

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token')
          .eq('id', user.id)
          .maybeSingle();

      profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();

      final isAuth = await SahhaDataService.isAuthenticated();

      isConnected = profileId != null &&
          profileId!.trim().isNotEmpty &&
          profileToken != null &&
          profileToken.trim().isNotEmpty &&
          isAuth;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SahhaConnectionCardViewModel checkConnection error: $e');
      }
      isConnected = false;
      profileId = null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reconnect(BuildContext context) async {
    if (reconnecting) return;
    reconnecting = true;
    notifyListeners();

    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        return;
      }

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token, sahha_refresh_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileIdFromDb = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();
      final refreshToken = profile?['sahha_refresh_token']?.toString();

      if (profileIdFromDb == null || profileToken == null) {
        await SupabaseService.ensureSahhaProfile();
      } else {
        await SahhaDataService.authenticateToken(
          profileToken: profileToken,
          refreshToken: refreshToken ?? '',
        );

        try {
          await SahhaSensorsService.enableSensors([
            SahhaSensor.sleep,
            SahhaSensor.steps,
            SahhaSensor.heart_rate,
            SahhaSensor.exercise,
          ]);

          if (kDebugMode) debugPrint('Sahha sensors enabled after reconnect');

          await SahhaDataService.syncLiveData(profileId: profileIdFromDb);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Sahha reconnect sensor sync issue: ');
          }
        }
      }

      NotificationService.show(
        context,
        'Successfully reconnected to Sahha',
        backgroundColor: AppColors.primaryGreen,
      );

      await checkConnection();
    } catch (e) {
      NotificationService.show(
        context,
        'Failed to reconnect: $e',
        backgroundColor: AppColors.error,
      );
    } finally {
      reconnecting = false;
      notifyListeners();
    }
  }

  Future<void> refreshSahhaData(BuildContext context) async {
    if (refreshingData) return;
    refreshingData = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 7));

      final triggerOk = await SahhaDataService.triggerAnalyze();

      final fetchCounts = await SahhaDataService.fetchAndSaveAll(
        profileId: profileId,
        startDate:
            '${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}',
        endDate:
            '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
      );

      NotificationService.show(
        context,
        triggerOk
            ? 'Sahha data refresh complete: ${fetchCounts['score'] ?? 0} scores, ${fetchCounts['biomarker'] ?? 0} biomarkers'
            : 'Sahha analyze trigger failed, check permissions and profile status.',
        backgroundColor: AppColors.primaryGreen,
      );

      await checkConnection();
    } catch (e) {
      NotificationService.show(
        context,
        'Failed to refresh Sahha data: ',
        backgroundColor: AppColors.error,
      );
    } finally {
      refreshingData = false;
      notifyListeners();
    }
  }

  Future<void> retryActivation(BuildContext context) async {
    if (retryingActivation) return;
    retryingActivation = true;
    notifyListeners();

    try {
      final success = await SahhaDataService.retryActivation();
      if (success) {
        await SahhaDataService.syncLiveData();
      }

      NotificationService.show(
        context,
        success
            ? 'Activation triggered! Check Sahha Dashboard in 5-10 minutes'
            : 'Activation failed. Ensure sensors are enabled and app has collected data.',
        backgroundColor: success ? AppColors.primaryGreen : AppColors.attentionOrange,
      );

      await checkConnection();
    } catch (e) {
      NotificationService.show(
        context,
        'Retry failed: ',
        backgroundColor: AppColors.error,
      );
    } finally {
      retryingActivation = false;
      notifyListeners();
    }
  }
}

class SahhaConnectionCard extends StatelessWidget {
  const SahhaConnectionCard({super.key});

  Widget _buildLoadingCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderLight, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [CircularProgressIndicator()],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SahhaConnectionCardViewModel>(
      create: (_) => SahhaConnectionCardViewModel()..checkConnection(),
      child: Consumer<SahhaConnectionCardViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.loading) {
            return _buildLoadingCard();
          }

          final isConnected = viewModel.isConnected;
          final statusColor = isConnected ? AppColors.primaryGreen : AppColors.attentionOrange;
          final title = isConnected ? 'Sahha Connected' : 'Sahha Disconnected';
          final subtitle = isConnected ? 'Health data syncing actively' : 'Not syncing health data';

          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isConnected
                    ? [const Color(0xFFE8F5E9), const Color(0xFFF1F8F4)]
                    : [const Color(0xFFFFF3E0), const Color(0xFFFFF8F0)],
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isConnected
                    ? AppColors.primaryGreen.withOpacity(0.3)
                    : AppColors.attentionOrange.withOpacity(0.3),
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
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: isConnected
                            ? AppColors.primaryGreen.withOpacity(0.2)
                            : AppColors.attentionOrange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        isConnected ? Icons.check_circle : Icons.sync_problem,
                        color: isConnected ? AppColors.primaryGreen : AppColors.attentionOrange,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (viewModel.isConnected)
                      IconButton(
                        icon: viewModel.refreshingData
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync),
                        color: statusColor,
                        onPressed: () => viewModel.refreshSahhaData(context),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: viewModel.reconnecting ? null : () => viewModel.reconnect(context),
                        child: viewModel.reconnecting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(isConnected ? 'Refresh connection' : 'Connect'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: viewModel.retryingActivation ? null : () => viewModel.retryActivation(context),
                      child: viewModel.retryingActivation
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Retry Activation'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}