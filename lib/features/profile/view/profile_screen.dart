import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/profile/view/widgets/account_information_card.dart';
import 'package:afiawellness/features/profile/view/widgets/afia_memeber_card.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_header.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_logout_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_option_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_progress_card.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'widgets/logout_confirm_dialog.dart';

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
    final userName = user?.userMetadata?['full_name'] ?? 'Mohammad Ahmad';
    final userEmail = user?.email ?? 'mohammad@example.com';

    // Load profile row to obtain Afia ID and other saved details
    final profileFuture = SupabaseService.getProfile();

    return SafeArea(
      child: Material(
        color: Colors.transparent,
        child: Container(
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
                  onNotificationTap: () {},
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 40.h), // nav bar space
                    child: Container(
                      child: Column(
                        children: [
                          if (showHeader)
                            FutureBuilder<Map<String, dynamic>?>(
                              future: profileFuture,
                              builder: (ctx, snap) {
                                final profile = snap.data;
                                final afiaId = profile?['afia_id']?.toString() ?? '';
                                final name = profile?['full_name']?.toString() ?? userName;
                                final email = profile?['email']?.toString() ?? userEmail;
                                final avatar = profile?['avatar_url']?.toString() ??
                                    user?.userMetadata?['avatar_url']?.toString() ??
                                    user?.userMetadata?['picture']?.toString();
                                return ProfileHeader(
                                  name: name,
                                  email: email,
                                  avatarUrl: avatar,
                                  afiaId: afiaId.isEmpty ? null : afiaId,
                                  onCompletePressed: () {},
                                  onBack: () => Navigator.maybePop(context),
                                );
                              },
                            ),
                          SizedBox(height: 14.h),
                      
                          /// Profile Progress + Account Info
                          ProfileProgressCard(
                            progress: 0.0,
                            subtitle:
                                "Complete your health information for better experience",
                          ),
                          SizedBox(height: 14.h),
                          FutureBuilder<Map<String, dynamic>?>(
                            future: profileFuture,
                            builder: (ctx, snap) {
                              final profile = snap.data;
                              final afiaId = profile?['afia_id']?.toString() ?? '#-';
                              final name = profile?['full_name']?.toString() ?? userName;
                              final created = profile?['created_at']?.toString();
                              String memberSince = 'Unknown';
                              if (created != null) {
                                try {
                                  memberSince = DateTime.parse(created).toLocal().toString().split(' ')[0];
                                } catch (_) {}
                              }
                              return AccountInformationCard(
                                afiaId: afiaId,
                                name: name,
                                memberSince: memberSince,
                              );
                            },
                          ),
                          SizedBox(height: 16.h),
                      
                          /// Account Settings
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
                                  builder: (_) => const AccountSettingsScreen(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                      
                          /// Logout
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
                                    final auth = context.read<AuthProvider>();
                                    await auth.signOut();
                                    if (context.mounted) {
                                      context.push(AppRoutes.signin);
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
                      
                          /// Member Card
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
  }
}
