import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
// import '../../viewmodel/home_provider.dart';
import 'activity_card.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

class TodaysActivitySection extends StatefulWidget {
  const TodaysActivitySection({super.key});

  @override
  State<TodaysActivitySection> createState() => _TodaysActivitySectionState();
}

class _TodaysActivitySectionState extends State<TodaysActivitySection> {
  bool _isConnected = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkSahhaConnection();
  }

  Future<void> _checkSahhaConnection() async {
    if (!mounted) return;

    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        setState(() {
          _isConnected = false;
          _isChecking = false;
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

      if (mounted) {
        setState(() {
          _isConnected = profileId != null && 
                         profileId.trim().isNotEmpty && 
                         profileToken != null && 
                         profileToken.trim().isNotEmpty &&
                         isAuth;
          _isChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.todaysActivity.tr(),
                  style: AppTextStyles.sectionTitle,
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: _isConnected
                        ? AppColors.lightGreenBackground
                        : AppColors.wearableDisconnectedBg,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: _isChecking
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.primary),
                          ),
                        )
                      : Text(
                          (_isConnected
                                  ? AppStrings.connected
                                  : AppStrings.disconnected)
                              .tr(),
                          style: AppTextStyles.connectedBadge,
                        ),
                ),
              ],
            ),
            SizedBox(height: 8.h),

            Consumer<HomeProvider>(builder: (context, viewModel, _) {
              return Column(
                children: [
                  
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16.h,
                    crossAxisSpacing: 16.w,
                    childAspectRatio: 2.1,
                    children: viewModel.activityMetrics
                        .map((m) => ActivityCard(metric: m))
                        .toList(),
                  ),
                ],
              );
            }),
          ],
        );
      },
    );
  }
}
