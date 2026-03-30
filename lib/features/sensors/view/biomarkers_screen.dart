import 'package:flutter/material.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_biomarkers_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_biomarker_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/services/notification_service.dart';

class BiomarkersPage extends StatefulWidget {
  const BiomarkersPage({super.key});

  @override
  State<BiomarkersPage> createState() => _BiomarkersPageState();
}

class _BiomarkersPageState extends State<BiomarkersPage> {
  final Map<SahhaBiomarkerCategory, bool> _categories = {
    for (var c in SahhaBiomarkerCategory.values) c: false,
  };
  final Map<SahhaBiomarkerType, bool> _types = {
    for (var t in SahhaBiomarkerType.values) t: false,
  };

  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaBiomarker> _biomarkers = [];

  List<SahhaBiomarkerCategory> get _chosenCategories =>
      _categories.entries.where((e) => e.value).map((e) => e.key).toList();
  List<SahhaBiomarkerType> get _chosenTypes =>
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
    if (_chosenCategories.isEmpty || _chosenTypes.isEmpty) {
      NotificationService.show(context, AppStrings.selectCategoryAndType.tr());
      return;
    }
    if (_start.isAfter(_end)) {
      NotificationService.show(context, AppStrings.startBeforeEnd.tr());
      return;
    }

    setState(() {
      _loading = true;
      _biomarkers = [];
    });
    try {
      final res = await SahhaBiomarkersService.getBiomarkers(
        categories: _chosenCategories,
        types: _chosenTypes,
        start: _start,
        end: _end,
      );
      setState(() => _biomarkers = res);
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
      appBar: AppBar(title: Text(AppStrings.biomarkers.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.categoriesSelect.tr()),
              SizedBox(
                height: 80,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _categories.keys.map((c) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(c.name),
                        selected: _categories[c]!,
                        onSelected: (v) => setState(() => _categories[c] = v),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Text(AppStrings.typesSelect.tr()),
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
                child: Text(AppStrings.getBiomarkers.tr()),
              ),
              const SizedBox(height: 12),
              if (_loading) const Center(child: CircularProgressIndicator()),
              Expanded(
                child: _biomarkers.isEmpty
                    ? Center(child: Text(AppStrings.noBiomarkers.tr()))
                    : ListView.builder(
                        itemCount: _biomarkers.length,
                        itemBuilder: (ctx, i) {
                          final b = _biomarkers[i];
                          return ListTile(
                            title: Text(
                              '${b.type} (${b.category}) — ${b.value}${b.unit}',
                            ),
                            subtitle: Text(
                              '${b.startDateTime.toIso8601String()} → ${b.endDateTime.toIso8601String()}',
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
