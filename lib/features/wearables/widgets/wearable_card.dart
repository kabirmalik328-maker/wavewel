import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';


class WearableCard extends StatelessWidget {
  final String deviceName;
  final String deviceType;
  final bool connected;
  final int battery;
  final String lastSync;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const WearableCard({
    super.key,
    required this.deviceName,
    required this.deviceType,
    required this.connected,
    required this.battery,
    required this.lastSync,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap ?? () {
        Navigator.of(context).pushNamed('/home');
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.wearableBorderLight, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.wearableLightGreenBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(Icons.watch, color: AppColors.wearableGreen, size: 32),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deviceName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          deviceType,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: connected ? AppColors.wearableGreen : AppColors.wearableDisconnectedBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          connected ? Icons.check : Icons.close,
                          size: 16,
                          color: connected ? AppColors.white : AppColors.wearableDanger,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          connected ? AppStrings.connected.tr() : 'Disconnected',
                          style: TextStyle(
                            color: connected ? AppColors.white : AppColors.wearableDanger,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.wearableGreen, width: 1.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.battery_full, size: 16, color: AppColors.wearableGreen),
                        const SizedBox(width: 6),
                        Text(
                          '$battery%',
                          style: const TextStyle(
                            color: AppColors.wearableGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  const Icon(Icons.wifi, size: 16, color: AppColors.wearableWifiGray),
                  const SizedBox(width: 6),
                  Text(
                    'Last sync: ',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    lastSync,
                    style: const TextStyle(
                      color: AppColors.wearableDarkText,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (onDelete != null)
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.wearableDeleteBg,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, color: AppColors.wearableDanger),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'Delete Device',
                      style: TextStyle(
                        color: AppColors.wearableDanger,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.wearableDanger,
                    alignment: Alignment.center,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }
}
