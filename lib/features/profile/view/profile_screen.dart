import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/controllers/profile_controller.dart';
import 'package:afiawellness/features/profile/repository/profile_repository.dart';
import 'package:afiawellness/features/profile/view/widgets/account_information_card.dart';
import 'package:afiawellness/features/profile/view/widgets/afia_memeber_card.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_header.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_logout_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_option_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_progress_card.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_viewmodel.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  final bool showHeader;

  const ProfileScreen({super.key, this.showHeader = true});

  @override
  Widget build(BuildContext context) {
    return _ProfileScreenContent(showHeader: showHeader);
  }
}

class _ProfileScreenContent extends StatefulWidget {
  final bool showHeader;

  const _ProfileScreenContent({required this.showHeader});

  @override
  State<_ProfileScreenContent> createState() => _ProfileScreenContentState();
}

class _ProfileScreenContentState extends State<_ProfileScreenContent> {
  late ProfileController _controller;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<ProfileViewModel>();
    _controller = ProfileController(
      context: context,
      viewModel: viewModel,
      repository: context.read<ProfileRepository>(),
    );
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.loadProfile();
      final settingsViewModel = context.read<SettingsViewModel>();
      settingsViewModel.loadProfile(force: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProfileViewModel, SettingsViewModel>(
      builder: (context, viewModel, settingsViewModel, _) {
        if (viewModel.loading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final progressInfo = viewModel.getProgressInfo(settingsViewModel);
        final progress = progressInfo['progress']!;
        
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
                      child: RefreshIndicator(
                        onRefresh: () async => viewModel.refreshProfile(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 40.h),
                          child: Column(
                            children: [
                              if (widget.showHeader)
                                ProfileHeader(
                                  name: viewModel.name,
                                  email: viewModel.email,
                                  avatarUrl: viewModel.avatarUrl.isEmpty ? null : viewModel.avatarUrl,
                                  afiaId: viewModel.afiaId.isEmpty ? null : viewModel.afiaId,
                                  sahhaId: viewModel.sahhaId,
                                  isComplete: viewModel.isProfileComplete(progress),
                                  onCompletePressed: () => _controller.handleUpdateProfile(),
                                  onBack: () => _controller.handleBack(),
                                ),
                              SizedBox(height: 8.h),
                              
                              if (!viewModel.isProfileComplete(progress)) ...[
                                ProfileProgressCard(
                                  progress: progress,
                                  subtitle: viewModel.getSubtitle(settingsViewModel, progress),
                                ),
                                SizedBox(height: 10.h),
                              ],
                              
                              AccountInformationCard(
                                afiaId: viewModel.afiaId.isEmpty ? '#-' : viewModel.afiaId,
                                sahhaId: viewModel.sahhaId,
                                name: viewModel.name,
                                memberSince: viewModel.getMemberSince(context),
                              ),
                              SizedBox(height: 10.h),

                              ProfileOptionTile(
                                icon: AppIcons.settings,
                                iconColor: AppColors.primaryBlue,
                                iconBg: AppColors.lightBlueBackground,
                                title: AppStrings.accountSettings.tr(),
                                subtitle: AppStrings.manageInfoSecurity.tr(),
                                onTap: () => _controller.handleNavigateToSettings(),
                              ),
                              SizedBox(height: 10.h),

                              ProfileLogoutTile(
                                title: AppStrings.logout.tr(),
                                subtitle: AppStrings.logoutSubtitle.tr(),
                                onTap: () => _controller.handleSignOut(),
                              ),
                              SizedBox(height: 10.h),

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
