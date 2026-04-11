import 'dart:async';

import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'wearables_ui.dart';
import 'package:afiawellness/features/dashboard/view/wearables/viewmodel/wearables_search_viewmodel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WearableDeviceTemplate {
  final String titleKey;
  final String subtitleKey;
  final String deviceName;
  final String deviceType;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const WearableDeviceTemplate({
    required this.titleKey,
    required this.subtitleKey,
    required this.deviceName,
    required this.deviceType,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  Map<String, dynamic> toConnectedMap() {
    return {
      'deviceName': deviceName,
      'deviceType': deviceType,
      'connected': true,
      'battery': 100,
      'lastSync': AppStrings.justNow.tr(),
      'icon': icon,
      'iconBg': iconBg,
      'iconColor': iconColor,
    };
  }
}

Future<WearableDeviceTemplate?> showAddWearableDeviceDialog(
  BuildContext context,
) {
  return showDialog<WearableDeviceTemplate>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(WearablesUi.dialogBarrierOpacity),
    builder: (_) => const _AddWearableDeviceDialog(),
  );
}

Future<bool?> showWearablesConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: AppColors.black.withOpacity(WearablesUi.dialogBarrierOpacity),
    builder: (_) => const _WearablesConsentDialog(),
  );
}

class _WearablesConsentDialog extends StatelessWidget {
  const _WearablesConsentDialog();

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.of(context).size.height * 0.6;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: SizedBox(
        height: maxDialogHeight,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.wearableDialogBg,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28.r),
            child: Column(
              children: [
                const _WearablesConsentHeader(),
                const Expanded(child: _WearablesConsentContent()),
                // const SizedBox(height: 14),
                // const _ConsentExplicitBlock(),
                // const SizedBox(height: 14),
                _WearablesConsentActions(
                  onCancel: () => Navigator.pop(context, false),
                  onAgree: () => Navigator.pop(context, true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WearablesConsentHeader extends StatelessWidget {
  const _WearablesConsentHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 10, 14),
      color: AppColors.wearableDialogBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ShieldIcon(),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              AppStrings.wearablesConsentTitle.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20.sp,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: AppColors.wearableTitle,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _WearablesConsentContent extends StatelessWidget {
  const _WearablesConsentContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: const _ConsentBody(),
      ),
    );
  }
}

// class _ConsentExplicitBlock extends StatelessWidget {
//   const _ConsentExplicitBlock();

//   @override
//   Widget build(BuildContext context) {
// return Padding(
//   padding: const EdgeInsets.symmetric(horizontal: 18.0),
//   child: Container(
//     padding: const EdgeInsets.only(
//       left: 18,
//       right: 18,
//       top: 18,
//       bottom: 18,
//     ),
//     decoration: BoxDecoration(
//       color: AppColors.wearableHighlightBg,
//       borderRadius: BorderRadius.circular(18.r),
//       border: Border.all(
//         color: AppColors.wearableHighlightBorder,
//         width: 1.0,
//       ),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           AppStrings.wearablesConsentExplicitTitle.tr(),
//           style: TextStyle(
//             fontWeight: FontWeight.w800,
//             color: AppColors.wearableTitle,
//             fontSize: 15.sp,
//           ),
//         ),
//         const SizedBox(height: 10),
//         Text(
//           AppStrings.wearablesConsentExplicitPara.tr(),
//           style: TextStyle(
//             color: AppColors.wearableParaDark,
//             fontSize: 14.sp,
//             height: 1.35,
//           ),
//         ),
//       ],
//     ),
//   ),
//     );
//   }
// }

class _WearablesConsentActions extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onAgree;

  const _WearablesConsentActions({
    required this.onCancel,
    required this.onAgree,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: const BoxDecoration(
        color: WearablesUi.actionsBg,
        border: Border(
          top: BorderSide(color: WearablesUi.actionsTopBorder, width: 1.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
              left: 18,
              right: 18,
              top: 18,
              bottom: 18,
            ),
            decoration: BoxDecoration(
              color: AppColors.wearableHighlightBg,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: AppColors.wearableHighlightBorder,
                width: 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.wearablesConsentExplicitTitle.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.wearableTitle,
                    fontSize: 15.sp,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.wearablesConsentExplicitPara.tr(),
                  style: TextStyle(
                    color: AppColors.wearableParaDark,
                    fontSize: 14.sp,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: _OutlinedPillButton(
                  text: AppStrings.cancel.tr(),
                  onPressed: onCancel,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _GradientPillButton(
                  text: AppStrings.agree.tr(),
                  onPressed: onAgree,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  const _ShieldIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54.w,
      height: 54.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: AppColors.wearableButtonGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 10),
            spreadRadius: -10,
          ),
        ],
      ),
      child: const Icon(
        Icons.shield_outlined,
        color: AppColors.white,
        size: 28,
      ),
    );
  }
}

class _ConsentBody extends StatelessWidget {
  const _ConsentBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(AppStrings.wearablesConsentScopes.tr()),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentScope.tr()),
        const SizedBox(height: 14),

        _sectionTitle(AppStrings.wearablesConsentControllerTitle.tr()),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentControllerPara.tr()),
        const SizedBox(height: 8),
        _bullet(AppStrings.wearablesConsentControllerBullet1.tr()),
        _bullet(AppStrings.wearablesConsentControllerBullet2.tr()),
        const SizedBox(height: 14),

        _sectionTitle(AppStrings.wearablesConsentCrossBorderTitle.tr()),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentCrossBorderPara.tr()),
        const SizedBox(height: 8),
        _bullet(AppStrings.wearablesConsentCrossBorderBullet1.tr()),
        _bullet(AppStrings.wearablesConsentCrossBorderBullet2.tr()),
        _bullet(AppStrings.wearablesConsentCrossBorderBullet3.tr()),
        const SizedBox(height: 14),

        _sectionTitle(AppStrings.wearablesConsentProcessorTitle.tr()),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentProcessorPara.tr()),
        const SizedBox(height: 8),
        _bullet(AppStrings.wearablesConsentProcessorBullet1.tr()),
        _bullet(AppStrings.wearablesConsentProcessorBullet2.tr()),
        _bullet(AppStrings.wearablesConsentProcessorBullet3.tr()),
        const SizedBox(height: 14),

        _sectionTitle(
          AppStrings.wearablesConsentProcessingWithinAfiaTitle.tr(),
        ),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentProcessingWithinAfiaPara.tr()),
        const SizedBox(height: 14),

        _sectionTitle(AppStrings.wearablesConsentLegalBasisTitle.tr()),
        const SizedBox(height: 8),
        _para(AppStrings.wearablesConsentLegalBasisPara.tr()),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(
              Icons.circle,
              size: 7,
              color: AppColors.wearableBtnGradientStart,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.45,
                color: WearablesUi.bulletText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 18.sp,
        color: AppColors.wearableDarkTitle,
      ),
    );
  }

  Widget _para(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14.sp,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _OutlinedPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _OutlinedPillButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: WearablesUi.outlinedBorder, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: WearablesUi.darkTitle.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: WearablesUi.darkTitle,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _GradientPillButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          gradient: WearablesUi.agreeBtnGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 18,
              offset: const Offset(0, 12),
              spreadRadius: -10,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _AddWearableDeviceDialog extends StatelessWidget {
  const _AddWearableDeviceDialog();

  static final List<WearableDeviceTemplate> _options = [
    WearableDeviceTemplate(
      titleKey: AppStrings.smartWatch,
      subtitleKey: AppStrings.smartWatchSubtitle,
      deviceName: 'Apple Watch',
      deviceType: 'Watch',
      icon: Icons.watch,
      iconBg: const Color(0xFFE8F8EF),
      iconColor: const Color(0xFF1FAE66),
    ),
    const WearableDeviceTemplate(
      titleKey: AppStrings.smartRing,
      subtitleKey: AppStrings.smartRingSubtitle,
      deviceName: 'Oura Ring',
      deviceType: 'Ring',
      icon: Icons.circle_outlined,
      iconBg: Color(0xFFF3EAF9),
      iconColor: Color(0xFF9B2FFF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    AppStrings.addDevice.tr(),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close,
                    color: Color(0xFF6B7280),
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ..._options.map(
              (option) => _DeviceOptionTile(
                option: option,
                onTap: () => Navigator.pop(context, option),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceOptionTile extends StatelessWidget {
  final WearableDeviceTemplate option;
  final VoidCallback onTap;

  const _DeviceOptionTile({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: option.iconBg,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(
                child: option.deviceType.toLowerCase() == 'watch'
                    ? SvgPicture.asset(
                        AppImages.watch,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: ColorFilter.mode(
                          option.iconColor,
                          BlendMode.srcIn,
                        ),
                      )
                    : option.deviceType.toLowerCase() == 'ring'
                    ? SvgPicture.asset(
                        AppImages.ring,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: ColorFilter.mode(
                          option.iconColor,
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(option.icon, color: option.iconColor, size: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.titleKey.tr(),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.subtitleKey.tr(),
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF), size: 22),
          ],
        ),
      ),
    );
  }
}

Future<void> showWearablesSearchingDialog(
  BuildContext context, {
  String? deviceName,
  String? selectedDeviceType,
  required Future<void> Function(Map<String, dynamic>? selectedDevice)
  onSimulateConnected,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (_) => ChangeNotifierProvider<WearablesSearchProvider>(
      create: (_) => WearablesSearchProvider(),
      child: _SearchingDialog(
        deviceName: deviceName,
        selectedDeviceType: selectedDeviceType,
        onSimulateConnected: onSimulateConnected,
      ),
    ),
  );
}

class _SearchingDialog extends StatefulWidget {
  final String? deviceName;
  final String? selectedDeviceType;
  final Future<void> Function(Map<String, dynamic>? selectedDevice)
  onSimulateConnected;
  const _SearchingDialog({
    this.deviceName,
    this.selectedDeviceType,
    required this.onSimulateConnected,
  });

  @override
  State<_SearchingDialog> createState() => _SearchingDialogState();
}

class _SearchingDialogState extends State<_SearchingDialog> {
  final ScrollController _devicesScrollController = ScrollController();

  String _deviceLabelForError() {
    final selectedType = widget.selectedDeviceType?.toLowerCase().trim();
    if (selectedType == 'ring') {
      return AppStrings.smartRing.tr();
    }
    if (selectedType == 'watch') {
      return AppStrings.smartWatch.tr();
    }
    return AppStrings.devices.tr();
  }

  String _friendlyScanError(String rawError) {
    final message = rawError.trim();
    const knownKeys = <String>{
      AppStrings.bluetoothPermissionsRequired,
      AppStrings.bluetoothNotSupported,
      AppStrings.bluetoothLocationServicesRequired,
      AppStrings.bluetoothScanFailed,
      AppStrings.makeSureBluetoothEnabled,
    };

    if (knownKeys.contains(message)) {
      if (message == AppStrings.makeSureBluetoothEnabled) {
        return AppStrings.makeSureBluetoothEnabled.tr(
          namedArgs: {'device': _deviceLabelForError()},
        );
      }
      return message.tr();
    }

    final lower = message.toLowerCase();
    if (lower.contains('location services are required') ||
        lower.contains('location service') ||
        lower.contains('startscan')) {
      return AppStrings.bluetoothLocationServicesRequired.tr();
    }

    if (lower.contains('permission')) {
      return AppStrings.bluetoothPermissionsRequired.tr();
    }

    if (lower.contains('not supported')) {
      return AppStrings.bluetoothNotSupported.tr();
    }

    if (lower.contains('bluetooth') &&
        (lower.contains('off') || lower.contains('disabled'))) {
      return AppStrings.makeSureBluetoothEnabled.tr(
        namedArgs: {'device': _deviceLabelForError()},
      );
    }

    return AppStrings.bluetoothScanFailed.tr();
  }

  bool _shouldShowScanError(String? rawError) {
    if (rawError == null) {
      return false;
    }

    return rawError.trim() != AppStrings.bluetoothScanFailed;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<WearablesSearchProvider>().startScan(
          deviceName: widget.deviceName,
          selectedDeviceType: widget.selectedDeviceType,
        ),
      );
    });
  }

  @override
  void dispose() {
    _devicesScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WearablesSearchProvider>(
      builder: (context, model, _) {
        final selectedDevice = model.getSelectedDevice(
          deviceName: widget.deviceName,
          selectedDeviceType: widget.selectedDeviceType,
        );
        final displayDeviceName = selectedDevice?.name;
        final devices = model.getDevices(
          deviceName: widget.deviceName,
          selectedDeviceType: widget.selectedDeviceType,
        );
        final useScrollableDeviceList = devices.length > 3;
        final isRingTemplate =
            widget.selectedDeviceType?.toLowerCase() == 'ring';
        final maxDialogHeight = MediaQuery.of(context).size.height * 0.72;
        final deviceListMaxHeight = (MediaQuery.of(context).size.height * 0.2)
            .clamp(130.0, 180.0);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 32,
          ),
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxDialogHeight),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.wearableSearchingBg,
                borderRadius: BorderRadius.circular(28.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                        decoration: BoxDecoration(
                          color: AppColors.wearableHighlightBg,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 66.w,
                              height: 66.h,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(18.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.black.withOpacity(0.10),
                                    blurRadius: 18,
                                    offset: const Offset(0, 12),
                                    spreadRadius: -12,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  isRingTemplate
                                      ? AppImages.ring
                                      : AppImages.watch,
                                  width: 30.w,
                                  height: 30.h,
                                  colorFilter: ColorFilter.mode(
                                    isRingTemplate
                                        ? const Color(0xFF9B2FFF)
                                        : AppColors.wearableBtnGradientStart,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.searchingForDevices.tr(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              displayDeviceName == null
                                  ? AppStrings.noNearbyDevices.tr()
                                  : AppStrings.makeSureBluetoothEnabled.tr(
                                      namedArgs: {'device': displayDeviceName},
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (model.isScanning)
                              const CircularProgressIndicator(),
                            if (!model.isScanning) ...[
                              const Icon(
                                Icons.bluetooth_searching,
                                color: Color(0xFF5B6470),
                                size: 28,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  AppStrings.pairedWithBluetooth.tr(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF475467),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (!model.isScanning &&
                                devices.isEmpty &&
                                _shouldShowScanError(model.error))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ),
                                child: Text(
                                  _friendlyScanError(model.error!),
                                  style: const TextStyle(
                                    color: Color(0xFFB42318),
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              )
                            else if (devices.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.noNearbyDevices.tr(),
                                        style: const TextStyle(
                                          color: Color(0xFF667085),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        "Tip: Make sure your watch is paired with its official app (like Samsung Wearable or Xiaomi Zepp) and its screen is ON.",
                                        style: TextStyle(
                                          color: Color(0xFF667085),
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                              )
                            else
                              (useScrollableDeviceList
                                  ? SizedBox(
                                      height: deviceListMaxHeight,
                                      child: Scrollbar(
                                        controller: _devicesScrollController,
                                        thumbVisibility: true,
                                        child: ListView.builder(
                                          controller: _devicesScrollController,
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20.0,
                                          ),
                                          itemCount: devices.length,
                                          itemBuilder: (context, index) {
                                            final device = devices[index];
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 4.0,
                                                  ),
                                              child: InkWell(
                                                onTap: () {
                                                  model.selectDevice(device.id);
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        model.selectedDeviceId ==
                                                            device.id
                                                        ? const Color(
                                                            0xFFE8F8EF,
                                                          )
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12.r,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          model.selectedDeviceId ==
                                                              device.id
                                                          ? const Color(
                                                              0xFF20C182,
                                                            )
                                                          : const Color(
                                                              0xFFD0D5DD,
                                                            ),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.bluetooth,
                                                        color:
                                                            model.selectedDeviceId ==
                                                                device.id
                                                            ? const Color(
                                                                0xFF158F63,
                                                              )
                                                            : const Color(
                                                                0xFF344054,
                                                              ),
                                                        size: 16,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          device.hasMeasuredSignal
                                                              ? '${device.name} (RSSI ${device.rssi})'
                                                              : device.name,
                                                          style:
                                                              const TextStyle(
                                                                color: Color(
                                                                  0xFF344054,
                                                                ),
                                                                fontSize: 13,
                                                              ),
                                                        ),
                                                      ),
                                                      if (model
                                                              .selectedDeviceId ==
                                                          device.id)
                                                        const Icon(
                                                          Icons.check_circle,
                                                          color: Color(
                                                            0xFF20C182,
                                                          ),
                                                          size: 18,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20.0,
                                      ),
                                      itemCount: devices.length,
                                      itemBuilder: (context, index) {
                                        final device = devices[index];
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4.0,
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              model.selectDevice(device.id);
                                            },
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    model.selectedDeviceId ==
                                                        device.id
                                                    ? const Color(0xFFE8F8EF)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                border: Border.all(
                                                  color:
                                                      model.selectedDeviceId ==
                                                          device.id
                                                      ? const Color(0xFF20C182)
                                                      : const Color(0xFFD0D5DD),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.bluetooth,
                                                    color:
                                                        model.selectedDeviceId ==
                                                            device.id
                                                        ? const Color(
                                                            0xFF158F63,
                                                          )
                                                        : const Color(
                                                            0xFF344054,
                                                          ),
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      device.hasMeasuredSignal
                                                          ? '${device.name} (RSSI ${device.rssi})'
                                                          : device.name,
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xFF344054,
                                                        ),
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                  if (model.selectedDeviceId ==
                                                      device.id)
                                                    const Icon(
                                                      Icons.check_circle,
                                                      color: Color(0xFF20C182),
                                                      size: 18,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed: model.isScanning
                                        ? null
                                        : () => model.startScan(
                                            deviceName: widget.deviceName,
                                            selectedDeviceType:
                                                widget.selectedDeviceType,
                                          ),
                                    child: Text(
                                      model.isScanning
                                          ? AppStrings.scanning.tr()
                                          : AppStrings.scanAgain.tr(),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF20C182), Color(0xFF2A79FF)],
                        ),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                        ),
                        onPressed:
                            (model.isConnecting || selectedDevice == null)
                            ? null
                            : () async {
                                final chosenDevice = selectedDevice;
                                final navigator = Navigator.of(context);
                                model.setConnecting(true);

                                try {
                                  var connectedPayload = await model
                                      .connectDevice(chosenDevice.id)
                                      .timeout(
                                        const Duration(seconds: 10),
                                        onTimeout: () => null,
                                      );

                                  // Fallback: if GATT timed out but device was
                                  // visibly scanned, use its scan data.
                                  if (connectedPayload == null &&
                                      chosenDevice.hasMeasuredSignal &&
                                      chosenDevice.rssi > -100) {
                                    if (kDebugMode) {
                                      debugPrint(
                                        '[wearables] connect timed out for '
                                        '${chosenDevice.name} — using scan fallback',
                                      );
                                    }
                                    connectedPayload = <String, dynamic>{
                                      'id': chosenDevice.id,
                                      'name': chosenDevice.name,
                                      'rssi': chosenDevice.rssi,
                                      'battery': null,
                                      'connected': true,
                                    };
                                  }

                                  if (connectedPayload == null) {
                                    return;
                                  }

                                  if (mounted) {
                                    navigator.pop();
                                  }

                                  final connectedName =
                                      connectedPayload['name']?.toString() ??
                                      chosenDevice.name;
                                  final isWatch = connectedName
                                      .toLowerCase()
                                      .contains('watch');
                                  if (kDebugMode) {
                                    debugPrint(
                                      'Connect button pressed:\n'
                                      '  selectedDevice.id=${connectedPayload['id']}\n'
                                      '  selectedDevice.name=$connectedName\n'
                                      '  selectedDevice.rssi=${connectedPayload['rssi'] ?? chosenDevice.rssi}\n'
                                      '  isWatch=$isWatch',
                                    );
                                  }

                                  await widget.onSimulateConnected({
                                    ...connectedPayload,
                                    'isWatch': isWatch,
                                  });
                                } catch (e, st) {
                                  debugPrint(
                                    'Wearable connect simulation failed: $e',
                                  );
                                  debugPrintStack(stackTrace: st);
                                } finally {
                                  model.setConnecting(false);
                                }
                              },
                        child: model.isConnecting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                selectedDevice == null
                                    ? AppStrings.selectPairedDevice.tr()
                                    : AppStrings.simulateConnection.tr(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF2F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        AppStrings.cancel.tr(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
