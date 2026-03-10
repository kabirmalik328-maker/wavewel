import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/view/widgets/account_information_card.dart';
import 'package:afiawellness/features/profile/view/widgets/afia_memeber_card.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_header.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_logout_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_option_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_progress_card.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:afiawellness/features/settings/viewmodel/account_settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'widgets/logout_confirm_dialog.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  final bool showHeader;

  const ProfileScreen({super.key, this.showHeader = true});

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.auth.currentUser;
    final userName =
        user?.userMetadata?['full_name'] ?? user?.userMetadata?['name'] ?? '';
    final userEmail = user?.email ?? '';

    return Consumer<AccountSettingsProvider>(
      builder: (context, settingsProvider, _) {
        final profileFuture = SupabaseService.getProfile();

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
                    TopBar(
                      onMenuTap: () => Scaffold.of(context).openDrawer(),
                      onNotificationTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotificationScreen(),
                          ),
                        );
                      },
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: 40.h),
                        child: Container(
                          child: Column(
                            children: [
                              if (showHeader)
                                FutureBuilder<Map<String, dynamic>?>(
                                  future: profileFuture,
                                  builder: (ctx, snap) {
                                    final profile = snap.data;
                                    final afiaId =
                                        profile?['afia_id']?.toString() ?? '';
                                    final sahhaId = profile?['sahha_profile_id']
                                        ?.toString();
                                    final name =
                                        (settingsProvider.loaded &&
                                            settingsProvider.userName
                                                .trim()
                                                .isNotEmpty)
                                        ? settingsProvider.userName
                                        : (profile?['full_name']?.toString() ??
                                              userName);
                                    final email =
                                        (settingsProvider.loaded &&
                                            settingsProvider.userEmail
                                                .trim()
                                                .isNotEmpty)
                                        ? settingsProvider.userEmail
                                        : (profile?['email']?.toString() ??
                                              userEmail);
                                    final avatar =
                                        profile?['avatar_url']?.toString() ??
                                        user?.userMetadata?['avatar_url']
                                            ?.toString() ??
                                        user?.userMetadata?['picture']
                                            ?.toString();
                                    return ProfileHeader(
                                      name: name,
                                      email: email,
                                      avatarUrl: avatar,
                                      afiaId: afiaId.isEmpty ? null : afiaId,
                                      sahhaId:
                                          (sahhaId != null &&
                                              sahhaId.trim().isNotEmpty)
                                          ? sahhaId
                                          : null,
                                      onCompletePressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const AccountSettingsScreen(),
                                          ),
                                        );
                                      },
                                      onBack: () => Navigator.maybePop(context),
                                    );
                                  },
                                ),
                              SizedBox(height: 14.h),

                              FutureBuilder<Map<String, dynamic>?>(
                                future: profileFuture,
                                builder: (ctx, snap) {
                                  final profile = snap.data ?? {};
                                  final afiaId =
                                      profile['afia_id']?.toString() ?? '';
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
                                        (profile[AppStrings.phone.tr()]
                                            ?.toString()
                                            .trim()
                                            .isNotEmpty ==
                                        true),
                                    AppStrings.age.tr():
                                        (profile[AppStrings.age.tr()] != null &&
                                        profile[AppStrings.age.tr()]
                                            .toString()
                                            .trim()
                                            .isNotEmpty),
                                    AppStrings.weight.tr():
                                        (profile[AppStrings.weight.tr()] !=
                                            null &&
                                        profile[AppStrings.weight.tr()]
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

                                  final nameKey = AppStrings.name.tr();
                                  final emailKey = AppStrings.email.tr();
                                  final phoneKey = AppStrings.phone.tr();
                                  final ageKey = AppStrings.age.tr();
                                  final weightKey = AppStrings.weight.tr();
                                  final afiaIdKey = AppStrings.afiaId.tr();

                                  final missing = checks.entries
                                      .where((e) => !e.value)
                                      .map((e) {
                                        if (e.key == nameKey) {
                                          return nameKey;
                                        } else if (e.key == emailKey) {
                                          return emailKey;
                                        } else if (e.key ==
                                            AppStrings.avatar.tr()) {
                                          return AppStrings.avatar.tr();
                                        } else if (e.key == phoneKey) {
                                          return phoneKey;
                                        } else if (e.key == ageKey) {
                                          return ageKey;
                                        } else if (e.key == weightKey) {
                                          return weightKey;
                                        } else if (e.key == afiaIdKey) {
                                          return AppStrings.afiaId.tr();
                                        } else {
                                          return e.key;
                                        }
                                      })
                                      .toList();
                                  final subtitle = missing.isEmpty
                                      ? AppStrings.profileCompleteGreatJob.tr()
                                      : "${AppStrings.completeLabel.tr()}: ${missing.take(3).join(', ')}${missing.length > 3 ? '...' : ''}";

                                  return ProfileProgressCard(
                                    progress: progress,
                                    subtitle: subtitle,
                                  );
                                },
                              ),
                              SizedBox(height: 14.h),
                              FutureBuilder<Map<String, dynamic>?>(
                                future: profileFuture,
                                builder: (ctx, snap) {
                                  final profile = snap.data;
                                  final afiaId =
                                      profile?['afia_id']?.toString() ?? '#-';
                                  final sahhaId = profile?['sahha_profile_id']
                                      ?.toString();
                                  // Use settingsProvider name when available, just like ProfileHeader
                                  final name =
                                      (settingsProvider.loaded &&
                                          settingsProvider.userName
                                              .trim()
                                              .isNotEmpty)
                                      ? settingsProvider.userName
                                      : (profile?['full_name']?.toString() ??
                                            userName);
                                  final created = profile?['created_at']
                                      ?.toString();
                                  String memberSince = AppStrings.unknown.tr();
                                  if (created != null) {
                                    try {
                                      memberSince = DateTime.parse(
                                        created,
                                      ).toLocal().toString().split(' ')[0];
                                    } catch (_) {}
                                  }
                                  return AccountInformationCard(
                                    afiaId: afiaId,
                                    sahhaId: sahhaId,
                                    name: name,
                                    memberSince: memberSince,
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

                              const AfiaMemberCard(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
