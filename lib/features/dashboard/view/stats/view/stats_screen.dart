import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/stats/viewmodel/stats_viewmodel.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  Future<void> _pickDate(
    BuildContext context,
    DateTime current,
    void Function(DateTime) onDateSelected,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date == null) return;
    onDateSelected(DateTime(date.year, date.month, date.day));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StatsProvider(),
      child: Consumer<StatsProvider>(
        builder: (context, model, _) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(title: Text(AppStrings.stats.tr())),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<SahhaSensor>(
                      initialValue: model.sensor,
                      items: SahhaSensor.values
                          .map(
                            (s) =>
                                DropdownMenuItem(value: s, child: Text(s.name)),
                          )
                          .toList(),
                      onChanged: (v) => model.setSensor(v ?? model.sensor),
                      decoration: InputDecoration(
                        labelText: AppStrings.sensor.tr(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Start: ${model.start.toIso8601String().split('T').first}",
                          ),
                        ),
                        TextButton(
                          onPressed: model.loading
                              ? null
                              : () async {
                                  await _pickDate(
                                    context,
                                    model.start,
                                    model.setStartDate,
                                  );
                                },
                          child: Text(AppStrings.pick.tr()),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "End: ${model.end.toIso8601String().split('T').first}",
                          ),
                        ),
                        TextButton(
                          onPressed: model.loading
                              ? null
                              : () async {
                                  await _pickDate(
                                    context,
                                    model.end,
                                    model.setEndDate,
                                  );
                                },
                          child: Text(AppStrings.pick.tr()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: model.loading
                          ? null
                          : () async {
                              if (!model.start.isBefore(model.end)) {
                                model.setEndDate(
                                  model.start.add(const Duration(seconds: 10)),
                                );
                              }
                              await model.fetchStats();
                            },
                      child: Text(AppStrings.getStats.tr()),
                    ),
                    const SizedBox(height: 12),
                    if (model.statusMessage != null)
                      Center(
                        child: Text(
                          model.statusMessage!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (model.loading)
                      const Center(child: CircularProgressIndicator()),
                    Expanded(
                      child: model.stats.isEmpty
                          ? Center(child: Text(AppStrings.noStats.tr()))
                          : ListView.builder(
                              itemCount: model.stats.length,
                              itemBuilder: (ctx, i) {
                                final s = model.stats[i];
                                return ListTile(
                                  title: Text(
                                    '${s['type']} â€” ${s['value']}${s['unit']}',
                                  ),
                                  subtitle: Text(
                                    '${s['startDateTime']} â†’ ${s['endDateTime']}\nSources: ${s['sources']?.join(', ') ?? ''}',
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
          );
        },
      ),
    );
  }
}
