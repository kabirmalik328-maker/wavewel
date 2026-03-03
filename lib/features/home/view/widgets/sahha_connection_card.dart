import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/sahha_service.dart';
import '../../../../core/services/sahha_sensors_service.dart';
import 'package:sahha_flutter/sahha_flutter.dart';

/// Card displaying Sahha connection status on home screen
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

      // Check if profile exists in database
      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();

      // Check if SDK is authenticated
      final isAuth = await SahhaService.isAuthenticated();

      setState(() {
        _profileId = profileId;
        _isConnected = profileId != null && 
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

      // Get profile data
      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token, sahha_refresh_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();
      final refreshToken = profile?['sahha_refresh_token']?.toString();

      if (profileId == null || profileToken == null) {
        // Need to create new profile
        await SupabaseService.ensureSahhaProfile();
      } else {
        // Re-authenticate with existing profile
        await SahhaService.authenticateToken(
          profileToken: profileToken,
          refreshToken: refreshToken ?? '',
        );

        // Re-enable sensors
        try {
          await SahhaSensorsService.enableSensors([
            SahhaSensor.sleep,
            SahhaSensor.steps,
            SahhaSensor.heart_rate,
            SahhaSensor.exercise,
          ]);
        } catch (e) {
          // Sensor enable failed is non-fatal
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Successfully reconnected to Sahha'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }

      // Refresh connection status
      await _checkConnection();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reconnect: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _reconnecting = false);
      }
    }
  }

  Future<void> _retryActivation() async {
    if (!mounted) return;
    setState(() => _retryingActivation = true);

    try {
      final success = await SahhaService.retryActivation();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success 
              ? 'Activation triggered! Check Sahha Dashboard in 5-10 minutes'
              : 'Activation failed. Ensure sensors are enabled and app has collected data.'),
            backgroundColor: success ? AppColors.primaryGreen : AppColors.attentionOrange,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      // Refresh connection status
      await _checkConnection();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Retry failed: $e'),
            backgroundColor: AppColors.error,
          ),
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
              ? [
                  const Color(0xFFE8F5E9),
                  const Color(0xFFF1F8F4),
                ]
              : [
                  const Color(0xFFFFF3E0),
                  const Color(0xFFFFF8F0),
                ],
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
            // Retry Activation button for profiles that might be inactive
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
                fontSize: 10.sp,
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
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.primaryGreen,
            ),
          ),
        ),
      ),
    );
  }
}
