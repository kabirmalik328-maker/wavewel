import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/home/view/widgets/ai_health_timeline_section.dart';
import 'package:afiawellness/features/home/view/widgets/family_circle_section.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/todays_activity_section.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/home/view/widgets/wellness_past_days_section.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/services/notification_service.dart';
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
                                  '${AppStrings.sahhaTablesMissing.tr()}: ${provider.missingSahhaTables.join(', ')}. '
                                  '${AppStrings.runDatabaseSchemaSql.tr()}',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                  ),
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
                                        NotificationService.show(
                                          context,
                                          AppStrings.sqlCopiedMessage.tr(),
                                        );
                                      }
                                    },
                                    child: Text(
                                      AppStrings.copySql.tr(),
                                      style: const TextStyle(color: AppColors.white),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      await provider.checkSahhaTables();
                                      final msg = provider.sahhaTablesMissing
                                          ? "${AppStrings.needAttention.tr()}: ${provider.missingSahhaTables.join(', ')}"
                                          : AppStrings.allSahhaTablesPresent.tr();
                                      if (context.mounted) {
                                        NotificationService.show(
                                          context,
                                          msg,
                                        );
                                      }
                                    },
                                    child: Text(
                                      AppStrings.verify.tr(),
                                      style: const TextStyle(color: AppColors.white),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        provider.clearSahhaMissing(),
                                    child: Text(
                                      AppStrings.dismiss.tr(),
                                      style: const TextStyle(color: AppColors.white),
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
                          color: AppColors.black.withValues(alpha: 0.35),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(color: AppColors.white),
                              const SizedBox(height: 12),
                              Text(
                                AppStrings.fetchingHealthData.tr(),
                                style: const TextStyle(color: AppColors.white),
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
                      NotificationService.show(
                        context,
                        AppStrings.pleaseSignInFirst.tr(),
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
                      await provider.loadLocalStats();

                      await SahhaDataService.fetchAndSaveAll(
                        startDate: fmt(start),
                        endDate: fmt(end),
                      );

                      await provider.loadSahhaData();

                        if (context.mounted) {
                        NotificationService.show(
                          context,
                          AppStrings.healthDataFetchedLoaded.tr(),
                        );
                      }
                      } catch (e) {
                      if (!context.mounted) return;
                      final msg = e.toString();
                      NotificationService.show(
                        context,
                        AppStrings.failedToFetchData.tr(args: [msg]),
                        duration: const Duration(seconds: 6),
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

      await prefs.setBool(key, true);

      if (!context.mounted) return;

      final shouldOpenSettings = await showSahhaAuthRequiredDialog(context);

      if (shouldOpenSettings != true) return;
      if (!context.mounted) return;

      try {
        final profile = await SupabaseService.getProfile();
        final sahhaId = profile?['sahha_profile_id']?.toString();
        if (sahhaId == null || sahhaId.trim().isEmpty) {
          await SupabaseService.ensureSahhaProfile();
        }

        final enableStatus = await SahhaSensorsService.enableSensors(
          SahhaSensorsService.trackedSensors,
        );

        if (enableStatus == SahhaSensorStatus.enabled ||
            enableStatus == SahhaSensorStatus.pending) {
          if (!context.mounted) return;
          NotificationService.show(
            context,
            AppStrings.permissionRequestOpened.tr(),
          );
          return;
        }

        await SahhaSensorsService.openAppSettings();

        if (!context.mounted) return;

        NotificationService.show(
          context,
          AppStrings.enableHealthPermissions.tr(),
        );
      } catch (e) {
        if (context.mounted) {
          NotificationService.show(
            context,
            '${AppStrings.healthSetupFailed.tr()}: $e',
          );
        }
      }
    } catch (_) {}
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
            return ProfileScreen(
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
                    AiHealthTimelineSection(),
                SizedBox(height: 16.h),
                TodaysActivitySection(),
                SizedBox(height: 20.h),
                    WellnessPastDaysSection(),
                SizedBox(height: 20.h),
                FamilyCircleSection(provider: provider),
              ],
            ),
          ),
        );
    }
  }
}
