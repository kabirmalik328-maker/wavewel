import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:afiawellness/core/services/sahha_sensors_service.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';

class SensorsPage extends StatefulWidget {
  const SensorsPage({super.key});

  @override
  State<SensorsPage> createState() => _SensorsPageState();
}

class _SensorsPageState extends State<SensorsPage> {
  final Map<SahhaSensor, bool> _selected = {
    SahhaSensor.steps: true,
    SahhaSensor.sleep: true,
    SahhaSensor.heart_rate: false,
    SahhaSensor.blood_glucose: false,
    SahhaSensor.oxygen_saturation: false,
  };

  SahhaSensorStatus? _lastStatus;
  bool _loading = false;

  List<SahhaSensor> get _chosenSensors =>
      _selected.entries.where((e) => e.value).map((e) => e.key).toList();

  Future<void> _checkStatus() async {
    if (_chosenSensors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.selectAtLeastOneSensor.tr())),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final status = await SahhaSensorsService.getSensorStatus(_chosenSensors);
      setState(() => _lastStatus = status);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('${AppStrings.errorOccurred.tr()}: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _enable() async {
    if (_chosenSensors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.selectAtLeastOneSensor.tr())),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      // Do not show any dialogs from Sensors. If the user has not yet
      // seen the first-time consent, perform registration silently so
      // the Sensors flow can proceed without a dialog.
      final u = SupabaseService.currentUser;
      if (u != null) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'sahha_prompt_shown_${u.id}';
        if (prefs.getBool(key) != true) {
          // Mark as shown and create/register Sahha profile silently.
          await prefs.setBool(key, true);
          await SupabaseService.ensureSahhaProfile();
        }
      }

      // Ensure Sahha SDK authenticated before enabling sensors.
      final isAuthNow = await SahhaService.isAuthenticated();
      if (!isAuthNow) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.sahhaAuthRequiredEnableSensors.tr())),
          );
        }
        return;
      }

      final status = await SahhaSensorsService.enableSensors(_chosenSensors);
      setState(() => _lastStatus = status);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('${AppStrings.enableFailed.tr()}: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _openSettings() async {
    try {
      await SahhaSensorsService.openAppSettings();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('${AppStrings.openSettingsFailed.tr()}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.sensors.tr())),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.chooseSensorsToEnable.tr()),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: _selected.keys.map((s) {
                  return CheckboxListTile(
                    title: Text(s.name),
                    value: _selected[s],
                    onChanged: (v) => setState(() => _selected[s] = v ?? false),
                  );
                }).toList(),
              ),
            ),
            if (_lastStatus != null) ...[
              Text('${AppStrings.lastStatus.tr()}: ${_lastStatus!.name}'),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _checkStatus,
                    child: _loading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(AppStrings.checkStatus.tr()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _enable,
                    child: Text(AppStrings.enableSensors.tr()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _openSettings,
              child: Text(AppStrings.openAppSettings.tr()),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.webhooks),
              icon: const Icon(Icons.webhook),
              label: Text(AppStrings.viewWebhookEvents.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

