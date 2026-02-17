import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/wearables/widgets/animated_wearable_list.dart';
import 'package:flutter/material.dart';
import 'widgets/wearable_card.dart';
import 'widgets/link_wearable_button.dart';
import 'widgets/wearable_device_list.dart';

import 'widgets/wearables_app_bar.dart';
import '../home/view/widgets/home_bottom_nav_bar.dart';
import '../home/viewmodel/home_provider.dart';
import 'package:provider/provider.dart';

class WearablesScreen extends StatelessWidget {
  const WearablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeProvider(),
      child: const _WearablesScreenContent(),
    );
  }
}

class _WearablesScreenContent extends StatelessWidget {
  const _WearablesScreenContent();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HomeProvider>(context);
    return SafeArea(
      child: Scaffold(
        appBar: const WearablesAppBar(),
        drawer: const MenuDrawer(),
        backgroundColor: const Color(0xFFFAF9F6),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Center(child: LinkWearableButton()),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Your Devices',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Expanded(child: AnimatedWearableList()),
          ],
        ),
        bottomNavigationBar: HomeBottomNavBar(provider: provider),
      ),
    );
  }
}
