import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/features/dashboard/view/wearables/viewmodel/wearable_device_list_viewmodel.dart';
import 'wearable_card.dart';

class WearableDeviceList extends StatelessWidget {
  const WearableDeviceList({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WearableDeviceListProvider>(
      create: (_) => WearableDeviceListProvider(),
      child: Consumer<WearableDeviceListProvider>(
        builder: (context, provider, child) {
          final devices = provider.devices;

          if (devices.isEmpty) {
            return Center(
              child: Text(
                'No devices connected',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              return WearableCard(
                deviceName: device['deviceName'],
                deviceType: device['deviceType'],
                connected: device['connected'] == true,
                battery: device['battery'],
                lastSync: device['lastSync'],
                onDelete: () {
                  provider.removeDevice(device['id']?.toString() ?? '');
                },
              );
            },
          );
        },
      ),
    );
  }
}
