import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/wearables/controllers/wearables_controller.dart';
import 'package:afiawellness/features/wearables/viewmodel/wearables_viewmodel.dart';
import 'package:afiawellness/features/wearables/view/widgets/animated_wearable_list.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'widgets/link_wearable_button.dart';
import 'widgets/wearables_app_bar.dart';
import '../../home/view/widgets/home_bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/core/config/app_routes.dart';
// import '../../home/viewmodel/home_provider.dart';
import 'package:provider/provider.dart';

class WearablesScreen extends StatelessWidget {
  const WearablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WearablesScreenContent();
  }
}

class _WearablesScreenContent extends StatefulWidget {
  const _WearablesScreenContent();

  @override
  State<_WearablesScreenContent> createState() =>
      _WearablesScreenContentState();
}

class _WearablesScreenContentState extends State<_WearablesScreenContent> {
  late WearablesController _controller;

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
    final HomeProvider homeProvider = Provider.of<HomeProvider>(
      context,
      listen: false,
    );
    return Consumer<WearablesViewModel>(
      builder: (context, viewModel, child) {
        return SafeArea(
          child: Scaffold(
            appBar: const WearablesAppBar(),
            drawer: const MenuDrawer(),
            backgroundColor: AppColors.backgroundColor,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: LinkWearableButton(
                    onPressed: () => _controller.handleConnectDevice(),
                  ),
                ),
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
            bottomNavigationBar: HomeBottomNavBar(
              provider: homeProvider,
              onIndexChanged: (index) {
                if (index == 0) {
                  context.push(AppRoutes.profile);
                } else if (index == 1) {
                  context.push(AppRoutes.home);
                } else if (index == 2) {
                  context.push(AppRoutes.exercise);
                }
              },
            ),
          ),
        );
      },
    );
  }
}
