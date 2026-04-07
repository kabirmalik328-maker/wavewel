import 'package:afiawellness/features/dashboard/view/menu_drawer/menu_drawer_screen.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/dashboard/view/wearables/controller/wearables_controller.dart';
import 'package:afiawellness/features/dashboard/view/wearables/viewmodel/wearables_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:go_router/go_router.dart';
import 'widgets/animated_wearable_list.dart';
import 'widgets/link_wearable_button.dart';
import 'widgets/wearables_app_bar.dart';
import 'package:afiawellness/features/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/app/routes/app_routes.dart';

class WearablesScreen extends StatelessWidget {
  final bool isSetupFlow;

  const WearablesScreen({
    super.key,
    this.isSetupFlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return _WearablesScreenContent(isSetupFlow: isSetupFlow);
  }
}

class _WearablesScreenContent extends StatefulWidget {
  final bool isSetupFlow;

  const _WearablesScreenContent({
    required this.isSetupFlow,
  });

  @override
  State<_WearablesScreenContent> createState() =>
      _WearablesScreenContentState();
}

class _WearablesScreenContentState extends State<_WearablesScreenContent> {
  late WearablesController _controller;

  Future<void> _handleSetupBackPressed() async {
    final auth = context.read<AuthProvider>();
    await auth.signOut();
    if (!mounted) return;
    context.go(AppRoutes.signin);
  }

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<WearablesViewModel>();
    _controller = WearablesController(context: context, viewModel: viewModel);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.loadDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WearablesViewModel>(
      builder: (context, viewModel, child) {
        final hasDevices = viewModel.devices.isNotEmpty;

        return SafeArea(
          child: Scaffold(
            appBar: widget.isSetupFlow
                ? WearablesAppBar(
                    showMenu: false,
                    onBack: () {
                      _handleSetupBackPressed();
                    },
                  )
                : const WearablesAppBar(),
            drawer: widget.isSetupFlow ? null : const MenuDrawer(),
            backgroundColor: AppColors.backgroundColor,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isSetupFlow) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        AppStrings.monitorYourHealth.tr(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        AppStrings.monitorYourHealthDesc.tr(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF667085),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Center(
                  child: LinkWearableButton(
                    onPressed: () {
                      _controller.handleConnectDevice(
                        navigateToDashboardOnSuccess: widget.isSetupFlow,
                      );
                    },
                  ),
                ),
                if (widget.isSetupFlow) ...[
                  const SizedBox(height: 12),
                  if (hasDevices)
                    Center(
                      child: SizedBox(
                        width: 320,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            _controller.completeSetupFromExistingDevice();
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            AppStrings.continue_.tr(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    AppStrings.yourDevices.tr(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: AnimatedWearableList(
                    devices: viewModel.devices,
                    onDelete: (index) => _controller.handleDeleteDevice(index),
                    isLoading: viewModel.isLoading,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: widget.isSetupFlow
                ? null
                : const AppBottomNavigation(currentIndex: 1),
          ),
        );
      },
    );
  }
}
