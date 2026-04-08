import 'package:afiawellness/features/dashboard/view/exercise/view/widgets/exercise_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/biometric_provider.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/viewmodel/menu_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/controller/menu_controller.dart'
  as menu_ctrl;

import 'widgets/drawer_header.dart';
import 'widgets/drawer_user_section.dart';
import 'widgets/drawer_menu_item.dart';
import 'widgets/drawer_biometric_switch_row.dart';
import 'widgets/drawer_logout_button.dart';
import 'widgets/drawer_version_tile.dart';

class MenuDrawer extends StatefulWidget {
  const MenuDrawer({super.key});

  @override
  State<MenuDrawer> createState() => _MenuDrawerState();
}

class _MenuDrawerState extends State<MenuDrawer> {
  late menu_ctrl.MenuController _controller;

  @override
  void initState() {
    super.initState();
    final vm = Provider.of<MenuViewModel>(context, listen: false);
    _controller = menu_ctrl.MenuController(context: context, viewModel: vm);
    context.read<BiometricProvider>().reload();

    final userId = SupabaseService.currentUser?.id;
    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        vm.loadProfile(userId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    final displayName =
        user?.userMetadata?['full_name']?.toString() ??
        user?.userMetadata?['name']?.toString() ??
        AppStrings.guestUser.tr();
    final email = user?.email ?? AppStrings.noEmailAvailable.tr();
    final avatar =
        user?.userMetadata?['avatar_url'] ?? user?.userMetadata?['picture'];

    return Drawer(
      backgroundColor: AppColors.white.withOpacity(0.95),
      child: SafeArea(
        child: Consumer<MenuViewModel>(
          builder: (context, viewModel, child) {
            final afiaId = viewModel.afiaId;
            final sahhaId = viewModel.sahhaId;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      DrawerHeaderBar(onClose: () => Navigator.pop(context)),
                      Divider(height: 1.h, color: AppColors.borderLight),
                      SizedBox(height: 18.h),

                      DrawerUserSection(
                        displayName: displayName,
                        email: email,
                        avatarUrl: avatar?.toString(),
                        afiaId: afiaId,
                        sahhaId: sahhaId,
                        afiaLabel: afiaId == null
                            ? (viewModel.isLoading
                                  ? AppStrings.generatingAfiaId.tr()
                                  : null)
                            : null,
                        onShare: afiaId == null
                            ? null
                            : () => _controller.handleShareAfiaId(afiaId),
                        onCopy: afiaId == null
                            ? null
                            : () => _controller.handleCopyAfiaId(afiaId),
                        onTap: () =>
                            _controller.handleNavigation(AppRoutes.profile),
                      ),
                      SizedBox(height: 20.h),

                      Divider(height: 1, color: AppColors.borderLight),


                      SizedBox(height: 12.h),

                      DrawerMenuItem(
                        svgAsset: AppImages.plans,
                        label: AppStrings.plans.tr(),
                        onTap: () =>
                            _controller.handleNavigation(AppRoutes.plans),
                      ),
                      DrawerMenuItem(
                        svgAsset: AppImages.relative,
                        label: AppStrings.relatives.tr(),
                        onTap: () =>
                            _controller.handleNavigation(AppRoutes.relatives),
                      ),
                      DrawerMenuItem(
                        svgAsset: AppImages.device,
                        label: AppStrings.Wearables.tr(),
                        onTap: () =>
                            _controller.handleNavigation(AppRoutes.wearables),
                      ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/device.svg',
                      //   label: AppStrings.sensors.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.sensors),
                      // ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/device.svg',
                      //   label: AppStrings.samples.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.samples),
                      // ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/device.svg',
                      //   label: AppStrings.stats.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.stats),
                      // ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/device.svg',
                      //   label: AppStrings.biomarkers.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.biomarkers),
                      // ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/device.svg',
                      //   label: AppStrings.scores.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.scores),
                      // ),
                      // DrawerMenuItem(
                      //   svgAsset: 'assets/images/pers.svg',
                      //   label: AppStrings.demographics.tr(),
                      //   onTap: () => _controller.handleNavigation(AppRoutes.demographics),
                      // ),
                      DrawerMenuItem(
                        svgAsset: AppImages.market,
                        label: AppStrings.AfiaStore.tr(),
                        onTap: () {
                          Navigator.pop(context);
                          // Show the same Ã¢â‚¬Å“Coming SoonÃ¢â‚¬Â preview used on the Exercise tab
                          Future.microtask(() {
                            showDialog(
                              context: context,
                              barrierDismissible: true,
                              barrierColor: AppColors.black.withOpacity(0.55),
                              builder: (_) => ExercisePreview(
                                subtitle: AppStrings.afiaStorePreviewText.tr(),
                              ),
                            );
                          });
                        },
                      ),

                      DrawerBiometricSwitchRow(
                        onEnableRequested: () =>
                            _controller.handleEnableBiometric(),
                      ),

                      SizedBox(height: 15.h),
                      Divider(height: 1.h, color: AppColors.borderLight),
                      SizedBox(height: 2.h),

                      DrawerLogoutButton(
                        onLogout: () => _controller.handleLogout(),
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
                // Padding(
                //   padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                 const DrawerVersionTile(),
                // ),
              ],
            );
          },
        ),
      ),
    );
  }
}

