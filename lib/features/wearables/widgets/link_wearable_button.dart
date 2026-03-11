import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearables_consent_dialog.dart';
import '../../../core/services/notification_service.dart';

class LinkWearableButton extends StatelessWidget {
  final void Function(Map<String, dynamic> device) onDeviceConnected;
  final void Function(bool isConnecting)? onConnecting;

  const LinkWearableButton({super.key, required this.onDeviceConnected, this.onConnecting});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 48,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.wearableButtonGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 10),
              spreadRadius: -6,
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          onPressed: () async {
            final agreed = await showWearablesConsentDialog(context);
            if (agreed == true && context.mounted) {
              final deviceTemplate = await showAddWearableDeviceDialog(context);
              if (deviceTemplate != null && context.mounted) {
                onConnecting?.call(true);
                await showWearablesSearchingDialog(
                  context,
                  deviceName: deviceTemplate.deviceName,
                  onSimulateConnected: (device) async {
                    final finalDevice = Map<String, dynamic>.from(device ?? {});
                    finalDevice['deviceName'] = finalDevice['name'] ?? deviceTemplate.deviceName;
                    if (finalDevice.containsKey('id')) {
                      finalDevice['deviceId'] = finalDevice['id'];
                    }
                    finalDevice['connected'] = true;
                    finalDevice['battery'] = 100;
                    finalDevice['deviceType'] = finalDevice['deviceId'] ?? deviceTemplate.deviceType;
                    finalDevice['lastSync'] = AppStrings.justNow.tr();
                    
                    onDeviceConnected(finalDevice);
                    NotificationService.show(context, AppStrings.deviceConnected.tr());
                    onConnecting?.call(false);
                  },
                );
                
                onConnecting?.call(false);
              }
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: AppColors.white),
              const SizedBox(width: 8),
              Text(
                AppStrings.linkNewWearable.tr(),
                style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}