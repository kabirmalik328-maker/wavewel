import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/biomarkers/viewmodel/biomarkers_viewmodel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BiomarkersPage extends StatelessWidget {
  const BiomarkersPage({super.key});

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
      create: (_) => BiomarkersProvider(),
      child: Consumer<BiomarkersProvider>(
        builder: (context, model, _) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(title: Text(AppStrings.biomarkers.tr())),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppStrings.categoriesSelect.tr()),
                    SizedBox(
                      height: 80.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: model.categories.keys.map((c) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(c.name),
                              selected: model.categories[c]!,
                              onSelected: (v) => model.toggleCategory(c, v),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(AppStrings.typesSelect.tr()),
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
                              if (model.categories.entries
                                      .where((e) => e.value)
                                      .isEmpty ||
                                  model.types.entries
                                      .where((e) => e.value)
                                      .isEmpty) {
                                NotificationService.show(
                                  context,
                                  AppStrings.selectCategoryAndType.tr(),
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
                                await model.fetchBiomarkers();
                              } catch (e) {
                                if (context.mounted) {
                                  NotificationService.show(
                                    context,
                                    '${AppStrings.fetchFailed.tr()}: $e',
                                  );
                                }
                              }
                            },
                      child: Text(AppStrings.getBiomarkers.tr()),
                    ),
                    const SizedBox(height: 12),
                    if (model.loading)
                      const Center(child: CircularProgressIndicator()),
                    Expanded(
                      child: model.biomarkers.isEmpty
                          ? Center(child: Text(AppStrings.noBiomarkers.tr()))
                          : ListView.builder(
                              itemCount: model.biomarkers.length,
                              itemBuilder: (ctx, i) {
                                final b = model.biomarkers[i];
                                return ListTile(
                                  title: Text(
                                    '${b.type} (${b.category}) ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â ${b.value}${b.unit}',
                                  ),
                                  subtitle: Text(
                                    '${b.startDateTime.toIso8601String()} ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ ${b.endDateTime.toIso8601String()}',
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