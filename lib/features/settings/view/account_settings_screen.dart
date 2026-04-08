import 'package:afiawellness/shared/services/local_notification_service.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:afiawellness/features/settings/controller/settings_controller.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl_phone_field/countries.dart' as intl_country_data;
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/auth/view/language_selection_screen.dart'
    as auth_language;
import 'widgets/account_settings_app_bar.dart';
import 'widgets/card_divider.dart';
import 'widgets/danger_zone_tile.dart';
import 'widgets/gradient_button.dart';
import 'widgets/nav_row.dart';
import 'widgets/password_field_tile.dart';
import 'widgets/section_title.dart';
import 'widgets/settings_card.dart';
import 'widgets/toggle_row.dart';
import '../../../core/utils/validation_utils.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _AccountSettingsScreenContent();
  }
}

class _AccountSettingsScreenContent extends StatefulWidget {
  const _AccountSettingsScreenContent();

  @override
  State<_AccountSettingsScreenContent> createState() =>
      _AccountSettingsScreenContentState();
}

class _AccountSettingsScreenContentState
    extends State<_AccountSettingsScreenContent> {
  late SettingsController _controller;

  final _personalInfoFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _preferencesFormKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final FocusNode _ageFocusNode = FocusNode();
  final FocusNode _weightFocusNode = FocusNode();

  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _controllersInitialized = false;
  bool _suppressInputRebuild = false;

  static const int _minAge = 1;
  static const int _maxAge = 125;
  static const double _minWeightKg = 20;
  static const double _maxWeightKg = 300;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<SettingsViewModel>();
    _controller = SettingsController(context: context, viewModel: viewModel);

    _nameController.addListener(_handleFormInputChanged);
    _phoneController.addListener(_handleFormInputChanged);
    _ageController.addListener(_handleFormInputChanged);
    _weightController.addListener(_handleFormInputChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.loadProfile();
    });
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleFormInputChanged);
    _phoneController.removeListener(_handleFormInputChanged);
    _ageController.removeListener(_handleFormInputChanged);
    _weightController.removeListener(_handleFormInputChanged);

    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _ageFocusNode.dispose();
    _weightController.dispose();
    _weightFocusNode.dispose();
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  void _handleFormInputChanged() {
    if (!mounted || _suppressInputRebuild) return;
    setState(() {});
  }

  void _initControllersIfNeeded(SettingsViewModel viewModel) {
    if (_controllersInitialized || !viewModel.loaded) return;
    _controllersInitialized = true;

    _suppressInputRebuild = true;
    try {
      _nameController.text = viewModel.userName;
      _emailController.text = viewModel.userEmail;
      _ageController.text = viewModel.age ?? '';
      _weightController.text = viewModel.weight ?? '';

      final savedPhone = viewModel.userPhone.trim();
      if (savedPhone.isNotEmpty) {
        final parsed = _splitPhone(savedPhone);
        if (parsed != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            viewModel.setPhonePrefix(parsed.key, viewModel.isoCode);
          });
          _phoneController.text = parsed.value;
        } else {
          _phoneController.text = savedPhone;
        }
      }
    } finally {
      _suppressInputRebuild = false;
    }
  }

  MapEntry<String, String>? _splitPhone(String fullPhone) {
    if (!fullPhone.startsWith('+')) return null;
    final digits = fullPhone.substring(1).replaceAll(RegExp(r'[^0-9]'), '');

    String? bestDial;
    for (final country in intl_country_data.countries) {
      final dial = country.dialCode;
      if (digits.startsWith(dial)) {
        if (bestDial == null || dial.length > bestDial.length) {
          bestDial = dial;
        }
      }
    }
    if (bestDial == null) return null;
    return MapEntry('+$bestDial', digits.substring(bestDial.length));
  }

  String _buildFullPhone() {
    final local = _phoneController.text.trim().replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    if (local.isEmpty) return '';
    final viewModel = context.read<SettingsViewModel>();
    return '${viewModel.dialCode}$local';
  }

  intl_country_data.Country? _selectedPhoneCountry() {
    final iso = context.read<SettingsViewModel>().isoCode.toUpperCase();
    for (final country in intl_country_data.countries) {
      if (country.code.toUpperCase() == iso) return country;
    }
    return null;
  }

  String? _validatePhoneInput() {
    final local = _phoneController.text.trim().replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    if (local.isEmpty) {
      return AppStrings.pleaseEnterYourPhoneNumber.tr();
    }

    final country = _selectedPhoneCountry();
    if (country != null) {
      final minLength = country.minLength;
      final maxLength = country.maxLength;
      if (local.length < minLength || local.length > maxLength) {
        return AppStrings.enterValidPhoneNumber.tr();
      }
    }

    return ValidationUtils.validatePhoneNumber(
      _buildFullPhone(),
      required: true,
    );
  }

  int _selectedPhoneMaxLength() {
    final country = _selectedPhoneCountry();
    if (country == null) return 15;
    return country.maxLength;
  }

  bool _hasPersonalInfoChanges(SettingsViewModel viewModel) {
    final currentName = _nameController.text.trim();
    final currentPhone = _buildFullPhone().trim();
    final persistedName = viewModel.userName.trim();
    final persistedPhone = viewModel.userPhone.trim();
    return currentName != persistedName || currentPhone != persistedPhone;
  }

  bool _isPersonalInfoValid() {
    return ValidationUtils.validateFullName(_nameController.text) == null &&
        _validatePhoneInput() == null;
  }

  bool _canSavePersonalInfo(SettingsViewModel viewModel) {
    if (!_controllersInitialized || !viewModel.loaded) return false;
    if (!_hasPersonalInfoChanges(viewModel)) return false;
    return _isPersonalInfoValid();
  }

  bool _hasPreferencesChanges(SettingsViewModel viewModel) {
    final currentAge = _ageController.text.trim();
    final currentWeight = _weightController.text.trim();
    final persistedAge = (viewModel.age ?? '').trim();
    final persistedWeight = (viewModel.weight ?? '').trim();
    return currentAge != persistedAge || currentWeight != persistedWeight;
  }

  bool _arePreferencesValid() {
    return ValidationUtils.validateAge(_ageController.text, required: true) ==
            null &&
        ValidationUtils.validateWeight(
              _weightController.text,
              required: true,
            ) ==
            null;
  }

  bool _canSavePreferences(SettingsViewModel viewModel) {
    if (!_controllersInitialized || !viewModel.loaded) return false;
    if (!_hasPreferencesChanges(viewModel)) return false;
    return _arePreferencesValid();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, viewModel, child) {
        _initControllersIfNeeded(viewModel);

        final canSavePersonalInfo =
            !viewModel.savingPersonalInfo && _canSavePersonalInfo(viewModel);
        final canSavePreferences =
            !viewModel.savingPreferences && _canSavePreferences(viewModel);

        return SafeArea(
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AccountSettingsAppBar(),
            body: viewModel.loading && !viewModel.loaded
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 18.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionTitle(
                          title: AppStrings.personalInformation.tr(),
                        ),
                        SizedBox(height: 12.h),
                        Form(
                          key: _personalInfoFormKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: SettingsCard(
                            child: Column(
                              children: [
                                _buildEditableField(
                                  label: AppStrings.fullName.tr(),
                                  controller: _nameController,
                                  svgAsset: AppImages.pers,
                                  validator: ValidationUtils.validateFullName,
                                ),
                                SizedBox(height: 14.h),
                                _buildPhoneField(),
                                SizedBox(height: 12.h),
                                _buildReadOnlyField(
                                  label: AppStrings.emailAddress.tr(),
                                  value: _emailController.text,
                                  svgAsset: AppImages.email,
                                ),
                                SizedBox(height: 16.h),
                                GradientButton(
                                  text: viewModel.savingPersonalInfo
                                      ? AppStrings.saving.tr()
                                      : AppStrings.saveChanges.tr(),
                                  isLoading: viewModel.savingPersonalInfo,
                                  icon: SvgPicture.asset(
                                    AppImages.saved,
                                    width: 18.w,
                                    height: 18.h,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.white,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  onPressed: viewModel.savingPersonalInfo
                                      ? null
                                      : !canSavePersonalInfo
                                      ? null
                                      : () =>
                                            _controller.handleSavePersonalInfo(
                                              formKey: _personalInfoFormKey,
                                              name: _nameController.text,
                                              phone: _buildFullPhone(),
                                            ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                        SectionTitle(title: AppStrings.profilePreferences.tr()),
                        SizedBox(height: 12.h),
                        Form(
                          key: _preferencesFormKey,
                          child: SettingsCard(
                            child: Column(
                              children: [
                                _buildStepperField(
                                  label: AppStrings.ageYears.tr(),
                                  controller: _ageController,
                                  svgAsset: AppImages.caln,
                                  onIncrement: () => _incrementAge(),
                                  onDecrement: () => _decrementAge(),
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
                                      if (age == null) return oldValue;
                                      if (age > _maxAge) return oldValue;
                                      return newValue;
                                    }),
                                  ],
                                  onChanged: _handleAgeChanged,
                                  validator: (v) => ValidationUtils
                                      .validateAge(v, required: true),
                                  hintText: AppStrings.enterYourAge.tr(),
                                ),
                                SizedBox(height: 14.h),
                                _buildStepperField(
                                  label: AppStrings.weightKg.tr(),
                                  controller: _weightController,
                                  svgAsset: AppImages.weightt,
                                  onIncrement: () => _incrementWeight(),
                                  onDecrement: () => _decrementWeight(),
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
                                      if (weight == null) return oldValue;
                                      if (weight > _maxWeightKg) {
                                        return oldValue;
                                      }
                                      return newValue;
                                    }),
                                  ],
                                  onChanged: _handleWeightChanged,
                                  validator: (v) => ValidationUtils
                                      .validateWeight(v, required: true),
                                  hintText: AppStrings.enterYourWeight.tr(),
                                ),
                                SizedBox(height: 16.h),
                                GradientButton(
                                  text: viewModel.savingPreferences
                                      ? AppStrings.saving.tr()
                                      : AppStrings.savePreferences.tr(),
                                  isLoading: viewModel.savingPreferences,
                                  icon: SvgPicture.asset(
                                    AppImages.saved,
                                    width: 18.w,
                                    height: 18.h,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.white,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  onPressed: viewModel.savingPreferences
                                      ? null
                                      : !canSavePreferences
                                      ? null
                                      : () => _controller.handleSavePreferences(
                                          formKey: _preferencesFormKey,
                                          age: _ageController.text,
                                          weight: _weightController.text,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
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
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return AppStrings
                                          .pleaseEnterCurrentPassword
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
                                  validator: (v) =>
                                      ValidationUtils.validateNewPassword(
                                        currentPassword:
                                            _oldPassController.text,
                                        newPassword: v,
                                      ),
                                ),
                                SizedBox(height: 14.h),
                                PasswordFieldTile(
                                  controller: _confirmPassController,
                                  label: AppStrings.confirmPassword.tr(),
                                  hintText: AppStrings.enterPassword.tr(),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return AppStrings.pleaseConfirmNewPassword
                                          .tr();
                                    }
                                    if (v.trim() !=
                                        _newPassController.text.trim()) {
                                      return AppStrings.passwordsDoNotMatch
                                          .tr();
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 16.h),
                                GradientButton(
                                  text: viewModel.loading
                                      ? AppStrings.changing.tr()
                                      : AppStrings.changePassword.tr(),
                                  isLoading: viewModel.loading,
                                  onPressed: viewModel.loading
                                      ? null
                                      : () => _controller.handleChangePassword(
                                          formKey: _passwordFormKey,
                                          oldPassword: _oldPassController.text,
                                          newPassword: _newPassController.text,
                                          onSuccess: () {
                                            _oldPassController.clear();
                                            _newPassController.clear();
                                            _confirmPassController.clear();
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                        SectionTitle(
                          title: AppStrings.securityAndPreferences.tr(),
                        ),
                        SizedBox(height: 12.h),
                        SettingsCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              ToggleRow(
                                svgAsset: AppImages.bell,
                                iconBg: AppColors.lightYellowBg,
                                imageColor: AppColors.statusOrangeBrown,
                                title: AppStrings.notifications.tr(),
                                subtitle: AppStrings.receiveUpdatesAndAlerts
                                    .tr(),
                                value: viewModel.notificationSound,
                                onChanged: (v) => _handleNotificationSound(v),
                              ),
                              const CardDivider(),
                              NavRow(
                                svgAsset: AppImages.global,
                                iconBg: AppColors.lightGreenBg,
                                imageColor: AppColors.greenActive,
                                title: AppStrings.language.tr(),
                                subtitle: viewModel.languageLabel,
                                onTap: () => _handleLanguageTap(),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),
                        SectionTitle(title: AppStrings.dangerZone.tr()),
                        SizedBox(height: 12.h),
                        DangerZoneTile(
                          title: AppStrings.deleteAccount.tr(),
                          onTap: () => _controller.handleDeleteAccount(),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required String svgAsset,
    String? Function(String?)? validator,
  }) {
    return FormField<String>(
      initialValue: controller.text,
      validator: (_) => validator?.call(controller.text),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: field.hasError
                    ? AppColors.error
                    : AppColors.cardBorderGray,
              ),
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
                    onChanged: field.didChange,
                    decoration: const InputDecoration(border: InputBorder.none),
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
                  color: AppColors.error,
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
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.cardBorderGray),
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

  Widget _buildPhoneField() {
    return FormField<String>(
      initialValue: _buildFullPhone(),
      validator: (_) => _validatePhoneInput(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final maxLength = _selectedPhoneMaxLength();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.phoneNumber.tr(),
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              height: 52.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: field.hasError
                      ? AppColors.error
                      : AppColors.cardBorderGray,
                ),
              ),
              child: IntlPhoneField(
                controller: _phoneController,
                initialCountryCode: context.watch<SettingsViewModel>().isoCode,
                disableLengthCheck: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(maxLength),
                ],
                flagsButtonPadding: EdgeInsets.only(left: 4.w, right: 0.w),
                dropdownIconPosition: IconPosition.trailing,
                dropdownIcon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18.sp,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                dropdownTextStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (phone) {
                  field.didChange(phone.completeNumber);
                },
                onCountryChanged: (c) {
                  context.read<SettingsViewModel>().setPhonePrefix(
                    '+${c.dialCode}',
                    c.code,
                  );
                  field.didChange(_buildFullPhone());
                },
              ),
            ),
            if (field.hasError)
              Padding(
                padding: EdgeInsets.only(top: 6.h, left: 2.w),
                child: Text(
                  field.errorText ?? '',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStepperField({
    required String label,
    required TextEditingController controller,
    required String svgAsset,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    FocusNode? focusNode,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    String? hintText,
  }) {
    return FormField<String>(
      initialValue: controller.text,
      validator: (_) => validator?.call(controller.text),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              height: 52.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: field.hasError
                      ? AppColors.error
                      : AppColors.cardBorderGray,
                ),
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
                      focusNode: focusNode,
                      keyboardType: keyboardType,
                      inputFormatters: inputFormatters,
                      onTap: () => focusNode?.requestFocus(),
                      onChanged: (value) {
                        onChanged?.call(value);
                        field.didChange(controller.text);
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: hintText,
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textSecondary.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36.w,
                    child: focusNode == null
                        ? const SizedBox.shrink()
                        : ListenableBuilder(
                            listenable: focusNode,
                            builder: (context, child) {
                              final hasFocus = focusNode.hasFocus;
                              return AnimatedOpacity(
                                duration: const Duration(milliseconds: 160),
                                opacity: hasFocus ? 1.0 : 0.0,
                                child: IgnorePointer(
                                  ignoring: !hasFocus,
                                  child: child,
                                ),
                              );
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    onIncrement();
                                    field.didChange(controller.text);
                                    focusNode.requestFocus();
                                  },
                                  child: Icon(
                                    AppIcons.keyboardArrowUp,
                                    size: 20,
                                    color: AppColors.slateText,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    onDecrement();
                                    field.didChange(controller.text);
                                    focusNode.requestFocus();
                                  },
                                  child: Icon(
                                    AppIcons.keyboardArrowDown,
                                    size: 20,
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
            if (field.hasError)
              Padding(
                padding: EdgeInsets.only(top: 6.h, left: 2.w),
                child: Text(
                  field.errorText ?? '',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _incrementAge() {
    final current = int.tryParse(_ageController.text.trim()) ?? 0;
    final next = (current < _minAge)
        ? _minAge
        : (current + 1).clamp(_minAge, _maxAge);
    _ageController.text = next.toString();
    _ageController.selection = TextSelection.fromPosition(
      TextPosition(offset: _ageController.text.length),
    );
  }

  void _decrementAge() {
    final current = int.tryParse(_ageController.text.trim()) ?? _minAge;
    final next = (current - 1).clamp(_minAge, _maxAge);
    _ageController.text = next.toString();
    _ageController.selection = TextSelection.fromPosition(
      TextPosition(offset: _ageController.text.length),
    );
  }

  void _incrementWeight() {
    final current =
        double.tryParse(_weightController.text.trim()) ?? _minWeightKg;
    final next = (current + 1).clamp(_minWeightKg, _maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _weightController.selection = TextSelection.fromPosition(
      TextPosition(offset: _weightController.text.length),
    );
  }

  void _decrementWeight() {
    final current =
        double.tryParse(_weightController.text.trim()) ?? _minWeightKg;
    final next = (current - 1).clamp(_minWeightKg, _maxWeightKg);
    _weightController.text = next.toStringAsFixed((next % 1 == 0) ? 0 : 1);
    _weightController.selection = TextSelection.fromPosition(
      TextPosition(offset: _weightController.text.length),
    );
  }

  void _handleAgeChanged(String value) {
    if (value.isEmpty) return;

    final parsed = int.tryParse(value);
    if (parsed == null) return;

    if (parsed > _maxAge) {
      _ageController.text = _maxAge.toString();
      _ageController.selection = TextSelection.fromPosition(
        TextPosition(offset: _ageController.text.length),
      );
    }
  }

  void _handleWeightChanged(String value) {
    if (value.isEmpty) return;

    final parsed = double.tryParse(value);
    if (parsed == null) return;

    if (parsed > _maxWeightKg) {
      _weightController.text = _maxWeightKg.toStringAsFixed(0);
      _weightController.selection = TextSelection.fromPosition(
        TextPosition(offset: _weightController.text.length),
      );
    }
  }

  Future<void> _handleNotificationSound(bool v) async {
    final viewModel = context.read<SettingsViewModel>();
    viewModel.setNotificationSound(v);
    try {
      final notifProv = Provider.of<NotificationViewModel>(
        context,
        listen: false,
      );
      await notifProv.setPlaySound(v);
    } catch (_) {}
    if (v) {
      SystemSound.play(SystemSoundType.alert);
      await LocalNotificationService.showNotification(
        id: 'notif_sound_enabled',
        title: AppStrings.notificationsEnabled.tr(),
        body: AppStrings.hearSoundsForNotifications.tr(),
        playSound: true,
      );
    }
  }

  Future<void> _handleLanguageTap() async {
    final viewModel = context.read<SettingsViewModel>();
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const auth_language.LanguageSelectionScreen(),
      ),
    );
    if (selected != null) {
      final normalized = selected.trim().toLowerCase();
      final localeCode = normalized == 'ar' ? 'ar' : 'en';

      await viewModel.updateLanguage(localeCode);
      if (mounted) {
        await EasyLocalization.of(context)?.setLocale(Locale(localeCode));
      }
    }
  }
}
