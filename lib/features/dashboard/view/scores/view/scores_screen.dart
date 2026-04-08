import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/scores/viewmodel/scores_viewmodel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScoresPage extends StatelessWidget {
  const ScoresPage({super.key});

  Future<void> _pickDate(
    BuildContext context,
    DateTime current,
    void Function(DateTime) onDateSelected,
  ) async {
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    onDateSelected(DateTime(d.year, d.month, d.day));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ScoresProvider(),
      child: Consumer<ScoresProvider>(
        builder: (context, model, _) {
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
                      height: 120.h,
                      child: ListView(
                        children: model.types.keys
                            .map(
                              (t) => CheckboxListTile(
                                title: Text(t.name),
                                value: model.types[t],
                                onChanged: (v) => model.toggleType(t, v),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Start: ${model.start.toIso8601String().split('T').first}",
                          ),
                        ),
                        TextButton(
                          onPressed: () => _pickDate(
                            context,
                            model.start,
                            model.setStartDate,
                          ),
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
                          onPressed: () =>
                              _pickDate(context, model.end, model.setEndDate),
                          child: Text(AppStrings.pick.tr()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: model.loading
                          ? null
                          : () async {
                              if (model.types.entries
                                  .where((e) => e.value)
                                  .isEmpty) {
                                NotificationService.show(
                                  context,
                                  AppStrings.selectScoreType.tr(),
                                );
                                return;
                              }
                              if (model.start.isAfter(model.end)) {
                                NotificationService.show(
                                  context,
                                  AppStrings.startBeforeEnd.tr(),
                                );
                                return;
                              }
                              try {
                                await model.fetchScores();
                              } catch (e) {
                                if (context.mounted) {
                                  NotificationService.show(
                                    context,
                                    '${AppStrings.fetchFailed.tr()}: $e',
                                  );
                                }
                              }
                            },
                      child: Text(AppStrings.getScores.tr()),
                    ),
                    const SizedBox(height: 12),
                    if (model.loading)
                      const Center(child: CircularProgressIndicator()),
                    Expanded(
                      child: model.scores.isEmpty
                          ? Center(child: Text(AppStrings.noScores.tr()))
                          : ListView.builder(
                              itemCount: model.scores.length,
                              itemBuilder: (ctx, i) {
                                final s = model.scores[i];
                                return ExpansionTile(
                                  title: Text('${s.type} ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â ${s.score}'),
                                  subtitle: Text(
                                    s.scoreDateTime.toIso8601String(),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('State: ${s.state}'),
                                          Text(
                                            'Version: ${s.version ?? 'n/a'}',
                                          ),
                                          Text(
                                            'Sources: ${s.dataSources.join(', ')}',
                                          ),
                                          const SizedBox(height: 8),
                                          const Text('Factors:'),
                                          ...s.factors.map(
                                            (f) => ListTile(
                                              title: Text(f.name),
                                              subtitle: Text(
                                                'value: ${f.value}${f.unit} ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â score: ${f.score}',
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
            bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
          );
        },
      ),
    );
  }
}