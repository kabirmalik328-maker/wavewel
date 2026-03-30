import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_scores_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_score_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/services/notification_service.dart';

class ScoresPage extends StatefulWidget {
  const ScoresPage({super.key});

  @override
  State<ScoresPage> createState() => _ScoresPageState();
}

class _ScoresPageState extends State<ScoresPage> {
  final Map<SahhaScoreType, bool> _types = {
    for (var t in SahhaScoreType.values) t: false,
  };
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaScore> _scores = [];

  List<SahhaScoreType> get _chosenTypes =>
      _types.entries.where((e) => e.value).map((e) => e.key).toList();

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
    if (_chosenTypes.isEmpty) {
      NotificationService.show(context, AppStrings.selectScoreType.tr());
      return;
    }
    if (_start.isAfter(_end)) {
      NotificationService.show(context, AppStrings.startBeforeEnd.tr());
      return;
    }

    setState(() {
      _loading = true;
      _scores = [];
    });
    try {
      final res = await SahhaScoresService.getScores(
        _chosenTypes,
        _start,
        _end,
      );
      setState(() => _scores = res);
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
      appBar: AppBar(title: Text(AppStrings.scores.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.selectScoreTypes.tr()),
              SizedBox(
                height: 120,
                child: ListView(
                  children: _types.keys
                      .map(
                        (t) => CheckboxListTile(
                          title: Text(t.name),
                          value: _types[t],
                          onChanged: (v) =>
                              setState(() => _types[t] = v ?? false),
                        ),
                      )
                      .toList(),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Start: ${_start.toIso8601String().split('T').first}",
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
                      "End: ${_end.toIso8601String().split('T').first}",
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
                child: Text(AppStrings.getScores.tr()),
              ),
              const SizedBox(height: 12),
              if (_loading) const Center(child: CircularProgressIndicator()),
              Expanded(
                child: _scores.isEmpty
                    ? Center(child: Text(AppStrings.noScores.tr()))
                    : ListView.builder(
                        itemCount: _scores.length,
                        itemBuilder: (ctx, i) {
                          final s = _scores[i];
                          return ExpansionTile(
                            title: Text('${s.type} — ${s.score}'),
                            subtitle: Text(s.scoreDateTime.toIso8601String()),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('State: ${s.state}'),
                                    Text('Version: ${s.version ?? 'n/a'}'),
                                    Text(
                                      'Sources: ${s.dataSources.join(', ')}',
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('Factors:'),
                                    ...s.factors.map(
                                      (f) => ListTile(
                                        title: Text(f.name),
                                        subtitle: Text(
                                          'value: ${f.value}${f.unit} — score: ${f.score}',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
