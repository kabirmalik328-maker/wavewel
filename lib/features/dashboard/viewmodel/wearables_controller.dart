import 'package:afiawellness/shared/services/health_data_service.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/viewmodel/wearables_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/widgets/wearables_consent_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WearablesController {
  final BuildContext context;
  final WearablesViewModel viewModel;

  WearablesController({required this.context, required this.viewModel});

  Future<void> handleConnectDevice() async {
    final agreed = await showWearablesConsentDialog(context);
    if (agreed != true) return;

    final deviceTemplate = await showAddWearableDeviceDialog(context);
    if (deviceTemplate == null) return;

    viewModel.setLoading(true);

    try {
      await showWearablesSearchingDialog(
        context,
        deviceName: deviceTemplate.deviceName,
        onSimulateConnected: (scannedDevice) async {
          if (kDebugMode) {
            debugPrint(
              '[wearables] add-device callback: template=${deviceTemplate.deviceName}/${deviceTemplate.deviceType}',
            );
            debugPrint('[wearables] scanned device response: $scannedDevice');
          }

          final user = SupabaseService.currentUser;
          if (user == null) return;

          final authorized = await HealthDataService().requestPermissions();
          if (!authorized && context.mounted) {
            NotificationService.show(
              context,
              AppStrings.healthPermissionsRequired.tr(),
            );
          }

          final dbId =
              scannedDevice?['id']?.toString() ??
              'unknown_${DateTime.now().millisecondsSinceEpoch}';
          final deviceName =
              scannedDevice?['name']?.toString() ?? deviceTemplate.deviceName;
          final deviceType = deviceTemplate.deviceType;

          final upsertPayload = {
            'user_id': user.id,
            'bluetooth_device_id': dbId,
            'device_name': deviceName,
            'device_type': deviceType,
            'battery_percent': 100,
            'rssi': scannedDevice?['rssi'] ?? -50,
            'last_sync': DateTime.now().toIso8601String(),
            'meta': {'source': 'controller_refactor'},
          };

          if (kDebugMode) {
            debugPrint('[wearables] upsert payload: $upsertPayload');
          }

          final dbRow = await viewModel.repository.upsertDevice(upsertPayload);

          if (kDebugMode) {
            debugPrint('[wearables] upsert response row: $dbRow');
          }

          if (dbRow != null) {
            final newDevice = {
              'dbId': dbRow['id']?.toString(),
              'deviceId': dbId,
              'deviceName': deviceName,
              'deviceType': deviceType,
              'connected': true,
              'battery': 100,
              'lastSync': AppStrings.justNow.tr(),
            };

            if (kDebugMode) {
              debugPrint('[wearables] device added to view model: $newDevice');
            }

            await viewModel.addDevice(newDevice);
            if (context.mounted) {
              NotificationService.show(
                context,
                AppStrings.deviceConnected.tr(),
              );
            }
          } else {
            if (kDebugMode) {
              debugPrint('[wearables] upsert returned null for device: $dbId');
            }
          }
        },
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Error connecting device: $e');
      if (context.mounted) {
        NotificationService.showError(
          context,
          AppStrings.connectionFailed.tr(),
        );
      }
    } finally {
      viewModel.setLoading(false);
    }
  }

  Future<void> handleDeleteDevice(int index) async {
    final ok = await viewModel.deleteDevice(index);
    if (ok) {
      if (context.mounted) {
        NotificationService.show(context, AppStrings.deviceRemoved.tr());
      }
    } else {
      if (context.mounted) {
        NotificationService.showError(context, AppStrings.removeFailed.tr());
      }
    }
  }
}
