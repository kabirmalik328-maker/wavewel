import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_sensors_service.dart';
import 'package:afiawellness/core/services/sahha_service.dart';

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

  List<SahhaSensor> get _chosenSensors => _selected.entries.where((e) => e.value).map((e) => e.key).toList();

  Future<void> _checkStatus() async {
    if (_chosenSensors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least one sensor')));
      return;
    }
    setState(() => _loading = true);
    try {
      final status = await SahhaSensorsService.getSensorStatus(_chosenSensors);
      setState(() => _lastStatus = status);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _enable() async {
    if (_chosenSensors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least one sensor')));
      return;
    }
    setState(() => _loading = true);
    try {
      final isAuth = await SahhaService.isAuthenticated();
      if (!isAuth) {
        // Ask user to open app/health-connect settings since auth is required
        final open = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: const Text('Sahha authentication required'),
            content: const Text(
                'The Sahha SDK needs an authenticated profile before enabling sensors.\n\nOpen app settings to sign in or grant permissions?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Open Settings')),
            ],
          ),
        );
        if (open == true) await SahhaSensorsService.openAppSettings();
        return;
      }

      final status = await SahhaSensorsService.enableSensors(_chosenSensors);
      setState(() => _lastStatus = status);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enable failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _openSettings() async {
    try {
      await SahhaSensorsService.openAppSettings();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Open settings failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensors')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Choose sensors to request / enable:'),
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
              Text('Last status: ${_lastStatus!.name}'),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _checkStatus,
                    child: _loading ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Check Status'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _enable,
                    child: const Text('Enable Sensors'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _openSettings,
              child: const Text('Open App Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
