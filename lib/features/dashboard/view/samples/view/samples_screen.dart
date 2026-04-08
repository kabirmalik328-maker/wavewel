import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/samples/viewmodel/samples_viewmodel.dart';

class SamplesPage extends StatelessWidget {
  const SamplesPage({super.key});

  Future<void> _pickStart(BuildContext context, SamplesProvider model) async {
    final d = await showDatePicker(
      context: context,
      initialDate: model.start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(model.start),
    );
    if (t == null) return;
    model.setStartDate(DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _pickEnd(BuildContext context, SamplesProvider model) async {
    final d = await showDatePicker(
      context: context,
      initialDate: model.end,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(model.end),
    );
    if (t == null) return;
    model.setEndDate(DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SamplesProvider(),
      child: Consumer<SamplesProvider>(
        builder: (context, model, _) {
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
                            '${AppStrings.start.tr()}: ${model.start.toIso8601String()}',
                          ),
                        ),
                        TextButton(
                          onPressed: () => _pickStart(context, model),
                          child: Text(AppStrings.pick.tr()),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${AppStrings.end.tr()}: ${model.end.toIso8601String()}',
                          ),
                        ),
                        TextButton(
                          onPressed: () => _pickEnd(context, model),
                          child: Text(AppStrings.pick.tr()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: model.loading
                          ? null
                          : () async {
                              if (model.start.isAfter(model.end)) {
                                NotificationService.show(
                                  context,
                                  AppStrings.startBeforeEnd.tr(),
                                );
                                return;
                              }
                              try {
                                await model.fetchSamples();
                              } catch (e) {
                                if (context.mounted) {
                                  NotificationService.show(
                                    context,
                                    '${AppStrings.fetchFailed.tr()}: $e',
                                  );
                                }
                              }
                            },
                      child: Text(AppStrings.getSamples.tr()),
                    ),
                    const SizedBox(height: 12),
                    if (model.loading)
                      const Center(child: CircularProgressIndicator()),
                    Expanded(
                      child: model.samples.isEmpty
                          ? Center(child: Text(AppStrings.noSamples.tr()))
                          : ListView.builder(
                              itemCount: model.samples.length,
                              itemBuilder: (ctx, i) {
                                final s = model.samples[i];
                                return ListTile(
                                  title: Text(
                                    '${s.type} - ${s.value}${s.unit}',
                                  ),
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
            bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
          );
        },
      ),
    );
  }
}
