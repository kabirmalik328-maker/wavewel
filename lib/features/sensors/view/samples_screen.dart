import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_samples_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_sample_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/services/notification_service.dart';

class SamplesPage extends StatefulWidget {
  const SamplesPage({super.key});

  @override
  State<SamplesPage> createState() => _SamplesPageState();
}

class _SamplesPageState extends State<SamplesPage> {
  SahhaSensor _sensor = SahhaSensor.steps;
  DateTime _start = DateTime.now().subtract(const Duration(hours: 1));
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaSample> _samples = [];

  Future<void> _pickStart() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (t == null) return;
    setState(() => _start = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_end),
    );
    if (t == null) return;
    setState(() => _end = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _fetch() async {
    if (_start.isAfter(_end)) {
      NotificationService.show(context, AppStrings.startBeforeEnd.tr());
      return;
    }
    setState(() {
      _loading = true;
      _samples = [];
    });
    try {
      final res = await SahhaSamplesService.getSamples(_sensor, _start, _end);
      setState(() => _samples = res);
    } catch (e) {
      NotificationService.show(context, '${AppStrings.fetchFailed.tr()}: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(title: Text(AppStrings.samples.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<SahhaSensor>(
                initialValue: _sensor,
                items: SahhaSensor.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                    .toList(),
                onChanged: (v) => setState(() => _sensor = v ?? _sensor),
                decoration: InputDecoration(labelText: AppStrings.sensor.tr()),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppStrings.start.tr()}: ${_start.toIso8601String()}',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickStart,
                    child: Text(AppStrings.pick.tr()),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppStrings.end.tr()}: ${_end.toIso8601String()}',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickEnd,
                    child: Text(AppStrings.pick.tr()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loading ? null : _fetch,
                child: Text(AppStrings.getSamples.tr()),
              ),
              const SizedBox(height: 12),
              if (_loading) const Center(child: CircularProgressIndicator()),
              Expanded(
                child: _samples.isEmpty
                    ? Center(child: Text(AppStrings.noSamples.tr()))
                    : ListView.builder(
                        itemCount: _samples.length,
                        itemBuilder: (ctx, i) {
                          final s = _samples[i];
                          return ListTile(
                            title: Text('${s.type} - ${s.value}${s.unit}'),
                            subtitle: Text(
                              '${s.startDateTime.toIso8601String()} -> ${s.endDateTime.toIso8601String()}\n${s.source}',
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
