import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WearableCard extends StatelessWidget {
  final String deviceName;
  final String deviceType;
  final bool connected;
  final int? battery;
  final String lastSync;
  final IconData deviceIcon;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const WearableCard({
    super.key,
    required this.deviceName,
    required this.deviceType,
    required this.connected,
    required this.battery,
    required this.lastSync,
    this.deviceIcon = Icons.watch,
    this.iconBackground = const Color(0xFFE6F5EC),
    this.iconColor = const Color(0xFF1FAE66),
    this.onDelete,
    this.onTap,
  });

  String _resolveDeviceAsset() {
    final normalizedType = deviceType.toLowerCase();
    final normalizedName = deviceName.toLowerCase();
    final hints = '$normalizedType $normalizedName';

    if (hints.contains('ring')) {
      return AppImages.ring;
    }

    if (hints.contains('phone') ||
        hints.contains('iphone') ||
        hints.contains('android') ||
        deviceIcon == Icons.smartphone) {
      return AppImages.phone;
    }

    return AppImages.watch;
  }

  @override
  Widget build(BuildContext context) {
    final hasBattery = battery != null && battery! >= 0 && battery! <= 100;
    final batteryText = hasBattery
      ? '${battery!}%'
      : AppStrings.unknown.tr();
    final batteryColor = hasBattery
      ? AppColors.wearableGreen
      : AppColors.textSecondary;
    final batteryBg = hasBattery
      ? const Color(0xFFEAF7F1)
      : const Color(0xFFF2F4F7);

    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: const Color(0xffE2E8F0).withValues(alpha: 0.6),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56.w,
                    height: 56.h,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _resolveDeviceAsset(),
                        width: 28.w,
                        height: 28.h,
                        colorFilter: ColorFilter.mode(
                          iconColor,
                          BlendMode.srcIn,
                        ),
                      ),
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
                            fontSize: 16.5,
                            color: Color(0xFF2A2A2A),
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
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: connected
                                      ? const Color(0xFFCFF3E3)
                                      : const Color(0xFFFDE2E2),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 10,
                                      color: connected
                                          ? const Color(0xFF22B573)
                                          : AppColors.wearableDanger,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      connected
                                          ? AppStrings.connected.tr()
                                          : AppStrings.disconnected.tr(),
                                      style: TextStyle(
                                        color: connected
                                            ? const Color(0xFF0A8A59)
                                            : AppColors.wearableDanger,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11.5.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: batteryBg,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppImages.battery,
                                      width: 16.w,
                                      height: 16.h,
                                      colorFilter: ColorFilter.mode(
                                        batteryColor,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      batteryText,
                                      style: TextStyle(
                                        color: batteryColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 0.0),
                          child: Divider(height: 1, color: Color(0xFFE1E6EC)),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.wifi,
                                size: 16,
                                color: AppColors.wearableWifiGray,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${AppStrings.lastSync.tr()}: ',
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
                      ],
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
                  icon: const Icon(
                    Icons.delete,
                    color: AppColors.wearableDanger,
                  ),
                  label: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      AppStrings.deleteDevice.tr(),
                      style: const TextStyle(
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
