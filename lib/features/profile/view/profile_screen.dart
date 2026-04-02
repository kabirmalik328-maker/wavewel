import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/dashboard/view/widgets/top_bar.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/view/widgets/account_information_card.dart';
import 'package:afiawellness/features/profile/view/widgets/afia_memeber_card.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_header.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_logout_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_option_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_progress_card.dart';
import 'package:afiawellness/features/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_controller.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_viewmodel.dart';
import 'package:afiawellness/features/profile/repository/profile_repository.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';

import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'widgets/logout_confirm_dialog.dart';
import 'widgets/health_data_dialog.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer_screen.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ProfileScreen extends StatefulWidget {
  final bool showHeader;
  final bool showBottomNavigation;

  const ProfileScreen({
    super.key,
    this.showHeader = true,
    this.showBottomNavigation = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SettingsViewModel>();
      if (!provider.loaded) {
        provider.loadProfile();
      }
    });
  }

  String _normalizeId(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned.replaceFirst(
      RegExp(r'^(user[_:\-]*)', caseSensitive: false),
      '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.auth.currentUser;
    final userName =
        user?.userMetadata?['full_name'] ?? user?.userMetadata?['name'] ?? '';
    final userEmail = user?.email ?? '';

    return Consumer<SettingsViewModel>(
      builder: (context, settingsProvider, _) {
        final profileFuture = SupabaseService.getProfile();
        final hasParentScaffold = Scaffold.maybeOf(context) != null;
        final shouldShowBottomNavigation =
            widget.showBottomNavigation && !hasParentScaffold;

        return SafeArea(
          child: Scaffold(
            drawer: const MenuDrawer(),
            backgroundColor: Colors.transparent,
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFEAF6F2), Color(0xFFF8FAFB)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Builder(
                      builder: (scaffoldContext) => TopBar(
                        onMenuTap: () =>
                            Scaffold.of(scaffoldContext).openDrawer(),
                        onNotificationTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => NotificationScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: 40.h),
                        child: Container(
                          child: Column(
                            children: [
                              FutureBuilder<Map<String, dynamic>?>(
                                future: profileFuture,
                                builder: (ctx, snap) {
                                  final profile = snap.data ?? {};
                                  final rawAfiaId =
                                      profile['afia_id']?.toString() ?? '';
                                  final rawSahhaId = profile['sahha_profile_id']
                                      ?.toString();
                                  final afiaId = _normalizeId(rawAfiaId);
                                  final sahhaId = rawSahhaId != null
                                      ? _normalizeId(rawSahhaId)
                                      : null;
                                  final name =
                                      (settingsProvider.loaded &&
                                          settingsProvider.userName
                                              .trim()
                                              .isNotEmpty)
                                      ? settingsProvider.userName
                                      : (profile['full_name']?.toString() ??
                                            userName);
                                  final emailVal =
                                      (settingsProvider.loaded &&
                                          settingsProvider.userEmail
                                              .trim()
                                              .isNotEmpty)
                                      ? settingsProvider.userEmail
                                      : (profile['email']?.toString() ??
                                            userEmail);
                                  final avatar =
                                      profile['avatar_url']?.toString() ??
                                      user?.userMetadata?['avatar_url']
                                          ?.toString() ??
                                      user?.userMetadata?['picture']
                                          ?.toString();

                                  // Calculate progress
                                  final providerAge = settingsProvider.age
                                      ?.trim();
                                  final providerWeight = settingsProvider.weight
                                      ?.trim();
                                  final providerPhone = settingsProvider
                                      .userPhone
                                      .trim();

                                  final checks = <String, bool>{
                                    AppStrings.name.tr():
                                        (name != null &&
                                        name.toString().trim().isNotEmpty),
                                    AppStrings.email.tr(): (emailVal
                                        .toString()
                                        .trim()
                                        .isNotEmpty),
                                    AppStrings.avatar.tr():
                                        (avatar != null &&
                                        avatar.toString().trim().isNotEmpty),
                                    AppStrings.phone.tr():
                                        (providerPhone.isNotEmpty) ||
                                        (profile['phone']
                                                ?.toString()
                                                .trim()
                                                .isNotEmpty ==
                                            true),
                                    AppStrings.age.tr():
                                        (providerAge != null &&
                                            providerAge.isNotEmpty) ||
                                        (profile['age'] != null &&
                                            profile['age']
                                                .toString()
                                                .trim()
                                                .isNotEmpty),
                                    AppStrings.weight.tr():
                                        (providerWeight != null &&
                                            providerWeight.isNotEmpty) ||
                                        (profile['weight'] != null &&
                                            profile['weight']
                                                .toString()
                                                .trim()
                                                .isNotEmpty),
                                    AppStrings.afiaId.tr(): (afiaId.isNotEmpty),
                                  };

                                  final total = checks.length;
                                  final filled = checks.values
                                      .where((v) => v)
                                      .length;
                                  final progress = total == 0
                                      ? 0.0
                                      : (filled / total);

                                  final isComplete =
                                      settingsProvider.profileComplete ||
                                      progress >= 1.0;

                                  final missing = checks.entries
                                      .where((e) => !e.value)
                                      .map((e) => e.key)
                                      .toList();

                                  final subtitle = isComplete
                                      ? AppStrings.profileCompleteGreatJob.tr()
                                      : "${AppStrings.completeLabel.tr()}: ${missing.take(3).join(', ')}${missing.length > 3 ? '...' : ''}";

                                  final created = profile['created_at']
                                      ?.toString();
                                  String memberSince = AppStrings.unknown.tr();
                                  if (created != null) {
                                    try {
                                      final dt = DateTime.parse(
                                        created,
                                      ).toLocal();
                                      // Use the locale properly for date formatting
                                      final locale = context.locale;
                                      memberSince = DateFormat.yMMMMd(
                                        locale.languageCode,
                                      ).format(dt);
                                    } catch (_) {}
                                  }

                                  return Column(
                                    children: [
                                      if (widget.showHeader)
                                        ProfileHeader(
                                          name: name,
                                          email: emailVal,
                                          avatarUrl: avatar,
                                          afiaId: afiaId.isEmpty
                                              ? null
                                              : afiaId,
                                          sahhaId:
                                              (sahhaId != null &&
                                                  sahhaId.trim().isNotEmpty)
                                              ? sahhaId
                                              : null,
                                          isComplete: isComplete,
                                          onCompletePressed: () async {
                                            final profileController =
                                                ProfileController(
                                                  context: context,
                                                  viewModel:
                                                      Provider.of<
                                                        ProfileViewModel
                                                      >(context, listen: false),
                                                  repository:
                                                      ProfileRepository(),
                                                );
                                            final updated =
                                                await showDialog<bool>(
                                                  context: context,
                                                  builder: (ctx) =>
                                                      HealthDataDialog(
                                                        initialData: profile,
                                                        controller:
                                                            profileController,
                                                        onSaved: () {
                                                          settingsProvider
                                                              .refreshProfile();
                                                        },
                                                      ),
                                                );

                                            if (updated == true && mounted) {
                                              settingsProvider
                                                  .setProfileCompleted(true);
                                            }
                                          },
                                          onBack: () =>
                                              Navigator.maybePop(context),
                                        ),
                                      SizedBox(height: 14.h),

                                      if (!isComplete) ...[
                                        ProfileProgressCard(
                                          progress: progress,
                                          subtitle: subtitle,
                                        ),
                                        SizedBox(height: 14.h),
                                      ],

                                      AccountInformationCard(
                                        afiaId: afiaId.isEmpty ? '#-' : afiaId,
                                        sahhaId: sahhaId,
                                        name: name,
                                        memberSince: memberSince,
                                      ),
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: 16.h),

                              ProfileOptionTile(
                                icon: AppIcons.settings,
                                iconColor: AppColors.primaryBlue,
                                iconBg: AppColors.lightBlueBackground,
                                title: AppStrings.accountSettings.tr(),
                                subtitle: AppStrings.manageInfoSecurity.tr(),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const AccountSettingsScreen(),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              ProfileLogoutTile(
                                title: AppStrings.logout.tr(),
                                subtitle: AppStrings.logoutSubtitle.tr(),
                                onTap: () async {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: true,
                                    builder: (ctx) => LogoutConfirmDialog(
                                      onLogout: () async {
                                        Navigator.of(ctx).pop();
                                        final auth = context
                                            .read<AuthProvider>();
                                        await auth.signOut();
                                        if (context.mounted) {
                                          context.go(AppRoutes.signin);
                                        }
                                      },
                                      onCancel: () {
                                        Navigator.of(ctx).pop();
                                      },
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              AfiaMemberCard(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: shouldShowBottomNavigation
                ? const AppBottomNavigation(currentIndex: 0)
                : null,
          ),
        );
      },
    );
  }
}
