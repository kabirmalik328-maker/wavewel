import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/view/language_selection_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/countries.dart' as intl_country_data;
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../notifications/viewmodel/notification_provider.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/profile/view/widgets/delete_confirm_dialog.dart';

import '../viewmodel/account_settings_provider.dart';

import 'widgets/account_settings_app_bar.dart';
import 'widgets/card_divider.dart';
import 'widgets/danger_zone_tile.dart';
import 'widgets/gradient_button.dart';
import 'widgets/nav_row.dart';
import 'widgets/password_field_tile.dart';
import 'widgets/section_title.dart';
import 'widgets/settings_card.dart';
import 'widgets/toggle_row.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _personalInfoFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _preferencesFormKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  // For IntlPhoneField, controller contains local number, we keep dial+iso separately
  final TextEditingController _phoneController = TextEditingController();
  String _dialCode = '+92';
  String _isoCode = 'PK';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _controllersInitialized = false;
  bool _isSavingPersonalInfo = false;
  bool _isSavingPreferences = false;
  bool _isChangingPassword = false;

  // limits (aap apni requirement k mutabiq change kar sakte hain)
  static const int _minAge = 1;
  static const int _maxAge = 125;

  static const double _minWeightKg = 20; // realistic minimum
  static const double _maxWeightKg = 300; // realistic maximum

  String _normalizeDialCode(String code) {
    final digitsOnly = code.replaceAll(RegExp(r'[^0-9]'), '');
    return digitsOnly.isEmpty ? '' : '+$digitsOnly';
  }

  String _normalizeLocalPhone(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  String _buildFullPhoneNumber() {
    final dial = _normalizeDialCode(_dialCode);
    final local = _normalizeLocalPhone(_phoneController.text.trim());
    if (local.isEmpty) return '';
    return '$dial$local';
  }

  MapEntry<String, String>? _splitPhoneUsingCountryDialCodes(String fullPhone) {
    final normalized = fullPhone.replaceAll(RegExp(r'\s+'), '');
    if (!normalized.startsWith('+')) return null;

    final digits = normalized.substring(1).replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;

    String? bestDial;
    for (final country in intl_country_data.countries) {
      final dial = country.dialCode;
      if (dial.isEmpty) continue;
      if (!digits.startsWith(dial)) continue;
      if (bestDial == null || dial.length > bestDial.length) {
        bestDial = dial;
      }
    }

    if (bestDial == null) return null;
    final local = digits.substring(bestDial.length);
    if (local.length < 6 || local.length > 15) return null;

    return MapEntry('+$bestDial', local);
  }

  void _setControllerValue(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _enforceAgeMax(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null) return;

    if (parsed > _maxAge) {
      _setControllerValue(_ageController, _maxAge.toString());
    }
  }

  void _enforceWeightMax(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return;
    if (parsed > _maxWeightKg) {
      _setControllerValue(_weightController, _maxWeightKg.toStringAsFixed(0));
    }
  }

  @override
  void initState() {
    super.initState();
    _ageController.addListener(() => _enforceAgeMax(_ageController.text));
    _weightController.addListener(
      () => _enforceWeightMax(_weightController.text),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AccountSettingsProvider>();
      if (!provider.loaded && !provider.loading) provider.loadProfile();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required String svgAsset,
    TextInputType? keyboardType,
    String? placeholder,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return FormField<String>(
      initialValue: controller.text,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  svgAsset,
                  width: 20.w,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    onChanged: field.didChange,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: placeholder ?? '',
                      hintStyle: TextStyle(
                        color: AppColors.textHint,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (field.hasError)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 2.w),
              child: Text(
                field.errorText ?? '',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required String svgAsset,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                svgAsset,
                width: 20.w,
                height: 20.h,
                colorFilter: ColorFilter.mode(
                  AppColors.textSecondary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Phone input with country picker + code (user can enter any country number)
  Widget _buildInternationalPhoneField({
    required String label,
    required TextEditingController controller,
  }) {
    return FormField<String>(
      initialValue: controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        final number = (value ?? '').trim();
        if (number.isEmpty) return AppStrings.pleaseEnterYourPhoneNumber.tr();
        if (!RegExp(r'^[0-9]{6,15}$').hasMatch(number)) {
          return AppStrings.enterValidPhoneNumber.tr();
        }
        return null;
      },
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            alignment: Alignment.center,
            child: Theme(
              data: Theme.of(context).copyWith(
                dialogTheme: DialogThemeData(
                  backgroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                ),
                textTheme: Theme.of(context).textTheme.copyWith(
                  bodyLarge: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  bodyMedium: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.sp,
                  ),
                ),
                dividerTheme: DividerThemeData(
                  color: const Color(0xFFE7EDF5),
                  thickness: 0.8,
                  space: 0,
                ),
                listTileTheme: ListTileThemeData(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 2.h,
                  ),
                  dense: true,
                  textColor: AppColors.textPrimary,
                  iconColor: AppColors.textSecondary,
                ),
              ),
              child: IntlPhoneField(
                controller: controller,
                initialCountryCode: _isoCode,
                disableLengthCheck: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                pickerDialogStyle: PickerDialogStyle(
                  searchFieldInputDecoration: InputDecoration(
                    hintText: AppStrings.searchCountry.tr(),
                    filled: true,
                    fillColor: const Color(0xFFF6F8FC),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.buttonGradientEnd.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
                dropdownIconPosition: IconPosition.trailing,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.sp,
                  height: 1.2,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  hintText: AppStrings.phoneNumber.tr(),
                  hintStyle: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14.sp,
                    height: 1.2,
                  ),
                ),
                onCountryChanged: (country) {
                  setState(() {
                    _dialCode = _normalizeDialCode(country.dialCode);
                    _isoCode = country.code;
                  });
                },
                onChanged: (phone) {
                  _dialCode = _normalizeDialCode(phone.countryCode);
                  field.didChange(_normalizeLocalPhone(phone.number));
                },
                validator: (_) => null,
              ),
            ),
          ),
          if (field.hasError)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 2.w),
              child: Text(
                field.errorText ?? '',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _initControllersIfNeeded(AccountSettingsProvider provider) {
    if (_controllersInitialized) return;

    final hasAnyProfileValue =
        provider.userName.isNotEmpty ||
        provider.userEmail.isNotEmpty ||
        provider.userPhone.isNotEmpty ||
        (provider.age?.isNotEmpty ?? false) ||
        (provider.weight?.isNotEmpty ?? false);

    if (!provider.loaded && !hasAnyProfileValue) return;

    _controllersInitialized = true;

    if (_nameController.text != provider.userName) {
      _nameController.text = provider.userName;
    }

    final savedPhone = provider.userPhone.trim();
    if (savedPhone.isNotEmpty) {
      final parsed = _splitPhoneUsingCountryDialCodes(savedPhone);
      if (parsed != null) {
        final parsedDial = parsed.key;
        final parsedLocal = parsed.value;
        if (_dialCode != parsedDial) {
          _dialCode = parsedDial;
        }
        if (_phoneController.text != parsedLocal) {
          _phoneController.text = parsedLocal;
        }
      } else if (_phoneController.text != savedPhone) {
        _phoneController.text = savedPhone;
      }
    } else if (_phoneController.text.isNotEmpty) {
      _phoneController.clear();
    }

    if (_emailController.text != provider.userEmail) {
      _emailController.text = provider.userEmail;
    }

    if (_ageController.text != (provider.age ?? '')) {
      _ageController.text = provider.age ?? '';
    }
    if (_weightController.text != (provider.weight ?? '')) {
      _weightController.text = provider.weight ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const AccountSettingsAppBar(),
        body: Consumer<AccountSettingsProvider>(
          builder: (context, settingsProvider, child) {
            _initControllersIfNeeded(settingsProvider);

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PERSONAL INFO
                  SectionTitle(title: AppStrings.personalInformation.tr()),
                  SizedBox(height: 12.h),
                  Form(
                    key: _personalInfoFormKey,
                    child: SettingsCard(
                      child: Column(
                        children: [
                          _buildEditableField(
                            label: AppStrings.fullName.tr(),
                            controller: _nameController,
                            svgAsset: AppImages.pers,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppStrings.pleaseEnterYourName.tr();
                              }
                              if (value.trim().length < 2) {
                                return AppStrings.nameMinTwoCharacters.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),

                          // Phone (country picker)
                          _buildInternationalPhoneField(
                            label: AppStrings.phone.tr(),
                            controller: _phoneController,
                          ),

                          SizedBox(height: 12.h),
                          _buildReadOnlyField(
                            label: AppStrings.email.tr(),
                            value: _emailController.text,
                            svgAsset: AppImages.email,
                          ),
                          SizedBox(height: 16.h),

                          GradientButton(
                            text: _isSavingPersonalInfo
                                ? AppStrings.saving.tr()
                                : AppStrings.save.tr(),
                            isLoading: _isSavingPersonalInfo,
                            svgAsset: AppImages.saved,
                            onPressed: _isSavingPersonalInfo
                                ? null
                                : () async {
                                    if (!_personalInfoFormKey.currentState!
                                        .validate()) {
                                      return;
                                    }

                                    setState(() {
                                      _isSavingPersonalInfo = true;
                                    });

                                    try {
                                      final newName = _nameController.text
                                          .trim();

                                      // store complete phone including dial code
                                      final newPhone = _buildFullPhoneNumber();

                                      final effectiveName = newName.isEmpty
                                          ? settingsProvider.userName
                                          : newName;

                                      // if user didn't change phone, keep provider value
                                      final effectivePhone = newPhone.isEmpty
                                          ? settingsProvider.userPhone
                                          : newPhone;

                                      if (effectiveName ==
                                              settingsProvider.userName &&
                                          effectivePhone ==
                                              settingsProvider.userPhone) {
                                        if (context.mounted) {
                                          NotificationService.show(
                                            context,
                                            AppStrings.noChangesToSave.tr(),
                                          );
                                        }
                                        return;
                                      }

                                      if (effectiveName.isEmpty &&
                                          effectivePhone.isEmpty) {
                                        if (context.mounted) {
                                          NotificationService.show(
                                            context,
                                            AppStrings.provideNameOrPhone.tr(),
                                          );
                                        }
                                        return;
                                      }

                                      final ok = await settingsProvider
                                          .savePersonalInfo(
                                            name: effectiveName,
                                            phone: effectivePhone,
                                          );

                                      if (ok && context.mounted) {
                                        NotificationService.show(
                                          context,
                                          AppStrings.profileUpdated.tr(),
                                          backgroundColor:
                                              AppColors.primaryGreen,
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _isSavingPersonalInfo = false;
                                        });
                                      }
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // PROFILE PREFERENCES
                  SectionTitle(title: AppStrings.profilePreferences.tr()),
                  SizedBox(height: 12.h),
                  Form(
                    key: _preferencesFormKey,
                    child: SettingsCard(
                      child: Column(
                        children: [
                          _buildEditableField(
                            label: AppStrings.age.tr(),
                            controller: _ageController,
                            svgAsset: AppImages.caln,
                            keyboardType: TextInputType.number,
                            placeholder: '$_minAge - $_maxAge',
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              TextInputFormatter.withFunction((
                                oldValue,
                                newValue,
                              ) {
                                final text = newValue.text;
                                if (text.isEmpty) return newValue;
                                if (text.length > 3) return oldValue;
                                final parsed = int.tryParse(text);
                                if (parsed == null) return oldValue;
                                if (parsed > _maxAge) return oldValue;
                                return newValue;
                              }),
                            ],
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return null; // optional
                              final age = int.tryParse(v);
                              if (age == null) {
                                return AppStrings.pleaseEnterValidAge.tr();
                              }
                              if (age < _minAge || age > _maxAge) {
                                return AppStrings.ageMustBeBetween.tr(
                                  namedArgs: {
                                    'min': '$_minAge',
                                    'max': '$_maxAge',
                                  },
                                );
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),
                          _buildEditableField(
                            label: AppStrings.weight.tr(),
                            controller: _weightController,
                            svgAsset: AppImages.weightt,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            placeholder:
                                '${_minWeightKg.toStringAsFixed(0)} - ${_maxWeightKg.toStringAsFixed(0)} kg',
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
                                final parsed = double.tryParse(text);
                                if (parsed == null) return oldValue;
                                if (parsed > _maxWeightKg) return oldValue;
                                return newValue;
                              }),
                            ],
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return null; // optional
                              final w = double.tryParse(v);
                              if (w == null) {
                                return AppStrings.pleaseEnterValidWeight.tr();
                              }
                              if (w < _minWeightKg || w > _maxWeightKg) {
                                return AppStrings.weightMustBeBetween.tr(
                                  namedArgs: {
                                    'min': _minWeightKg.toStringAsFixed(0),
                                    'max': _maxWeightKg.toStringAsFixed(0),
                                  },
                                );
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          GradientButton(
                            text: _isSavingPreferences
                                ? AppStrings.saving.tr()
                                : AppStrings.save.tr(),
                            isLoading: _isSavingPreferences,
                            svgAsset: AppImages.saved,
                            onPressed: _isSavingPreferences
                                ? null
                                : () async {
                                    if (!_preferencesFormKey.currentState!
                                        .validate()) {
                                      return;
                                    }

                                    setState(() {
                                      _isSavingPreferences = true;
                                    });

                                    try {
                                      final newAge = _ageController.text.trim();
                                      final newWeight = _weightController.text
                                          .trim();

                                      final effectiveAge = newAge.isEmpty
                                          ? settingsProvider.age
                                          : newAge;
                                      final effectiveWeight = newWeight.isEmpty
                                          ? settingsProvider.weight
                                          : newWeight;

                                      if (effectiveAge ==
                                              settingsProvider.age &&
                                          effectiveWeight ==
                                              settingsProvider.weight) {
                                        if (context.mounted) {
                                          NotificationService.show(
                                            context,
                                            AppStrings.noChangesToSave.tr(),
                                          );
                                        }
                                        return;
                                      }

                                      final ok = await settingsProvider
                                          .savePreferences(
                                            age: effectiveAge,
                                            weight: effectiveWeight,
                                          );

                                      if (ok && context.mounted) {
                                        NotificationService.show(
                                          context,
                                          AppStrings.preferencesSaved.tr(),
                                          backgroundColor:
                                              AppColors.primaryGreen,
                                        );
                                        await settingsProvider.loadProfile();
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _isSavingPreferences = false;
                                        });
                                      }
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // CHANGE PASSWORD
                  SectionTitle(title: AppStrings.changePassword.tr()),
                  SizedBox(height: 12.h),
                  Form(
                    key: _passwordFormKey,
                    child: SettingsCard(
                      child: Column(
                        children: [
                          PasswordFieldTile(
                            controller: _oldPassController,
                            label: AppStrings.oldPassword.tr(),
                            hintText: AppStrings.enterYourPassword.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppStrings.pleaseEnterCurrentPassword
                                    .tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),
                          PasswordFieldTile(
                            controller: _newPassController,
                            label: AppStrings.newPassword.tr(),
                            hintText: AppStrings.enterPassword.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppStrings.pleaseEnterNewPassword.tr();
                              }
                              if (value.length < 6) {
                                return AppStrings.passwordMinSixCharacters.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),
                          PasswordFieldTile(
                            controller: _confirmPassController,
                            label: AppStrings.confirmPassword.tr(),
                            hintText: AppStrings.enterPassword.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppStrings.pleaseConfirmNewPassword.tr();
                              }
                              if (value != _newPassController.text) {
                                return AppStrings.passwordsDoNotMatch.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          GradientButton(
                            text: _isChangingPassword
                                ? AppStrings.changing.tr()
                                : AppStrings.changePassword.tr(),
                            isLoading: _isChangingPassword,
                            svgAsset: AppImages.saved,
                            onPressed: _isChangingPassword
                                ? null
                                : () async {
                                    if (!_passwordFormKey.currentState!
                                        .validate()) {
                                      return;
                                    }

                                    setState(() {
                                      _isChangingPassword = true;
                                    });

                                    try {
                                      final oldPass = _oldPassController.text
                                          .trim();
                                      final newPass = _newPassController.text
                                          .trim();
                                      final confirm = _confirmPassController
                                          .text
                                          .trim();

                                      if (newPass.isEmpty || oldPass.isEmpty) {
                                        if (context.mounted) {
                                          NotificationService.show(
                                            context,
                                            AppStrings
                                                .enterCurrentAndNewPassword
                                                .tr(),
                                          );
                                        }
                                        return;
                                      }

                                      if (newPass != confirm) {
                                        if (context.mounted) {
                                          NotificationService.show(
                                            context,
                                            AppStrings.passwordsDoNotMatch.tr(),
                                          );
                                        }
                                        return;
                                      }

                                      final res = await settingsProvider
                                          .changePassword(
                                            oldPassword: oldPass,
                                            newPassword: newPass,
                                          );

                                      if (res && context.mounted) {
                                        NotificationService.show(
                                          context,
                                          AppStrings.passwordUpdated.tr(),
                                          backgroundColor:
                                              AppColors.primaryGreen,
                                        );
                                        _oldPassController.clear();
                                        _newPassController.clear();
                                        _confirmPassController.clear();
                                      } else if (!res && context.mounted) {
                                        NotificationService.show(
                                          context,
                                          AppStrings
                                              .currentPasswordIncorrectTryAgain
                                              .tr(),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _isChangingPassword = false;
                                        });
                                      }
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // SECURITY & PREFERENCES
                  SectionTitle(title: AppStrings.securityAndPreferences.tr()),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ToggleRow(
                          svgAsset: AppImages.bell,
                          iconBg: const Color(0xFFFFF2D9),
                          imageColor: AppColors.statusOrangeBrown,
                          title: AppStrings.notificationSound.tr(),
                          subtitle: AppStrings.playSoundIncomingNotifications
                              .tr(),
                          value: settingsProvider.notificationSound,
                          onChanged: (v) async {
                            settingsProvider.setNotificationSound(v);

                            try {
                              final notifProv =
                                  Provider.of<NotificationProvider>(
                                    context,
                                    listen: false,
                                  );
                              await notifProv.setPlaySound(v);
                            } catch (_) {}

                            if (v) {
                              try {
                                SystemSound.play(SystemSoundType.alert);
                              } catch (_) {}
                              try {
                                await LocalNotificationService.showNotification(
                                  id: 'notif_sound_enabled',
                                  title: AppStrings.notificationsEnabled.tr(),
                                  body: AppStrings.hearSoundsForNotifications
                                      .tr(),
                                  playSound: true,
                                );
                              } catch (_) {}
                            }
                          },
                        ),
                        const CardDivider(),
                        NavRow(
                          svgAsset: AppImages.global,
                          iconBg: const Color(0xFFE8FFF2),
                          imageColor: const Color(0xFF20B26B),
                          title: AppStrings.language.tr(),
                          subtitle: settingsProvider.selectedLanguage,
                          onTap: () async {
                            final selected = await Navigator.push<String>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LanguageSelectionScreen(),
                              ),
                            );
                            if (selected != null) {
                              await settingsProvider.updateLanguage(selected);
                              final code = selected.toLowerCase();
                              if (code == 'ur' || code == 'urdu') {
                                await EasyLocalization.of(
                                  context,
                                )?.setLocale(const Locale('ur'));
                              } else if (code == 'ar' || code == 'arabic') {
                                await EasyLocalization.of(
                                  context,
                                )?.setLocale(const Locale('ar'));
                              } else {
                                await EasyLocalization.of(
                                  context,
                                )?.setLocale(const Locale('en'));
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // DANGER ZONE
                  SectionTitle(title: AppStrings.dangerZone.tr()),
                  SizedBox(height: 12.h),
                  DangerZoneTile(
                    title: AppStrings.deleteAccount.tr(),
                    onTap: () async {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (ctx) => DeleteConfirmDialog(
                          onDelete: () async {
                            // Dialog pops itself after this callback returns.
                            final ok = await settingsProvider.deleteAccount();
                            if (ok) {
                              try {
                                final auth = context.read<AuthProvider>();
                                await auth.signOut();
                              } catch (_) {}
                              if (context.mounted) {
                                NotificationService.show(
                                  context,
                                  AppStrings.accountDeletedSignedOut.tr(),
                                );
                                context.go(AppRoutes.signin);
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppStrings.unexpectedError.tr(),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          onCancel: () => Navigator.of(ctx).pop(),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 24.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
