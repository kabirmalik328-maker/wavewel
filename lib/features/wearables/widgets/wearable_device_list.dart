import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearable_card.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class WearableDeviceList extends StatefulWidget {
  const WearableDeviceList({super.key});

  @override
  State<WearableDeviceList> createState() => _WearableDeviceListState();
}

class _WearableDeviceListState extends State<WearableDeviceList> with TickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final device = devices[index];
        return WearableCard(
          deviceName: device['deviceName'],
          deviceType: device['deviceType'],
          connected: device[AppStrings.connected.tr()],
          battery: device['battery'],
          lastSync: device['lastSync'],
          onDelete: () {
            setState(() {
              devices.removeAt(index);
            });
          },
        );
      },
    );
  }
}
