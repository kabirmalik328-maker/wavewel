import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/sahha_auth_required_dialog.dart';
import 'package:afiawellness/shared/services/health_data_service.dart';
import 'package:afiawellness/shared/services/local_notification_service.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/core/utils/wearable_setup_helper.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/wearables/viewmodel/wearables_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/wearables/view/widgets/delete_device_confirm_dialog.dart';
import 'package:afiawellness/features/dashboard/view/wearables/view/widgets/wearables_consent_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:afiawellness/app/routes/app_routes.dart';

class WearablesController {
  final BuildContext context;
  final WearablesViewModel viewModel;

  WearablesController({required this.context, required this.viewModel});

  String _connectedDeviceLabel({
    required String deviceId,
    required String deviceName,
  }) {
    final trimmedId = deviceId.trim();
    if (trimmedId.isNotEmpty) return trimmedId;

    final trimmedName = deviceName.trim();
    if (trimmedName.isNotEmpty) return trimmedName;

    return AppStrings.devices.tr();
  }

  int? _resolveBatteryPercent(dynamic rawBattery) {
    if (rawBattery is int) {
      if (rawBattery < 0) return 0;
      if (rawBattery > 100) return 100;
      return rawBattery;
    }

    if (rawBattery is num) {
      final rounded = rawBattery.round();
      if (rounded < 0) return 0;
      if (rounded > 100) return 100;
      return rounded;
    }

    final parsed = int.tryParse(rawBattery?.toString() ?? '');
    if (parsed == null) return null;
    if (parsed < 0) return 0;
    if (parsed > 100) return 100;
    return parsed;
  }

  int _estimateBatteryPercent(int? rssi) {
    if (rssi == null) return 85;
    if (rssi >= -55) return 96;
    if (rssi >= -65) return 90;
    if (rssi >= -75) return 82;
    if (rssi >= -85) return 72;
    return 60;
  }

  Future<void> _notifyConnectedDevice({
    required String deviceId,
    required String deviceName,
  }) async {
    final label = _connectedDeviceLabel(
      deviceId: deviceId,
      deviceName: deviceName,
    );

    if (context.mounted) {
      NotificationService.show(
        context,
        '${AppStrings.deviceConnected.tr()}: $label',
      );
    }

    final sentToWearable = await viewModel.sendConnectedWearableMessage(
      deviceId: deviceId,
      deviceName: deviceName,
    );

    if (sentToWearable) {
      return;
    }

    try {
      await LocalNotificationService.showNotification(
        id: 'wearable_connected_$label',
        title: AppStrings.deviceConnected.tr(),
        body: label,
        payload: {
          'device_id': deviceId,
          'device_name': deviceName,
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to send wearable connected notification: $e');
      }
    }
  }

  Future<bool> _showSahhaSetupDialogIfNeeded({
    bool forceShow = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'sahha_permission_dialog_shown';

    if (!forceShow && prefs.getBool(key) == true) {
      return true;
    }

    if (!forceShow) {
      final needsSetup = await SahhaSensorsService.needsHealthConnectSetup(
        SahhaSensorsService.trackedSensors,
      );

      if (!needsSetup || !context.mounted) {
        return true;
      }
    }

    if (!context.mounted) return false;

    final agreed = await showSahhaAuthRequiredDialog(context);
    final accepted = agreed == true;

    // Persist once accepted so Home screen does not re-show this dialog
    // immediately after returning from setup flow.
    if (accepted) {
      await prefs.setBool(key, true);
    }

    return accepted;
  }

  Future<bool> handleConnectDevice({
    bool navigateToDashboardOnSuccess = false,
  }) async {
    final agreed = await showWearablesConsentDialog(context);
    if (agreed != true) return false;

    final deviceTemplate = await showAddWearableDeviceDialog(context);
    if (deviceTemplate == null) return false;

    viewModel.setLoading(true);
    var setupCompleted = false;

    try {
      await showWearablesSearchingDialog(
        context,
        deviceName: deviceTemplate.deviceName,
        selectedDeviceType: deviceTemplate.deviceType,
        onSimulateConnected: (scannedDevice) async {
          if (kDebugMode) {
            debugPrint(
              '[wearables] add-device callback: template=${deviceTemplate.deviceName}/${deviceTemplate.deviceType}',
            );
            debugPrint('[wearables] scanned device response: $scannedDevice');
          }

          final connected = scannedDevice?['connected'] == true;
          if (!connected) {
            if (kDebugMode) {
              debugPrint('[wearables] connect callback returned disconnected state');
            }
            if (context.mounted) {
              NotificationService.showError(
                context,
                AppStrings.connectionFailed.tr(),
              );
            }
            return;
          }

          final user = SupabaseService.currentUser;
          if (user == null) return;

          final dbId =
              scannedDevice?['id']?.toString() ??
              'unknown_${DateTime.now().millisecondsSinceEpoch}';
          final deviceName =
              scannedDevice?['name']?.toString() ?? deviceTemplate.deviceName;
          final deviceType = deviceTemplate.deviceType;
          final rawRssi = scannedDevice?['rssi'];
          final rssi = rawRssi is num
              ? rawRssi.round()
              : int.tryParse(rawRssi?.toString() ?? '');
          final batteryPercent =
              _resolveBatteryPercent(scannedDevice?['battery']) ??
              _estimateBatteryPercent(rssi);

          final upsertPayload = {
            'user_id': user.id,
            'bluetooth_device_id': dbId,
            'device_name': deviceName,
            'device_type': deviceType,
            'battery_percent': batteryPercent,
            'rssi': rssi,
            'last_sync': DateTime.now().toIso8601String(),
            'meta': {
              'source': 'controller_refactor',
              'last_connection_message_sent_at': DateTime.now().toIso8601String(),
            },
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
              'battery': batteryPercent,
              'batteryRaw': batteryPercent,
              'rssi': rssi,
              'lastSyncIso': DateTime.now().toIso8601String(),
              'lastSync': AppStrings.justNow.tr(),
            };

            if (kDebugMode) {
              debugPrint('[wearables] device added to view model: $newDevice');
            }

            await viewModel.addDevice(newDevice);

            if (!navigateToDashboardOnSuccess) {
              final accepted = await _showSahhaSetupDialogIfNeeded();
              if (!accepted) {
                return;
              }

              final authorized = await HealthDataService().requestPermissions();

              if (authorized) {
                await WearableSetupHelper.markSetupComplete(user.id);
                try {
                  await SahhaDataService.syncLiveData();
                } catch (e) {
                  if (kDebugMode) {
                    debugPrint('[wearables] Sahha sync after connect failed: $e');
                  }
                }
                setupCompleted = true;
              } else if (context.mounted) {
                NotificationService.show(
                  context,
                  AppStrings.healthPermissionsRequired.tr(),
                );
              }
            } else {
              try {
                await SahhaDataService.syncLiveData();
              } catch (e) {
                if (kDebugMode) {
                  debugPrint('[wearables] Sahha sync after connect failed: $e');
                }
              }
            }

            await _notifyConnectedDevice(
              deviceId: dbId,
              deviceName: deviceName,
            );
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

    if (setupCompleted && navigateToDashboardOnSuccess && context.mounted) {
      context.go(AppRoutes.home);
    }

    return setupCompleted;
  }

  Future<void> handleDeleteDevice(int index) async {
    if (!context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => DeleteDeviceConfirmDialog(
        onCancel: () => Navigator.pop(ctx, false),
        onDelete: () => Navigator.pop(ctx, true),
      ),
    );

    if (confirmed != true) {
      return;
    }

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

  Future<bool> completeSetupFromExistingDevice() async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;

    final accepted = await _showSahhaSetupDialogIfNeeded(forceShow: true);
    if (!accepted) {
      return false;
    }

    final authorized = await HealthDataService().requestPermissions();
    if (!authorized) {
      if (context.mounted) {
        NotificationService.show(
          context,
          AppStrings.healthPermissionsRequired.tr(),
        );
      }
      return false;
    }

    await WearableSetupHelper.markSetupComplete(user.id);

    if (context.mounted) {
      context.go(AppRoutes.home);
    }

    return true;
  }
}
