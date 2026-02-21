import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearable_card.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AnimatedWearableList extends StatefulWidget {
  const AnimatedWearableList({super.key});

  @override
  State<AnimatedWearableList> createState() => _AnimatedWearableListState();
}

class _AnimatedWearableListState extends State<AnimatedWearableList> with TickerProviderStateMixin {
  final List<Map<String, dynamic>> devices = [
    {
      'deviceName': 'Apple Watch Series 8',
      'deviceType': 'Series 8',
      AppStrings.connected.tr(): true,
      'battery': 85,
      'lastSync': '2 mins ago',
    },
    {
      'deviceName': 'iPhone 14 Pro',
      'deviceType': 'iPhone 14 Pro',
      AppStrings.connected.tr(): true,
      'battery': 92,
      'lastSync': '5 mins ago',
    },
  ];
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  bool _animationsStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startStaggeredAnimation());
  }

  void _startStaggeredAnimation() async {
    if (_animationsStarted) return;
    _animationsStarted = true;
    for (int i = 0; i < devices.length; i++) {
      await Future.delayed(const Duration(milliseconds: 350));
      _listKey.currentState?.insertItem(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _listKey,
      initialItemCount: 0,
      itemBuilder: (context, index, animation) {
        final device = devices[index];
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: WearableCard(
            deviceName: device['deviceName'],
            deviceType: device['deviceType'],
            connected: device[AppStrings.connected.tr()],
            battery: device['battery'],
            lastSync: device['lastSync'],
            onDelete: () {
              final removed = devices.removeAt(index);
              _listKey.currentState?.removeItem(
                index,
                (context, anim) => SizeTransition(
                  sizeFactor: anim,
                  child: WearableCard(
                    deviceName: removed['deviceName'],
                    deviceType: removed['deviceType'],
                    connected: removed[AppStrings.connected.tr()],
                    battery: removed['battery'],
                    lastSync: removed['lastSync'],
                  ),
                ),
                duration: const Duration(milliseconds: 350),
              );
              setState(() {});
            },
          ),
        );
      },
    );
  }
}
