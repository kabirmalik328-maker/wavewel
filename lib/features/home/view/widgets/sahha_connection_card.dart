import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/sahha_service.dart';
import '../../../../core/services/sahha_sensors_service.dart';
import '../../../../core/services/notification_service.dart';
import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaConnectionCard extends StatefulWidget {
  const SahhaConnectionCard({super.key});

  @override
  State<SahhaConnectionCard> createState() => _SahhaConnectionCardState();
}

class _SahhaConnectionCardState extends State<SahhaConnectionCard> {
  bool _loading = true;
  bool _isConnected = false;
  String? _profileId;
  bool _reconnecting = false;
  bool _retryingActivation = false;
  bool _refreshingData = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    if (!mounted) return;

    setState(() => _loading = true);

    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        setState(() {
          _loading = false;
          _isConnected = false;
        });
        return;
      }

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();

      final isAuth = await SahhaDataService.isAuthenticated();

      setState(() {
        _profileId = profileId;
        _isConnected =
            profileId != null &&
            profileId.trim().isNotEmpty &&
            profileToken != null &&
            profileToken.trim().isNotEmpty &&
            isAuth;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _isConnected = false;
        });
      }
    }
  }

  Future<void> _reconnect() async {
    if (!mounted || _reconnecting) return;

    setState(() => _reconnecting = true);

    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token, sahha_refresh_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();
      final refreshToken = profile?['sahha_refresh_token']?.toString();

      if (profileId == null || profileToken == null) {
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

          await SahhaDataService.syncLiveData(profileId: profileId);
        } catch (e) {
          if (kDebugMode) debugPrint('Sahha reconnect sensor sync issue: $e');
        }
      }

      if (mounted) {
        NotificationService.show(
          context,
          'Successfully reconnected to Sahha',
          backgroundColor: AppColors.primaryGreen,
        );
      }

      await _checkConnection();
    } catch (e) {
      if (mounted) {
        NotificationService.show(
          context,
          'Failed to reconnect: $e',
          backgroundColor: AppColors.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _reconnecting = false);
      }
    }
  }

  Future<void> _refreshSahhaData() async {
    if (!mounted || _refreshingData) return;
    setState(() => _refreshingData = true);

    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 7));

      final triggerOk = await SahhaDataService.triggerAnalyze();

      final fetchCounts = await SahhaDataService.fetchAndSaveAll(
        profileId: _profileId,
        startDate:
            '${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}',
        endDate:
            '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
      );

      if (mounted) {
        NotificationService.show(
          context,
          triggerOk
              ? 'Sahha data refresh complete: ${fetchCounts['score'] ?? 0} scores, ${fetchCounts['biomarker'] ?? 0} biomarkers'
              : 'Sahha analyze trigger failed, check permissions and profile status.',
          backgroundColor: AppColors.primaryGreen,
        );
      }

      await _checkConnection();
    } catch (e) {
      if (mounted) {
        NotificationService.show(
          context,
          'Failed to refresh Sahha data: $e',
          backgroundColor: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _refreshingData = false);
    }
  }

  Future<void> _retryActivation() async {
    if (!mounted) return;
    setState(() => _retryingActivation = true);

    try {
      final success = await SahhaDataService.retryActivation();
      if (success) {
        await SahhaDataService.syncLiveData();
      }

      if (mounted) {
        NotificationService.show(
          context,
          success
              ? 'Activation triggered! Check Sahha Dashboard in 5-10 minutes'
              : 'Activation failed. Ensure sensors are enabled and app has collected data.',
          backgroundColor: success
              ? AppColors.primaryGreen
              : AppColors.attentionOrange,
        );
      }

      await _checkConnection();
    } catch (e) {
      if (mounted) {
        NotificationService.show(
          context,
          'Retry failed: $e',
          backgroundColor: AppColors.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _retryingActivation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return _buildLoadingCard();
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isConnected
              ? [const Color(0xFFE8F5E9), const Color(0xFFF1F8F4)]
              : [const Color(0xFFFFF3E0), const Color(0xFFFFF8F0)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: _isConnected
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
                  color: _isConnected
                      ? AppColors.primaryGreen.withOpacity(0.2)
                      : AppColors.attentionOrange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  _isConnected ? Icons.check_circle : Icons.sync_problem,
                  color: _isConnected
                      ? AppColors.primaryGreen
                      : AppColors.attentionOrange,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isConnected ? 'Sahha Connected' : 'Sahha Disconnected',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _isConnected
                          ? 'Health data syncing actively'
                          : 'Not syncing health data',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!_isConnected) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _reconnecting ? null : _reconnect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: _reconnecting
                    ? SizedBox(
                        width: 16.w,
                        height: 16.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.white,
                          ),
                        ),
                      )
                    : Text(
                        'Connect Now',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
              ),
            ),
          ],
          if (_isConnected && _profileId != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Profile ID: ${_profileId!.substring(0, _profileId!.length > 20 ? 20 : _profileId!.length)}...',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10.sp,
              ),
            ),
            SizedBox(height: 8.h),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _retryingActivation ? null : _retryActivation,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                  side: BorderSide(color: AppColors.primaryGreen, width: 1.5),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: _retryingActivation
                    ? SizedBox(
                        width: 14.w,
                        height: 14.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryGreen,
                          ),
                        ),
                      )
                    : Icon(Icons.refresh, size: 16.sp),
                label: Text(
                  'Activate Profile',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _refreshingData ? null : _refreshSahhaData,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  side: BorderSide(color: AppColors.primaryBlue, width: 1.5),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: _refreshingData
                    ? SizedBox(
                        width: 14.w,
                        height: 14.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBlue,
                          ),
                        ),
                      )
                    : Icon(Icons.sync, size: 16.sp),
                label: Text(
                  'Refresh Sahha Data',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.cardBorderGray.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 20.w,
          height: 20.h,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          ),
        ),
      ),
    );
  }
}
