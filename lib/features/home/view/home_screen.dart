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

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../viewmodel/home_provider.dart';
import '../../menu/view/menu_drawer_screen.dart';
import '../../../core/services/sahha_service.dart';
import '../../../core/services/supabase_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Clear Google Auth state on Home
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      auth.clearOAuthIntent();
    });
    return ChangeNotifierProvider(
      create: (_) => HomeProvider(),
      child: const _HomeScreenContent(),
    );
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
            return SafeArea(
              child: Scaffold(
                extendBody:
                    true, // ✅ important for center floating home button overlap
                backgroundColor: AppColors.backgroundColor,
                drawer: const MenuDrawer(),
                // Removed endDrawer

                body: Stack(
                  children: [
                    SafeArea(
                      child: Column(
                        children: [
                          // Show TopBar on Home and Exercise (hide on Profile)
                          if (provider.selectedBottomNavIndex != 0)
                            Builder(
                              builder: (context) => TopBar(
                                onMenuTap: () => Scaffold.of(context).openDrawer(),
                                onNotificationTap: () {
                                  Navigator.of(context).push(_createNotificationRoute());
                                },
                              ),
                            ),

                          // Show Sahha DB missing banner (developer/admin) so user can run migration
                          if (provider.sahhaTablesMissing)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              child: MaterialBanner(
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                content: Text(
                                  'Sahha DB tables missing: ${provider.missingSahhaTables.join(', ')}. Run the repo database_schema.sql in your Supabase SQL editor.',
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.orange.shade700,
                                actions: [
                                  TextButton(
                                    onPressed: () async {
                                      const sahhaSql = '''
-- sahha_responses
CREATE TABLE IF NOT EXISTS sahha_responses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id TEXT REFERENCES profiles(id) ON DELETE CASCADE,
  endpoint TEXT NOT NULL,
  params JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- sahha_score (minimal)
CREATE TABLE IF NOT EXISTS sahha_score (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id TEXT REFERENCES profiles(id) ON DELETE CASCADE,
  start_datetime TIMESTAMP WITH TIME ZONE,
  end_datetime TIMESTAMP WITH TIME ZONE,
  score_type TEXT,
  score_value NUMERIC,
  components JSONB,
  response JSONB,
  fetched_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);
''';
                                      await Clipboard.setData(ClipboardData(text: sahhaSql));
                                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sahha SQL copied to clipboard — paste into Supabase SQL editor')));
                                    },
                                    child: const Text('Copy SQL', style: TextStyle(color: Colors.white)),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final res = await provider.verifySahhaTables();
                                      final msg = res.isEmpty ? 'All Sahha tables present' : 'Missing: ${res.join(', ')}';
                                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                                    },
                                    child: const Text('Verify', style: TextStyle(color: Colors.white)),
                                  ),
                                  TextButton(
                                    onPressed: () => provider.clearSahhaMissing(),
                                    child: const Text('Dismiss', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),

                          // AnimatedSwitcher switches between Home, Profile, Exercise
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
                                  child: SlideTransition(position: inAnim, child: child),
                                );
                              },
                              child: _buildTabContent(provider),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Loading overlay when fetching Sahha data
                    if (provider.isFetchingSahha)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.35),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(height: 12),
                              Text('Fetching health data...', style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

                // ✅ New custom nav bar (Profile, Home center, Exercise) all clickable
                bottomNavigationBar: HomeBottomNavBar(provider: provider),
                floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
                floatingActionButton: FloatingActionButton(
                  onPressed: () async {
                    final uid = SupabaseService.currentUser?.id;
                    if (uid == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Please sign in to fetch Sahha data.'),
                      ));
                      return;
                    }

                    provider.setFetchingSahha(true);

                    final end = DateTime.now();
                    final start = end.subtract(const Duration(days: 6));
                    final startStr = '${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
                    final endStr = '${end.year.toString().padLeft(4, '0')}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';

                    try {
                      await SahhaService.fetchAndSaveAll(profileId: uid, startDate: startStr, endDate: endStr);
                      await provider.loadSahhaData();
                      provider.notifyListeners();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Sahha data fetched, saved and loaded.'),
                      ));
                    } catch (e) {
                      final msg = e.toString();
                      if (msg.contains('Database not initialised for Sahha') || msg.contains('Missing database table')) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Sahha tables missing in Supabase — run database_schema.sql (see DATABASE_SETUP.md)'),
                          duration: Duration(seconds: 6),
                        ));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Failed to fetch/save: $e'),
                        ));
                      }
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

  Route _createNotificationRoute() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>  NotificationScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Returns the widget for the currently selected tab. Keyed for AnimatedSwitcher
  Widget _buildTabContent(HomeProvider provider) {
    switch (provider.selectedBottomNavIndex) {
      case 0: // Profile
        // Use ProfileScreen directly, no extra padding, full width/height
        return const ProfileScreen(
          key: ValueKey('profile_tab'),
          showHeader: true,
        );

      case 2: // Exercise
        return SizedBox(
          key: const ValueKey('exercise_tab'),
          child: const ExerciseScreen(),
        );

      case 1: // Home (default)
      default:
        return SingleChildScrollView(
          key: ValueKey('home_tab_${provider.dataVersion}'),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCards(provider),
              SizedBox(height: 16.h),
              _buildHealthAndWellnessCards(provider),
              SizedBox(height: 20.h),
              FamilyCircleSection(provider: provider),
              SizedBox(height: 20.h),
              TodaysActivitySection(provider: provider),
            ],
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
            value: provider.currentStatus,
            description: provider.currentStatusDescription,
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
            value: provider.futureOutlook,
            description: provider.futureOutlookDescription,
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
