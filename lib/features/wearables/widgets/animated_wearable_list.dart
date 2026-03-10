import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearable_card.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AnimatedWearableList extends StatelessWidget {
  final List<Map<String, dynamic>> devices;
  final ValueChanged<int> onDelete;

  const AnimatedWearableList({
    super.key,
    required this.devices,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return Center(
        child: Text(
          AppStrings.noDevicesLinkedYet.tr(),
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final device = devices[index];
        final rawLastSync = (device['lastSync'] ?? AppStrings.justNow)
            .toString();
        final lastSyncText = rawLastSync == AppStrings.justNow
            ? AppStrings.justNow.tr()
            : rawLastSync;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 260 + (index * 90)),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 14),
              child: child,
            ),
          ),
          child: WearableCard(
            deviceName: (device['deviceName'] ?? '').toString(),
            deviceType: (device['deviceType'] ?? '').toString(),
            connected: device['connected'] == true,
            battery: (device['battery'] ?? 0) as int,
            lastSync: lastSyncText,
            deviceIcon: device['icon'] as IconData? ?? Icons.watch,
            iconBackground:
                device['iconBg'] as Color? ?? const Color(0xFFE6F5EC),
            iconColor: device['iconColor'] as Color? ?? const Color(0xFF1FAE66),
            onDelete: () => onDelete(index),
          ),
        );
      },
    );
  }
}
