import 'dart:async';

import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'wearables_ui.dart';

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
            borderRadius: BorderRadius.circular(28),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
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
              style: const TextStyle(
                fontSize: 20,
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
//       borderRadius: BorderRadius.circular(18),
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
//             fontSize: 15,
//           ),
//         ),
//         const SizedBox(height: 10),
//         Text(
//           AppStrings.wearablesConsentExplicitPara.tr(),
//           style: TextStyle(
//             color: AppColors.wearableParaDark,
//             fontSize: 14,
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
              borderRadius: BorderRadius.circular(18),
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
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.wearablesConsentExplicitPara.tr(),
                  style: TextStyle(
                    color: AppColors.wearableParaDark,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14),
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
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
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
              style: const TextStyle(
                fontSize: 14,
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
        fontSize: 18,
        color: AppColors.wearableDarkTitle,
      ),
    );
  }

  Widget _para(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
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
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            text,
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
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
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
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            text,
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
      deviceName: 'Apple Watch Series 8',
      deviceType: 'Series 8',
      icon: Icons.watch,
      iconBg: const Color(0xFFE8F8EF),
      iconColor: const Color(0xFF1FAE66),
    ),
    const WearableDeviceTemplate(
      titleKey: AppStrings.smartphone,
      subtitleKey: AppStrings.smartphoneSubtitle,
      deviceName: 'iPhone 14 Pro',
      deviceType: 'iPhone 14 Pro',
      icon: Icons.smartphone,
      iconBg: Color(0xFFEAF0F5),
      iconColor: Color(0xFF2D9CDB),
    ),
    const WearableDeviceTemplate(
      titleKey: AppStrings.fitnessTracker,
      subtitleKey: AppStrings.fitnessTrackerSubtitle,
      deviceName: 'Fitness Tracker',
      deviceType: 'Tracker',
      icon: Icons.sports_gymnastics,
      iconBg: Color(0xFFF3EAF9),
      iconColor: Color(0xFF9B2FFF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
                    style: const TextStyle(
                      fontSize: 18,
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: option.iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: option.icon == Icons.watch
                    ? SvgPicture.asset(
                        AppImages.watch,
                        width: 24,
                        height: 24,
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
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.subtitleKey.tr(),
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 13,
                    ),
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
  required Future<void> Function(Map<String, dynamic>? selectedDevice)
  onSimulateConnected,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (_) => _SearchingDialog(
      deviceName: deviceName,
      onSimulateConnected: onSimulateConnected,
    ),
  );
}

class _ScannedBluetoothDevice {
  final String id;
  final String name;
  final int rssi;

  const _ScannedBluetoothDevice({
    required this.id,
    required this.name,
    required this.rssi,
  });
}

class _SearchingDialog extends StatefulWidget {
  final String? deviceName;
  final Future<void> Function(Map<String, dynamic>? selectedDevice)
  onSimulateConnected;
  const _SearchingDialog({this.deviceName, required this.onSimulateConnected});

  @override
  State<_SearchingDialog> createState() => _SearchingDialogState();
}

class _SearchingDialogState extends State<_SearchingDialog> {
  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  String? _selectedDeviceId;
  final Map<String, _ScannedBluetoothDevice> _deviceMap =
      <String, _ScannedBluetoothDevice>{};

  List<_ScannedBluetoothDevice> get _devices {
    final filterKey = (widget.deviceName ?? '').toLowerCase();
    final templateName = (widget.deviceName ?? '').toLowerCase();

    final values = _deviceMap.values.where((device) {
      final name = device.name.toLowerCase();

      // Do not show the template placeholder name in the scan results.
      if (name == templateName) {
        return false;
      }

      if (filterKey.contains('watch')) {
        return name.contains('watch') ||
            name.contains('apple watch') ||
            name.contains('galaxy watch');
      }

      if (filterKey.contains('phone') || filterKey.contains('smartphone')) {
        return name.contains('phone') ||
            name.contains('pixel') ||
            name.contains('iphone');
      }

      if (filterKey.contains('fitness') || filterKey.contains('tracker')) {
        return name.contains('fitness') ||
            name.contains('tracker') ||
            name.contains('band');
      }

      return true;
    }).toList()..sort((a, b) => b.rssi.compareTo(a.rssi));

    return values;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_startScan());
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    unawaited(FlutterBluePlus.stopScan());
    super.dispose();
  }

  Future<void> _startScan() async {
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    setState(() {
      _isScanning = true;
      _error = null;
      _selectedDeviceId = null;
      _deviceMap.clear();
    });

    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        try {
          await FlutterBluePlus.turnOn();
        } catch (_) {}
      }

      try {
        final connectedDevices = FlutterBluePlus.connectedDevices;
        for (final d in connectedDevices) {
          try {
            final id = d.remoteId.str;
            final platformName = d.platformName.trim();
            final name = platformName.isNotEmpty
                ? platformName
                : 'Connected Device ($id)';
            if (!_deviceMap.containsKey(id)) {
              _deviceMap[id] = _ScannedBluetoothDevice(
                id: id,
                name: name,
                rssi: 0,
              );
            }
          } catch (_) {}
        }
      } catch (_) {}

      try {
        final dynamic raw = await _bluetoothChannel.invokeMethod(
          'getBondedDevices',
        );
        if (raw is List) {
          for (final item in raw) {
            if (item is! Map) continue;
            final id = item['id']?.toString();
            if (id == null || id.trim().isEmpty) continue;
            final name = item['name']?.toString().trim();
            if (!_deviceMap.containsKey(id)) {
              _deviceMap[id] = _ScannedBluetoothDevice(
                id: id,
                name: (name == null || name.isEmpty)
                    ? 'Paired Device ($id)'
                    : name,
                rssi: 0,
              );
            }
          }
        }
      } catch (_) {}

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        if (!mounted) return;
        setState(() {
          for (final result in results) {
            final id = result.device.remoteId.str;
            final platformName = result.device.platformName.trim();
            final deviceName = result.device.name.trim();
            final advName = result.advertisementData.advName.trim();
            final localName = result.advertisementData.localName.trim();

            final displayName = platformName.isNotEmpty
                ? platformName
                : deviceName.isNotEmpty
                ? deviceName
                : advName.isNotEmpty
                ? advName
                : localName.isNotEmpty
                ? localName
                : 'Unknown Device ($id)';

            if (kDebugMode) {
              debugPrint(
                'BLE scan result: id=$id; platformName=$platformName; deviceName=$deviceName; advName=$advName; localName=$localName; rssi=${result.rssi}',
              );
            }

            _deviceMap[id] = _ScannedBluetoothDevice(
              id: id,
              name: displayName,
              rssi: result.rssi,
            );
          }
        });
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
        androidUsesFineLocation: true,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _ScannedBluetoothDevice? selectedDevice;
    if (_selectedDeviceId != null) {
      for (final d in _devices) {
        if (d.id == _selectedDeviceId) {
          selectedDevice = d;
          break;
        }
      }
    }
    final displayDeviceName = selectedDevice?.name;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.wearableSearchingBg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
              decoration: BoxDecoration(
                color: AppColors.wearableHighlightBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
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
                        AppImages.watch,
                        width: 30,
                        height: 30,
                        colorFilter: const ColorFilter.mode(
                          AppColors.wearableBtnGradientStart,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.deviceName != null
                        ? '${AppStrings.searchingForDevices.tr()} (${widget.deviceName})'
                        : AppStrings.searchingForDevices.tr(),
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
                  if (_isScanning) const CircularProgressIndicator(),
                  if (!_isScanning) ...[
                    const Icon(
                      Icons.bluetooth_searching,
                      color: Color(0xFF5B6470),
                      size: 28,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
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
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFB42318),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    )
                  else if (_devices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppStrings.noNearbyDevices.tr(),
                          style: const TextStyle(
                            color: Color(0xFF667085),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 200,
                      child: Scrollbar(
                        thumbVisibility: true,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          itemCount: _devices.length,
                          itemBuilder: (context, index) {
                            final device = _devices[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedDeviceId = device.id;
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _selectedDeviceId == device.id
                                        ? const Color(0xFFE8F8EF)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _selectedDeviceId == device.id
                                          ? const Color(0xFF20C182)
                                          : const Color(0xFFD0D5DD),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.bluetooth,
                                        color: _selectedDeviceId == device.id
                                            ? const Color(0xFF158F63)
                                            : const Color(0xFF344054),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${device.name} (RSSI ${device.rssi})',
                                          style: const TextStyle(
                                            color: Color(0xFF344054),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      if (_selectedDeviceId == device.id)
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
                        ),
                      ),
                    ),

                  TextButton(
                    onPressed: _isScanning ? null : _startScan,
                    child: Text(
                      _isScanning
                          ? AppStrings.scanning.tr()
                          : AppStrings.scanAgain.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF20C182), Color(0xFF2A79FF)],
                  ),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: (_isConnecting || selectedDevice == null)
                      ? null
                      : () async {
                          final chosenDevice = selectedDevice;
                          if (chosenDevice == null) return;
                          final navigator = Navigator.of(context);
                          setState(() {
                            _isConnecting = true;
                          });

                          try {
                            await Future<void>.delayed(
                              const Duration(milliseconds: 1500),
                            );

                            if (mounted) {
                              navigator.pop();
                            }

                            final isWatch = chosenDevice.name
                                .toLowerCase()
                                .contains('watch');
                            debugPrint(
                              'Connect button pressed:\n'
                              '  selectedDevice.id=${chosenDevice.id}\n'
                              '  selectedDevice.name=${chosenDevice.name}\n'
                              '  selectedDevice.rssi=${chosenDevice.rssi}\n'
                              '  isWatch=$isWatch',
                            );

                            await Future<void>.delayed(
                              const Duration(milliseconds: 10),
                            );

                            await widget.onSimulateConnected({
                              'id': chosenDevice.id,
                              'name': chosenDevice.name,
                              'rssi': chosenDevice.rssi,
                              'isWatch': isWatch,
                            });
                          } catch (_) {}
                        },
                  child: _isConnecting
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
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF2F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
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
    );
  }
}
