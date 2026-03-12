import 'package:afiawellness/core/components/afia_button.dart';
import 'package:afiawellness/core/components/afia_text_field.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/features/settings/viewmodel/account_settings_provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/services/notification_service.dart';

class HealthDataDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final VoidCallback onSaved;

  const HealthDataDialog({
    super.key,
    this.initialData,
    required this.onSaved,
  });

  @override
  State<HealthDataDialog> createState() => _HealthDataDialogState();
}

class _HealthDataDialogState extends State<HealthDataDialog> {
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  bool _isLoading = false;
  double _progress = 0.0;
  String? _ageError;
  String? _weightError;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _ageController = TextEditingController(
      text: widget.initialData?['age']?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.initialData?['weight']?.toString() ?? '',
    );
    _updateProgress();
  }

  void _updateProgress() {
    int filled = 0;
    if (_ageController.text.trim().isNotEmpty) filled++;
    if (_weightController.text.trim().isNotEmpty) filled++;

    setState(() {
      _progress = filled / 2;
    });
  }

  void _incrementAge() {
    const int _minAge = 1;
    const int _maxAge = 125;
    final current = int.tryParse(_ageController.text.trim()) ?? 0;
    final next = (current < _minAge) ? _minAge : (current + 1).clamp(_minAge, _maxAge);
    _ageController.text = next.toString();
    _ageError = null;
    _updateProgress();
  }

  void _decrementAge() {
    const int _minAge = 1;
    const int _maxAge = 125;
    final current = int.tryParse(_ageController.text.trim()) ?? _minAge;
    final next = (current - 1).clamp(_minAge, _maxAge);
    _ageController.text = next.toString();
    _ageError = null;
    _updateProgress();
  }

  void _incrementWeight() {
    const double _minWeightKg = 20.0;
    const double _maxWeightKg = 300.0;
    final current = double.tryParse(_weightController.text.trim()) ?? _minWeightKg;
    final next = (current + 1.0).clamp(_minWeightKg, _maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _weightError = null;
    _updateProgress();
  }

  void _decrementWeight() {
    const double _minWeightKg = 20.0;
    const double _maxWeightKg = 300.0;
    final current = double.tryParse(_weightController.text.trim()) ?? _minWeightKg;
    final next = (current - 1.0).clamp(_minWeightKg, _maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _weightError = null;
    _updateProgress();
  }

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _validateFields();
    if (!valid) return;

    setState(() => _isLoading = true);

    try {
      final settingsProv = context.read<AccountSettingsProvider>();

      final ok = await settingsProv.savePreferences(
        age: _ageController.text.trim().isEmpty ? null : _ageController.text.trim(),
        weight: _weightController.text.trim().isEmpty ? null : _weightController.text.trim(),
      );

      if (!mounted) return;

      if (!ok) {
        if (mounted) {
          NotificationService.showError(
            context,
            AppStrings.saveFailed.tr(),
          );
          setState(() => _isLoading = false);
        }
        return;
      }

      // show saved state in dialog before closing
      setState(() {
        _isLoading = false;
        _saved = true;
        _progress = 1.0;
      });

      // give a short visual feedback then refresh profile UI and close
      await Future.delayed(const Duration(milliseconds: 450));

        if (mounted) {
        try {
          widget.onSaved();
        } catch (_) {}
        Navigator.of(context).pop();
        if (mounted) {
          NotificationService.show(
            context,
            AppStrings.profileUpdated.tr(),
            backgroundColor: AppColors.primaryGreen,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        NotificationService.showError(
          context,
          AppStrings.saveFailed.tr(),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  bool _validateFields() {
    setState(() {
      _ageError = null;
      _weightError = null;
    });

    const int _minAge = 1;
    const int _maxAge = 125;
    const double _minWeightKg = 20.0;
    const double _maxWeightKg = 300.0;

    final ageText = _ageController.text.trim();
    final weightText = _weightController.text.trim();

    if (ageText.isEmpty) {
      _ageError = null;
    } else {
      final age = int.tryParse(ageText);
      if (age == null) {
        _ageError = AppStrings.pleaseEnterValidAge.tr();
      } else if (age < _minAge || age > _maxAge) {
        _ageError = AppStrings.ageMustBeBetween.tr(
          namedArgs: {'min': '$_minAge', 'max': '$_maxAge'},
        );
      }
    }

    if (weightText.isEmpty) {
      _weightError = null;
    } else {
      final weight = double.tryParse(weightText);
      if (weight == null) {
        _weightError = AppStrings.pleaseEnterValidWeight.tr();
      } else if (weight < _minWeightKg || weight > _maxWeightKg) {
        _weightError = AppStrings.weightMustBeBetween.tr(
          namedArgs: {
            'min': _minWeightKg.toStringAsFixed(0),
            'max': _maxWeightKg.toStringAsFixed(0),
          },
        );
      }
    }

    setState(() {});
    return _ageError == null && _weightError == null;
  }

  @override
  Widget build(BuildContext context) {
    final afiaId = widget.initialData?['afia_id']?.toString() ?? '';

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
                  colors: [Color(0xffe9f7f0),Color(0xffeaf5fb)],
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
                              gradient: LinearGradient(colors: [
                                AppColors.primaryGreen,
                                AppColors.primaryBlue,
                              ], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: SvgPicture.asset(
                              AppImages.pencil,
                              width: 10.w,
                              height: 10.h,
                              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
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
                              if (_saved || _progress == 1.0)
                                Row(
                                  children: [
                                    // Container(
                                    //   width: 28.w,
                                    //   height: 28.w,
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
                                        fontWeight: FontWeight.w700,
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
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [AppColors.primaryGreen, AppColors.primaryBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          '${(_progress * 100).toInt()}%',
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
                      color: const Color(0xFFE8F6ED),
                      child: Stack(
                        children: [
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progress.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [AppColors.primaryGreen, AppColors.primaryBlue],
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
                    //         height: 52.w,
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

                  // Age field
                  AfiaTextField(
                    label: AppStrings.ageYears.tr(),
                    hint: AppStrings.enterYourAge.tr(),
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: SvgPicture.asset(
                        AppImages.caln,
                        width: 20.w,
                        height: 20.h,
                        colorFilter: const ColorFilter.mode(AppColors.primaryGreen, BlendMode.srcIn),
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
                    contentPadding: EdgeInsets.only(left: 20.w, right: 12.w, top: 12.h, bottom: 12.h),
                      inputTextStyle: AppTextStyles.inputText.copyWith(fontSize: 16.sp),
                    suffixIcon: SizedBox(
                      width: 28.w,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: _incrementAge,
                              child: Icon(Icons.keyboard_arrow_up, size: 16.sp, color: AppColors.slateText),
                            ),
                            SizedBox(height: 2.h),
                            GestureDetector(
                              onTap: _decrementAge,
                              child: Icon(Icons.keyboard_arrow_down, size: 16.sp, color: AppColors.slateText),
                            ),
                          ],
                        ),
                      ),
                    ),
                    onChanged: (v) {
                      _ageError = null;
                      _updateProgress();
                    },
                    errorText: _ageError,
                    borderColor: AppColors.primaryGreen.withOpacity(0.25),
                    borderWidth: 2,
                  ),

                  SizedBox(height: 12.h),

                  // Weight field
                  AfiaTextField(
                    label: AppStrings.weightKg.tr(),
                    hint: AppStrings.enterYourWeight.tr(),
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: SvgPicture.asset(
                        AppImages.weightt,
                        width: 20.w,
                        height: 20.h,
                        colorFilter: const ColorFilter.mode(AppColors.primaryGreen, BlendMode.srcIn),
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
                    contentPadding: EdgeInsets.only(left:120.w, right: 12.w, top: 12.h, bottom: 12.h),
                      inputTextStyle: AppTextStyles.inputText.copyWith(fontSize: 16.sp),
                    suffixIcon: SizedBox(
                      width: 28.w,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: _incrementWeight,
                              child: Icon(Icons.keyboard_arrow_up, size: 16.sp, color: AppColors.slateText),
                            ),
                            SizedBox(height: 2.h),
                            GestureDetector(
                              onTap: _decrementWeight,
                              child: Icon(Icons.keyboard_arrow_down, size: 16.sp, color: AppColors.slateText),
                            ),
                          ],
                        ),
                      ),
                    ),
                    onChanged: (v) {
                      _weightError = null;
                      _updateProgress();
                    },
                    errorText: _weightError,
                    borderColor: AppColors.primaryGreen.withOpacity(0.25),
                    borderWidth: 2,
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
                          isLoading: _isLoading,
                          onPressed: _save,
                          height: 52.h,
                          icon: SvgPicture.asset(
                            AppImages.saved,
                            width: 18.w,
                            height: 18.h,
                            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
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
  }
}
