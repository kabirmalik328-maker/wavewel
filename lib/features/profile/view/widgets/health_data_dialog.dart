import 'package:afiawellness/shared/components/afia_button.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../../shared/services/notification_service.dart';

import 'package:afiawellness/features/profile/controller/profile_controller.dart';
import 'package:afiawellness/features/profile/viewmodel/health_data_provider.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';

class HealthDataDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final VoidCallback onSaved;
  final ProfileController? controller;

  const HealthDataDialog({
    super.key,
    this.initialData,
    required this.onSaved,
    this.controller,
  });

  @override
  State<HealthDataDialog> createState() => _HealthDataDialogState();
}

class _HealthDataDialogState extends State<HealthDataDialog> {
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late FocusNode _ageFocusNode;
  late FocusNode _weightFocusNode;
  late HealthDataProvider _healthDataProvider;

  @override
  void initState() {
    super.initState();
    _healthDataProvider = HealthDataProvider();
    _ageController = TextEditingController(
      text: widget.initialData?['age']?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.initialData?['weight']?.toString() ?? '',
    );
    _ageFocusNode = FocusNode()
      ..addListener(() {
        _healthDataProvider.setAgeFocus(_ageFocusNode.hasFocus);
      });
    _weightFocusNode = FocusNode()
      ..addListener(() {
        _healthDataProvider.setWeightFocus(_weightFocusNode.hasFocus);
      });
    _updateProgress();
  }

  void _updateProgress() {
    int filled = 0;
    if (ValidationUtils.validateAge(
          _ageController.text.trim(),
          required: true,
        ) ==
        null) {
      filled++;
    }
    if (ValidationUtils.validateWeight(
          _weightController.text.trim(),
          required: true,
        ) ==
        null) {
      filled++;
    }

    _healthDataProvider.setProgress(filled / 2);
  }

  bool _canSaveHealthData() {
    final ageError = ValidationUtils.validateAge(
      _ageController.text.trim(),
      required: true,
    );
    final weightError = ValidationUtils.validateWeight(
      _weightController.text.trim(),
      required: true,
    );
    return ageError == null && weightError == null;
  }

  void _incrementAge() {
    const int minAge = 1;
    const int maxAge = 125;
    final current = int.tryParse(_ageController.text.trim()) ?? 0;
    final next = (current < minAge)
        ? minAge
        : (current + 1).clamp(minAge, maxAge);
    _ageController.text = next.toString();
    _healthDataProvider.setAgeError(null);
    _updateProgress();
  }

  void _decrementAge() {
    const int minAge = 1;
    const int maxAge = 125;
    final current = int.tryParse(_ageController.text.trim()) ?? minAge;
    final next = (current - 1).clamp(minAge, maxAge);
    _ageController.text = next.toString();
    _healthDataProvider.setAgeError(null);
    _updateProgress();
  }

  void _incrementWeight() {
    const double minWeightKg = 20.0;
    const double maxWeightKg = 300.0;
    final current =
        double.tryParse(_weightController.text.trim()) ?? minWeightKg;
    final next = (current + 1.0).clamp(minWeightKg, maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _healthDataProvider.setWeightError(null);
    _updateProgress();
  }

  void _decrementWeight() {
    const double minWeightKg = 20.0;
    const double maxWeightKg = 300.0;
    final current =
        double.tryParse(_weightController.text.trim()) ?? minWeightKg;
    final next = (current - 1.0).clamp(minWeightKg, maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _healthDataProvider.setWeightError(null);
    _updateProgress();
  }

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _ageFocusNode.dispose();
    _weightFocusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _validateFields();
    if (!valid) return;

    _healthDataProvider.setLoading(true);
    final feedbackContext = Navigator.of(context, rootNavigator: true).context;

    try {
      final bool ok;
      if (widget.controller != null) {
        ok = await widget.controller!.saveHealthData(
          age: _ageController.text.trim(),
          weight: _weightController.text.trim(),
        );
      } else {
        // Fallback to direct provider usage
        final settingsViewModel = context.read<SettingsViewModel>();
        ok = await settingsViewModel.savePreferences(
          age: _ageController.text.trim().isEmpty
              ? null
              : _ageController.text.trim(),
          weight: _weightController.text.trim().isEmpty
              ? null
              : _weightController.text.trim(),
        );
      }

      if (!mounted) return;

      if (!ok) {
        NotificationService.showError(context, AppStrings.saveFailed.tr());
        return;
      }

      if (mounted) {
        _healthDataProvider.setSaved(true);
        _healthDataProvider.setProgress(1.0);

        await Future.delayed(const Duration(milliseconds: 450));

        context.read<SettingsViewModel>().setProfileCompleted(true);
        widget.onSaved();
        Navigator.of(context).pop(true);
        NotificationService.show(
          feedbackContext,
          AppStrings.profileUpdated.tr(),
          backgroundColor: AppColors.primaryGreen,
        );
      }
    } catch (e) {
      if (mounted) {
        NotificationService.showError(context, AppStrings.saveFailed.tr());
      }
    } finally {
      if (mounted) {
        _healthDataProvider.setLoading(false);
      }
    }
  }

  bool _validateFields() {
    _healthDataProvider.clearErrors();

    final ageText = _ageController.text.trim();
    final weightText = _weightController.text.trim();

    _healthDataProvider.setAgeError(
      ValidationUtils.validateAge(ageText, required: true),
    );
    _healthDataProvider.setWeightError(
      ValidationUtils.validateWeight(weightText, required: true),
    );

    return _healthDataProvider.ageError == null &&
        _healthDataProvider.weightError == null;
  }

  @override
  Widget build(BuildContext context) {
    final afiaId = widget.initialData?['afia_id']?.toString() ?? '';

    return ChangeNotifierProvider<HealthDataProvider>.value(
      value: _healthDataProvider,
      child: Consumer<HealthDataProvider>(
        builder: (context, provider, child) {
          final healthDataProvider = provider;
          final canSave = _canSaveHealthData();
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header + progress (single container)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xffe9f7f0), Color(0xffeaf5fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 52.h,
                            width: 52.w,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryGreen,
                                  AppColors.primaryBlue,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: SvgPicture.asset(
                              AppImages.pencil,
                              width: 10.w,
                              height: 10.h,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.healthData.tr(),
                                style: AppTextStyles.heading3.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18.sp,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              if (healthDataProvider.saved || healthDataProvider.progress == 1.0)
                                Row(
                                  children: [
                                    // Container(
                                    //   width: 28.w,
                                    //   height: 28.h,
                                    //   decoration: BoxDecoration(
                                    //     color: AppColors.primaryGreen,
                                    //     shape: BoxShape.circle,
                                    //   ),
                                    //   child: Center(
                                    //     child: Icon(Icons.check, color: Colors.white, size: 18.sp),
                                    //   ),
                                    // ),
                                    // SizedBox(width: 8.w),
                                    Text(
                                      AppStrings.completeYourProfile.tr(),
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.slateTextSecondary,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  AppStrings.completeYourInformation.tr(),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.slateTextSecondary,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      // Close button
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.slateTextSecondary,
                          size: 22.sp,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // Progress row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.progress.tr(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.slateText,
                          fontSize: 14.sp,
                        ),
                      ),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            LinearGradient(
                              colors: [
                                AppColors.primaryGreen,
                                AppColors.primaryBlue,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(
                              Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                            ),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          '${(healthDataProvider.progress * 100).toInt()}%',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(999.r),
                    child: Container(
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundLight,

                        borderRadius: BorderRadius.circular(999.r),
                      ),
                      child: Stack(
                        children: [
                          if (healthDataProvider.progress > 0)
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: healthDataProvider.progress.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      AppColors.primaryGreen,
                                      AppColors.primaryBlue,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999.r),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (afiaId.isNotEmpty) ...[
                    // Container(
                    //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    //   decoration: BoxDecoration(
                    //     color: AppColors.lightGreenBackground.withOpacity(0.55),
                    //     borderRadius: BorderRadius.circular(16.r),
                    //     border: Border.all(
                    //       color: AppColors.primaryGreen.withOpacity(0.18),
                    //       width: 1,
                    //     ),
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       Expanded(
                    //         child: Column(
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               AppStrings.afiaId.tr(),
                    //               style: AppTextStyles.bodySmall.copyWith(
                    //                 color: AppColors.textSecondary,
                    //                 fontWeight: FontWeight.w600,
                    //               ),
                    //             ),
                    //             SizedBox(height: 6.h),
                    //             Text(
                    //               afiaId,
                    //               style: AppTextStyles.bodyMedium.copyWith(
                    //                 fontWeight: FontWeight.w800,
                    //                 color: AppColors.textPrimary,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //       Container(
                    //         width: 52.w,
                    //         height: 52.h,
                    //         decoration: BoxDecoration(
                    //           borderRadius: BorderRadius.circular(14.r),
                    //           gradient: LinearGradient(
                    //             colors: [AppColors.primaryGreen, AppColors.primaryBlue],
                    //             begin: Alignment.topLeft,
                    //             end: Alignment.bottomRight,
                    //           ),
                    //           boxShadow: [
                    //             BoxShadow(
                    //               color: AppColors.primaryGreen.withOpacity(0.20),
                    //               blurRadius: 18,
                    //               offset: const Offset(0, 8),
                    //             ),
                    //           ],
                    //         ),
                    //         child: Center(
                    //           child: SvgPicture.asset(
                    //             AppImages.logo,
                    //             width: 22.w,
                    //             height: 22.h,
                    //             colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    // SizedBox(height: 16.h),
                  ],

                  // Age field (stepper, show arrows only on focus)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.ageYears.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        height: 56.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: healthDataProvider.ageError == null
                                ? AppColors.borderLight
                                : AppColors.error,
                          ),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: SvgPicture.asset(
                                AppImages.caln,
                                width: 20.w,
                                height: 20.h,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.primaryGreen,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: TextField(
                                controller: _ageController,
                                focusNode: _ageFocusNode,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  TextInputFormatter.withFunction((
                                    oldValue,
                                    newValue,
                                  ) {
                                    final text = newValue.text;
                                    if (text.isEmpty) return newValue;
                                    final age = int.tryParse(text);
                                    if (age == null || age > 125) {
                                      return oldValue;
                                    }
                                    return newValue;
                                  }),
                                ],
                                onTap: () => _ageFocusNode.requestFocus(),
                                onChanged: (v) {
                                  const int minAge = 1;
                                  const int maxAge = 125;
                                  final age = int.tryParse(v);
                                  if (age != null) {
                                    final clamped = age.clamp(minAge, maxAge);
                                    if (clamped != age) {
                                      _ageController.text = clamped.toString();
                                      _ageController.selection =
                                          TextSelection.fromPosition(
                                            TextPosition(
                                              offset:
                                                  _ageController.text.length,
                                            ),
                                          );
                                    }
                                  }
                                  healthDataProvider.setAgeError(
                                    ValidationUtils.validateAge(
                                      _ageController.text.trim(),
                                      required: true,
                                    ),
                                  );
                                  _updateProgress();
                                },
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      '${AppStrings.enterYourAge.tr()} (1-125)',
                                  hintStyle: AppTextStyles.inputHint,
                                  isDense: true,
                                ),
                                style: AppTextStyles.inputText,
                              ),
                            ),
                            SizedBox(
                              width: 36.w,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 160),
                                opacity: _ageFocusNode.hasFocus ? 1.0 : 0.0,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        _incrementAge();
                                        _ageFocusNode.requestFocus();
                                      },
                                      child: Icon(
                                        Icons.keyboard_arrow_up,
                                        size: 18.sp,
                                        color: AppColors.slateText,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    GestureDetector(
                                      onTap: () {
                                        _decrementAge();
                                        _ageFocusNode.requestFocus();
                                      },
                                      child: Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 18.sp,
                                        color: AppColors.slateText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (healthDataProvider.ageError != null)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h, left: 6.w),
                          child: Text(
                            healthDataProvider.ageError ?? '',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // Weight field (stepper, show arrows only on focus)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.weightKg.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        height: 56.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: healthDataProvider.weightError == null
                                ? AppColors.borderLight
                                : AppColors.error,
                          ),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: SvgPicture.asset(
                                AppImages.weightt,
                                width: 20.w,
                                height: 20.h,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.primaryGreen,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: TextField(
                                controller: _weightController,
                                focusNode: _weightFocusNode,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  TextInputFormatter.withFunction((
                                    oldValue,
                                    newValue,
                                  ) {
                                    final text = newValue.text;
                                    if (text.isEmpty) return newValue;
                                    if (!RegExp(
                                      r'^\d{0,3}(\.\d{0,1})?$',
                                    ).hasMatch(text)) {
                                      return oldValue;
                                    }
                                    final weight = double.tryParse(text);
                                    if (weight == null || weight > 300) {
                                      return oldValue;
                                    }
                                    return newValue;
                                  }),
                                ],
                                onTap: () => _weightFocusNode.requestFocus(),
                                onChanged: (v) {
                                  const double minWeightKg = 20.0;
                                  const double maxWeightKg = 300.0;
                                  final weight = double.tryParse(v);
                                  if (weight != null) {
                                    final clamped = weight.clamp(
                                      minWeightKg,
                                      maxWeightKg,
                                    );
                                    if (clamped != weight) {
                                      _weightController.text = clamped
                                          .toStringAsFixed(
                                            (clamped % 1 == 0) ? 0 : 1,
                                          );
                                      _weightController.selection =
                                          TextSelection.fromPosition(
                                            TextPosition(
                                              offset:
                                                  _weightController.text.length,
                                            ),
                                          );
                                    }
                                  }
                                  healthDataProvider.setWeightError(
                                    ValidationUtils.validateWeight(
                                      _weightController.text.trim(),
                                      required: true,
                                    ),
                                  );
                                  _updateProgress();
                                },
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      '${AppStrings.enterYourWeight.tr()} (20-300 kg)',
                                  hintStyle: AppTextStyles.inputHint,
                                  isDense: true,
                                ),
                                style: AppTextStyles.inputText,
                              ),
                            ),
                            SizedBox(
                              width: 36.w,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 160),
                                opacity: _weightFocusNode.hasFocus ? 1.0 : 0.0,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        _incrementWeight();
                                        _weightFocusNode.requestFocus();
                                      },
                                      child: Icon(
                                        Icons.keyboard_arrow_up,
                                        size: 18.sp,
                                        color: AppColors.slateText,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    GestureDetector(
                                      onTap: () {
                                        _decrementWeight();
                                        _weightFocusNode.requestFocus();
                                      },
                                      child: Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 18.sp,
                                        color: AppColors.slateText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (healthDataProvider.weightError != null)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h, left: 6.w),
                          child: Text(
                            healthDataProvider.weightError ?? '',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            side: BorderSide(color: AppColors.borderLight),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            AppStrings.cancel.tr(),
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: AfiaButton(
                          text: AppStrings.save.tr(),
                          isLoading: healthDataProvider.isLoading,
                          isEnabled:
                              canSave && !healthDataProvider.isLoading,
                          onPressed: _save,
                          height: 52.h,
                          icon: SvgPicture.asset(
                            AppImages.saved,
                            width: 18.w,
                            height: 18.h,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
      ),
    );
  }
}