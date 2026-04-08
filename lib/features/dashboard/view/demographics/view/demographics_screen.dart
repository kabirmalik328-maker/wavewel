import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/features/dashboard/view/demographics/model/demographic_model.dart';
import 'package:afiawellness/features/dashboard/view/demographics/services/sahha_demographic_service.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';

class DemographicsPage extends StatefulWidget {
  const DemographicsPage({super.key});

  @override
  State<DemographicsPage> createState() => _DemographicsPageState();
}

class _DemographicsPageState extends State<DemographicsPage> {
  final _formKey = GlobalKey<FormState>();

  final _ageController = TextEditingController();
  final ValueNotifier<String?> _gender = ValueNotifier(null);
  final _countryController = TextEditingController();
  final _birthCountryController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _ethnicityController = TextEditingController();
  final _occupationController = TextEditingController();
  final _industryController = TextEditingController();
  final _incomeRangeController = TextEditingController();
  final _educationController = TextEditingController();
  final _relationshipController = TextEditingController();
  final _localeController = TextEditingController();
  final _livingArrangementController = TextEditingController();

  final ValueNotifier<bool> _saving = ValueNotifier(false);

  @override
  void dispose() {
    _ageController.dispose();
    _gender.dispose();
    _countryController.dispose();
    _birthCountryController.dispose();
    _birthDateController.dispose();
    _ethnicityController.dispose();
    _occupationController.dispose();
    _industryController.dispose();
    _incomeRangeController.dispose();
    _educationController.dispose();
    _relationshipController.dispose();
    _localeController.dispose();
    _livingArrangementController.dispose();
    _saving.dispose();
    super.dispose();
  }

  Demographic _buildFromForm() {
    final age = _ageController.text.trim().isEmpty
        ? null
        : int.tryParse(_ageController.text.trim());

    return Demographic(
      age: age,
      gender: _gender.value,
      country: _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim().toUpperCase(),
      birthCountry: _birthCountryController.text.trim().isEmpty
          ? null
          : _birthCountryController.text.trim().toUpperCase(),
      birthDate: _birthDateController.text.trim().isEmpty
          ? null
          : _birthDateController.text.trim(),
      ethnicity: _ethnicityController.text.trim().isEmpty
          ? null
          : _ethnicityController.text.trim(),
      occupation: _occupationController.text.trim().isEmpty
          ? null
          : _occupationController.text.trim(),
      industry: _industryController.text.trim().isEmpty
          ? null
          : _industryController.text.trim(),
      incomeRange: _incomeRangeController.text.trim().isEmpty
          ? null
          : _incomeRangeController.text.trim(),
      education: _educationController.text.trim().isEmpty
          ? null
          : _educationController.text.trim(),
      relationship: _relationshipController.text.trim().isEmpty
          ? null
          : _relationshipController.text.trim(),
      locale: _localeController.text.trim().isEmpty
          ? null
          : _localeController.text.trim(),
      livingArrangement: _livingArrangementController.text.trim().isEmpty
          ? null
          : _livingArrangementController.text.trim(),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final demographic = _buildFromForm();

    final validation = SahhaDemographicService.validateDemographic(demographic);
    if (validation != null) {
      NotificationService.show(
        context,
        validation,
        backgroundColor: Colors.orange,
      );
      return;
    }

    _saving.value = true;
    try {
      final success = await SahhaDemographicService.postDemographic(
        demographic,
      );
      if (!mounted) return;

      if (success) {
        NotificationService.show(
          context,
          'âœ… Demographic saved successfully',
          backgroundColor: Colors.green,
        );
      } else {
        NotificationService.show(
          context,
          'âŒ Failed to save demographic',
          backgroundColor: Colors.orange,
        );
      }
    } catch (e) {
      if (!mounted) return;

      final errorMsg = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('ArgumentError: ', '');

      NotificationService.show(
        context,
        'âŒ Error: $errorMsg',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      );

      debugPrint('âŒ Demographic save error: $e');
    } finally {
      if (mounted) {
        _saving.value = false;
      }
    }
  }

  Future<void> _load() async {
    try {
      final d = await SahhaDemographicService.getDemographic();
      if (d == null) {
        if (!mounted) return;
        NotificationService.show(
          context,
          'âš ï¸ No demographic data found',
          backgroundColor: Colors.orange,
        );
        return;
      }

      _ageController.text = d.age?.toString() ?? '';
      _gender.value = d.gender;
      _countryController.text = d.country ?? '';
      _birthCountryController.text = d.birthCountry ?? '';
      _birthDateController.text = d.birthDate ?? '';
      _ethnicityController.text = d.ethnicity ?? '';
      _occupationController.text = d.occupation ?? '';
      _industryController.text = d.industry ?? '';
      _incomeRangeController.text = d.incomeRange ?? '';
      _educationController.text = d.education ?? '';
      _relationshipController.text = d.relationship ?? '';
      _localeController.text = d.locale ?? '';
      _livingArrangementController.text = d.livingArrangement ?? '';

      if (!mounted) return;
      NotificationService.show(
        context,
        'âœ… Demographic data loaded',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      if (!mounted) return;

      final errorMsg = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('ArgumentError: ', '');

      NotificationService.show(
        context,
        'âŒ Load failed: $errorMsg',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      );

      debugPrint('âŒ Demographic load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.demographics.tr())),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: AppStrings.age.tr()),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v.trim());
                  if (n == null) return AppStrings.enterValidNumber.tr();
                  if (!Demographic.isValidAge(n)) {
                    return AppStrings.ageMustBeBetween.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<String?>(
                valueListenable: _gender,
                builder: (context, genderValue, child) {
                  return DropdownButtonFormField<String>(
                    initialValue: genderValue,
                    items: [
                      DropdownMenuItem(
                        value: 'male',
                        child: Text(AppStrings.male.tr()),
                      ),
                      DropdownMenuItem(
                        value: 'female',
                        child: Text(AppStrings.female.tr()),
                      ),
                      DropdownMenuItem(
                        value: 'gender diverse',
                        child: Text(AppStrings.genderDiverse.tr()),
                      ),
                    ],
                    onChanged: (v) => _gender.value = v,
                    decoration: InputDecoration(
                      labelText: AppStrings.gender.tr(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _countryController,
                decoration: InputDecoration(
                  labelText: AppStrings.countryCode.tr(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if (!RegExp(r'^[A-Za-z]{2}\$').hasMatch(v.trim())) {
                    return 'Enter 2-letter country code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _birthCountryController,
                decoration: const InputDecoration(
                  labelText: 'Birth Country (2-letter ISO)',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if (!RegExp(r'^[A-Za-z]{2}\$').hasMatch(v.trim())) {
                    return 'Enter 2-letter country code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _birthDateController,
                decoration: const InputDecoration(
                  labelText: 'Birth Date (YYYY-MM-DD)',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if (!Demographic.isValidBirthDate(v.trim())) {
                    return 'Use YYYY-MM-DD';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ethnicityController,
                decoration: const InputDecoration(labelText: 'Ethnicity'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _occupationController,
                decoration: const InputDecoration(labelText: 'Occupation'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _industryController,
                decoration: const InputDecoration(labelText: 'Industry'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _incomeRangeController,
                decoration: const InputDecoration(labelText: 'Income Range'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _educationController,
                decoration: const InputDecoration(labelText: 'Education'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _relationshipController,
                decoration: const InputDecoration(labelText: 'Relationship'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _localeController,
                decoration: const InputDecoration(labelText: 'Locale'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _livingArrangementController,
                decoration: const InputDecoration(
                  labelText: 'Living Arrangement',
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<bool>(
                valueListenable: _saving,
                builder: (context, isSaving, child) {
                  return Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isSaving ? null : _save,
                          icon: isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: Text(AppStrings.save.tr()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.download),
                        label: Text(AppStrings.load.tr()),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    );
  }
}

