import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_stats_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_stat_model.dart';
import '../../../core/utils/app_colors.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  SahhaSensor _sensor = SahhaSensor.steps;
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaStat> _stats = [];

  Future<void> _pickStart() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    setState(() => _start = DateTime(d.year, d.month, d.day));
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    setState(() => _end = DateTime(d.year, d.month, d.day));
  }

  Future<void> _fetch() async {
    if (_start.isAfter(_end)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Start must be before end')));
      return;
    }
    setState(() {
      _loading = true;
      _stats = [];
    });
    try {
      final res = await SahhaStatsService.getStats(_sensor, _start, _end);
      setState(() => _stats = res);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fetch failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(title: const Text('Stats')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            DropdownButtonFormField<SahhaSensor>(
              initialValue: _sensor,
              items: SahhaSensor.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
              onChanged: (v) => setState(() => _sensor = v ?? _sensor),
              decoration: const InputDecoration(labelText: 'Sensor'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Text("Start: ${_start.toIso8601String().split('T').first}")),
              TextButton(onPressed: _pickStart, child: const Text('Pick')),
            ]),
            Row(children: [
              Expanded(child: Text("End: ${_end.toIso8601String().split('T').first}")),
              TextButton(onPressed: _pickEnd, child: const Text('Pick')),
            ]),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loading ? null : _fetch, child: const Text('Get Stats')),
            const SizedBox(height: 12),
            if (_loading) const Center(child: CircularProgressIndicator()),
            Expanded(
              child: _stats.isEmpty
                  ? const Center(child: Text('No stats'))
                  : ListView.builder(
                      itemCount: _stats.length,
                      itemBuilder: (ctx, i) {
                        final s = _stats[i];
                        return ListTile(
                          title: Text('${s.type} — ${s.value}${s.unit}'),
                          subtitle: Text('${s.startDateTime.toIso8601String()} → ${s.endDateTime.toIso8601String()}\nSources: ${s.sources.join(', ')}'),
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
