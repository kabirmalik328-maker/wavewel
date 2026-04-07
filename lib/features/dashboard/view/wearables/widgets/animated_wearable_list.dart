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
        final deviceLabel = deviceId.isNotEmpty ? deviceId : rawDeviceType;

        return WearableCard(
          deviceName: deviceName,
          deviceType: deviceLabel,
          connected: device['connected'] == true,
          battery: (device['battery'] is int)
              ? device['battery'] as int
              : int.tryParse('${device['battery']}') ?? 100,
          lastSync: device['lastSync']?.toString() ?? '',
          onDelete: () => widget.onDelete(index),
        );
      },
    );
  }
}
