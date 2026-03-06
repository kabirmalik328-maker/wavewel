import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/home/view/widgets/family_circle_section.dart';
import 'package:afiawellness/features/home/view/widgets/health_score_card.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/status_card.dart';
import 'package:afiawellness/features/home/view/widgets/todays_activity_section.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';
import 'package:afiawellness/features/home/view/widgets/wellness_trend_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../viewmodel/home_provider.dart';
import '../../menu/view/menu_drawer_screen.dart';
import '../../../core/services/sahha_service.dart';
import '../../../core/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/sahha_sensors_service.dart';
import '../../sensors/widgets/sahha_auth_required_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      auth.clearOAuthIntent();
    });

    
    
    return const _HomeScreenContent();
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Consumer<HomeProvider>(
          builder: (context, provider, child) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _maybeShowSensorPrompt(context);
            });
            return SafeArea(
              child: Scaffold(
                extendBody: true,
                backgroundColor: AppColors.backgroundColor,
                drawer: const MenuDrawer(),
                body: Stack(
                  children: [
                    SafeArea(
                      child: Column(
                        children: [
                          if (provider.selectedBottomNavIndex != 0)
                            Builder(
                              builder: (context) => TopBar(
                                onMenuTap: () =>
                                    Scaffold.of(context).openDrawer(),
                                onNotificationTap: () {
                                  Navigator.of(
                                    context,
                                  ).push(_createNotificationRoute());
                                },
                              ),
                            ),

                          
                          if (provider.sahhaTablesMissing)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              child: MaterialBanner(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                                content: Text(
                                  'Sahha DB tables missing: ${provider.missingSahhaTables.join(', ')}. '
                                  'Run database_schema.sql in Supabase SQL editor.',
                                  style: const TextStyle(color: AppColors.white),
                                ),
                                backgroundColor: AppColors.attentionOrange,
                                actions: [
                                  TextButton(
                                    onPressed: () async {
                                      const sahhaSql = '''
CREATE TABLE IF NOT EXISTS sahha_score (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  start_datetime TIMESTAMP WITH TIME ZONE,
  end_datetime TIMESTAMP WITH TIME ZONE,
  score_type TEXT,
  score_value NUMERIC,
  components JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);''';
                                      await Clipboard.setData(
                                        ClipboardData(text: sahhaSql),
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('SQL copied — paste into Supabase SQL editor'),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      'Copy SQL',
                                      style: TextStyle(color: AppColors.white),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      await provider.checkSahhaTables();
                                      final msg = provider.sahhaTablesMissing
                                          ? "Missing: ${provider.missingSahhaTables.join(', ')}"
                                          : 'All Sahha tables present ✓';
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      'Verify',
                                      style: TextStyle(color: AppColors.white),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        provider.clearSahhaMissing(),
                                    child: const Text(
                                      'Dismiss',
                                      style: TextStyle(color: AppColors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (child, animation) {
                                final inAnim = Tween<Offset>(
                                  begin: const Offset(0.0, 0.08),
                                  end: Offset.zero,
                                ).animate(animation);
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: inAnim,
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildTabContent(provider),
                            ),
                          ),

                        ],
                      ),
                    ),

                    
                    if (provider.isFetchingSahha)
                      Positioned.fill(
                        child: Container(
                          color: AppColors.black.withOpacity(0.35),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppColors.white),
                              SizedBox(height: 12),
                              Text(
                                'Fetching health data...',
                                style: TextStyle(color: AppColors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

                bottomNavigationBar: HomeBottomNavBar(provider: provider),
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.endFloat,
                floatingActionButton: FloatingActionButton(
                  onPressed: () async {
                    if (SupabaseService.currentUser == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.pleaseSignInFirst.tr())),
                      );
                      return;
                    }

                    provider.setFetchingSahha(true);

                    final end = DateTime.now();
                    final start = end.subtract(const Duration(days: 6));
                    String fmt(DateTime dt) =>
                        '${dt.year.toString().padLeft(4, '0')}-'
                        '${dt.month.toString().padLeft(2, '0')}-'
                        '${dt.day.toString().padLeft(2, '0')}';

                    try {
                      // 1. Load local device stats first (instant real-time data)
                      await provider.loadLocalStats();
                      
                      // 2. Direct fetch from API for historical data
                      // (Background BigQuery processing happens via webhook queue)
                      await SahhaService.fetchAndSaveAll(
                        startDate: fmt(start),
                        endDate: fmt(end),
                      );
                      
                      // 3. Reload database data
                      await provider.loadSahhaData();
                      
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✓ Health data fetched and loaded'),
                          ),
                        );
                      }
                    } catch (e) {
                      if (!context.mounted) return;
                      final msg = e.toString();
                      String userMsg = 'Failed to fetch data: $msg';
                      if (msg.contains('401') ||
                          msg.contains('Token expired')) {
                        userMsg =
                            'Sahha token expired. Update SahhaService.authorizationHeader.';
                      } else if (msg.contains('Missing database table')) {
                        userMsg =
                            'Sahha tables missing — run database_schema.sql in Supabase.';
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(userMsg),
                          duration: const Duration(seconds: 6),
                        ),
                      );
                    } finally {
                      provider.setFetchingSahha(false);
                    }
                  },
                  backgroundColor: AppColors.statusGreenGradientStart,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                  child: Icon(
                    Icons.cloud_download,
                    color: AppColors.stableGreen,
                    size: 28,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _maybeShowSensorPrompt(BuildContext context) async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'sahha_auto_sensor_prompt_${user.id}';
      if (prefs.getBool(key) == true) return;

      final sensors = SahhaSensorsService.trackedSensors;
      final status = await SahhaSensorsService.checkSensorStatus(sensors);
      if (status == SahhaSensorStatus.enabled) {
        await prefs.setBool(key, true);
        return;
      }

      // Mark first-time prompt as handled before showing dialog
      await prefs.setBool(key, true);

      if (!context.mounted) return;

      // Show dialog first
      final shouldOpenSettings = await showSahhaAuthRequiredDialog(context);
      
      if (shouldOpenSettings != true) return;
      if (!context.mounted) return;

      try {
        final profile = await SupabaseService.getProfile();
        final sahhaId = profile?['sahha_profile_id']?.toString();
        if (sahhaId == null || sahhaId.trim().isEmpty) {
          await SupabaseService.ensureSahhaProfile();
        }

        // Open app settings so user can grant permissions
        await SahhaSensorsService.openAppSettings();

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable health permissions in settings and return to the app.'),
          ),
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppStrings.healthSetupFailed.tr()}: $e')),
          );
        }
      }
    } catch (_) {
    }
  }

  Route _createNotificationRoute() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          NotificationScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  Widget _buildTabContent(HomeProvider provider) {
    switch (provider.selectedBottomNavIndex) {
      case 0:
        return const ProfileScreen(
          key: ValueKey('profile_tab'),
          showHeader: true,
        );
      case 2:
        return const ExerciseScreen(key: ValueKey('exercise_tab'));
      case 1:
      default:
        return RefreshIndicator(
          onRefresh: () async => await provider.refreshData(),
          color: AppColors.stableGreen,
          backgroundColor: AppColors.statusGreenBackground,
          displacement: 36,
          child: SingleChildScrollView(
            key: ValueKey('home_tab_${provider.dataVersion}'),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusCards(provider),
                SizedBox(height: 16.h),
                _buildHealthAndWellnessCards(provider),
                SizedBox(height: 20.h),
                FamilyCircleSection(provider: provider),
                SizedBox(height: 20.h),
                TodaysActivitySection(),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildStatusCards(HomeProvider provider) {
    return Row(
      children: [
        Expanded(
          child: StatusCard(
            icon: AppIcons.checkCircleOutline,
            iconColor: AppColors.stableGreen,
            backgroundColor: AppColors.statusGreenBackground.withOpacity(0.8),
            gradient: const LinearGradient(
              colors: [
                AppColors.statusGreenGradientStart,
                AppColors.statusGreenGradientEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: AppColors.statusGreenBorder.withOpacity(0.8),
            iconAsset: AppImages.check,
            titleStyle: AppTextStyles.statusCardTitleGreen,
            valueStyle: AppTextStyles.statusCardValueGreen,
            descriptionStyle: AppTextStyles.statusCardDescription,
            title: AppStrings.currentStatus.tr(),
            value: provider.healthScoreLabel,
            description: '',
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: StatusCard(
            icon: AppIcons.warningAmber,
            iconColor: AppColors.attentionOrange,
            backgroundColor: AppColors.statusOrangeBackground.withOpacity(0.8),
            gradient: const LinearGradient(
              colors: [
                AppColors.statusOrangeGradientStart,
                AppColors.statusOrangeGradientEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: AppColors.statusOrangeBorder.withOpacity(0.8),
            iconAsset: AppImages.invalid,
            center: true,
            titleStyle: AppTextStyles.statusCardTitleOrange,
            valueStyle: AppTextStyles.statusCardValueOrange,
            descriptionStyle: AppTextStyles.statusCardDescription,
            title: AppStrings.futureOutlook.tr(),
            value: '--',
            description: '',
          ),
        ),
      ],
    );
  }

  Widget _buildHealthAndWellnessCards(HomeProvider provider) {
    return Row(
      children: [
        Expanded(child: HealthScoreCard()),
        SizedBox(width: 12.w),
        Expanded(child: WellnessTrendCard()),
      ],
    );
  }
}