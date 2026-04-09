import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearable_card.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AnimatedWearableList extends StatefulWidget {
  final List<Map<String, dynamic>> devices;
  final void Function(int index) onDelete;
  final bool isLoading;

  const AnimatedWearableList({
    super.key,
    required this.devices,
    required this.onDelete,
    this.isLoading = false,
  });

  @override
  State<AnimatedWearableList> createState() => _AnimatedWearableListState();
}

class _AnimatedWearableListState extends State<AnimatedWearableList> {
  @override
  Widget build(BuildContext context) {
    if (widget.devices.isEmpty) {
      return Center(
        child: widget.isLoading
            ? const CircularProgressIndicator()
            : Text(
                AppStrings.noDevicesLinkedYet.tr(),
                style: const TextStyle(color: Color(0xFF667085)),
              ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: widget.devices.length,
      itemBuilder: (context, index) {
        final device = widget.devices[index];
        final deviceName = device['deviceName']?.toString().trim() ?? 'Device';
        final deviceId = device['deviceId']?.toString().trim() ?? '';
        final rawDeviceType = device['deviceType']?.toString().trim() ?? '';
        final deviceLabel = rawDeviceType.isNotEmpty
            ? rawDeviceType
            : (deviceId.isNotEmpty ? deviceId : 'Device');
        final rawBattery = device['battery'];
        int? batteryPercent;
        if (rawBattery is int) {
          batteryPercent = rawBattery;
        } else if (rawBattery is num) {
          batteryPercent = rawBattery.round();
        } else {
          batteryPercent = int.tryParse('${device['battery']}');
        }
        if (batteryPercent != null &&
            (batteryPercent < 0 || batteryPercent > 100)) {
          batteryPercent = null;
        }
        final rawLastSync = device['lastSync']?.toString().trim() ?? '';
        final lastSync = rawLastSync.isEmpty
            ? AppStrings.unknown.tr()
            : rawLastSync;

        return WearableCard(
          deviceName: deviceName,
          deviceType: deviceLabel,
          connected: device['connected'] == true,
          battery: batteryPercent,
          lastSync: lastSync,
          onDelete: () => widget.onDelete(index),
        );
      },
    );
  }
}
