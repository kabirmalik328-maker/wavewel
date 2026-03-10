import 'dart:async';

import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (_) => const _AddWearableDeviceDialog(),
  );
}

Future<bool?> showWearablesConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: AppColors.black.withOpacity(0.55),
    builder: (_) => const _WearablesConsentDialog(),
  );
}

class _WearablesConsentDialog extends StatelessWidget {
  const _WearablesConsentDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.wearableDialogBg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 10, 14),
                color: AppColors.wearableDialogBg,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShieldIcon(),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Wearable Devices\nIntegration and Data\nTransfer',
                        style: TextStyle(
                          fontSize: 20,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.wearableTitle,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context, false),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                color: AppColors.white,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: const _ConsentBody(),
                  ),
                ),
              ),

              Container(
                color: AppColors.white,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: _OutlinedPillButton(
                        text: AppStrings.cancel.tr(),
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _GradientPillButton(
                        text: AppStrings.agree.tr(),
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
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
        _sectionTitle('Scope of Consent'),
        const SizedBox(height: 8),
        _para(
          'I acknowledge and consent to linking my wearable devices to the Afia application and '
          'transferring the generated data for collection and processing within Afia services, '
          'in accordance with the Personal Data Protection Law (PDPL) and NDMO regulations.',
        ),
        const SizedBox(height: 14),

        _sectionTitle('Controller & Processor'),
        const SizedBox(height: 8),
        _bullet(
          'Afia acts as the Data Controller determining the purposes and means of processing.',
        ),
        _bullet(
          'Data transfer is conducted through a Data Processor acting solely on behalf of Afia.',
        ),
        const SizedBox(height: 14),

        _sectionTitle('Cross-Border Data Transfer'),
        const SizedBox(height: 8),
        _bullet('In compliance with PDPL and NDMO-approved controls.'),
        _bullet(
          'Limited strictly to the minimum necessary to deliver Afia services.',
        ),
        _bullet(
          'Without compromising data sovereignty or data subject rights.',
        ),
        const SizedBox(height: 14),

        _sectionTitle('Processor Restrictions'),
        const SizedBox(height: 8),
        _bullet(
          'Is not permitted to retain data beyond the legal purpose of transfer.',
        ),
        _bullet(
          'Must delete the data immediately after completing the required transfer.',
        ),
        _bullet(
          'Is prohibited from using, retaining, or sharing the data for any other purpose.',
        ),
        const SizedBox(height: 14),

        _sectionTitle('Legal Basis'),
        const SizedBox(height: 8),
        _para(
          'This consent constitutes explicit authorization under PDPL for data transfer and processing, '
          'without prejudice to the data subject\'s right to withdraw consent at any time.',
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.wearableHighlightBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.wearableHighlightBorder,
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explicit Consent:',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.wearableTitle,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'I agree to connect my wearable devices and transfer their data as described above.',
                style: TextStyle(
                  color: AppColors.wearableParaDark,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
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
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(
              Icons.circle,
              size: 6,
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
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ],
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
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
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
          gradient: const LinearGradient(
            colors: [Color(0xFF20C182), Color(0xFF2A79FF)],
          ),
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      backgroundColor: const Color(0xFFF2F3F5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.addDevice.tr(),
                    style: const TextStyle(
                      fontSize: 36 / 2,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2C2F33),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF1F3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD2D9E2), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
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
                    : Icon(option.icon, color: option.iconColor, size: 26),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.titleKey.tr(),
                    style: const TextStyle(
                      fontSize: 31 / 2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2E3238),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.subtitleKey.tr(),
                    style: const TextStyle(
                      color: Color(0xFF7C8593),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF97A1AE), size: 26),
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
  const _SearchingDialog({
    this.deviceName,
    required this.onSimulateConnected,
  });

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
    final values = _deviceMap.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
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
        } catch (_) {
          // Some platforms do not support programmatic Bluetooth enabling.
        }
      }

      // Include currently connected devices so phones that have an active
      // Bluetooth connection show up in the UI even if they are not advertising.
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

      // Include bonded (paired) Android devices. Some watches do not broadcast
      // BLE advertisements continuously, but they are still paired.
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
            final advName = result.advertisementData.advName.trim();
            final displayName = platformName.isNotEmpty
                ? platformName
                : (advName.isNotEmpty
                      ? advName
                      : 'Unknown Device ($id)');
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
                        ? 'Make sure Bluetooth is enabled. Select a paired device below.'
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
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'No nearby Bluetooth devices found yet.',
                          style: TextStyle(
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
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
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
                  // const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isScanning ? null : _startScan,
                    child: Text(
                      _isScanning ? 'Scanning...' : 'Scan again',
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

                            await Future<void>.delayed(
                              const Duration(milliseconds: 10),
                            );

                            await widget.onSimulateConnected({
                              'id': chosenDevice.id,
                              'name': chosenDevice.name,
                              'rssi': chosenDevice.rssi,
                            });
                          } catch (_) {
                          }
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
