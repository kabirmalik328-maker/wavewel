import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/view/language_selection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../../core/services/local_notification_service.dart';
import '../../notifications/viewmodel/notification_provider.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/profile/view/widgets/delete_confirm_dialog.dart';
import '../../../core/config/app_routes.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

import '../viewmodel/account_settings_provider.dart';
import '../../../core/services/notification_service.dart';


import 'widgets/account_settings_app_bar.dart';
import 'widgets/section_title.dart';
import 'widgets/settings_card.dart';
import 'widgets/password_field_tile.dart';
import 'widgets/gradient_button.dart';
import 'widgets/toggle_row.dart';
import 'widgets/nav_row.dart';
import 'widgets/card_divider.dart';
import 'widgets/danger_zone_tile.dart';
import 'package:flutter_svg/svg.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _personalInfoFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
              SvgPicture.asset(svgAsset, width: 20.w, height: 20.h, colorFilter: ColorFilter.mode(AppColors.textSecondary, BlendMode.srcIn)),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  decoration: InputDecoration(border: InputBorder.none, hintText: placeholder ?? ''),
                ),
              ),
            ],
          ),
        ),
      ],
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
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
              SvgPicture.asset(svgAsset, width: 20.w, height: 20.h, colorFilter: ColorFilter.mode(AppColors.textSecondary, BlendMode.srcIn)),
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

  void _initControllersIfNeeded(AccountSettingsProvider provider) {
    if (!_controllersInitialized) {
      _controllersInitialized = true;
    }
    // Always sync controllers with provider state
    if (_nameController.text != provider.userName) {
      _nameController.text = provider.userName;
    }
    if (_phoneController.text != provider.userPhone) {
      _phoneController.text = provider.userPhone;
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
                          ),
                          SizedBox(height: 14.h),
                          _buildEditableField(
                            label: AppStrings.phone.tr(),
                            controller: _phoneController,
                            svgAsset: AppImages.phone,
                            keyboardType: TextInputType.phone,
                          ),
                          SizedBox(height: 12.h),
                        _buildReadOnlyField(
                          label: AppStrings.email.tr(),
                          value: _emailController.text,
                          svgAsset: AppImages.email,
                        ),
                        SizedBox(height: 16.h),

                        
                        GradientButton(
                          text: AppStrings.save.tr(),
                          svgAsset: AppImages.saved,
                          onPressed: settingsProvider.loading
                              ? null
                              : () async {
                                  // Validate form before saving
                                  if (!_personalInfoFormKey.currentState!.validate()) {
                                    return;
                                  }
                                  
                                  final newName = _nameController.text.trim();
                                  final newPhone = _phoneController.text.trim();

                                  final effectiveName = newName.isEmpty ? settingsProvider.userName : newName;
                                  final effectivePhone = newPhone.isEmpty ? settingsProvider.userPhone : newPhone;
                                  if (effectiveName == settingsProvider.userName && effectivePhone == settingsProvider.userPhone) {
                                    if (context.mounted) NotificationService.show(context, AppStrings.noChangesToSave.tr());
                                    return;
                                  }
                                  if ((effectiveName).isEmpty && (effectivePhone).isEmpty) {
                                    if (context.mounted) NotificationService.show(context, AppStrings.provideNameOrPhone.tr());
                                    return;
                                  }

                                  final ok = await settingsProvider.savePersonalInfo(
                                    name: effectiveName,
                                    phone: effectivePhone,
                                  );
                                  if (ok && context.mounted) NotificationService.show(context, AppStrings.profileUpdated.tr(), backgroundColor: AppColors.primaryGreen);
                                },
                        ),
                      ],
                    ),
                  ),
                ),

                  SizedBox(height: 18.h),

                  
                  SectionTitle(title: 'PROFILE PREFERENCES'),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    child: Column(
                      children: [
                        _buildEditableField(
                          label: AppStrings.age.tr(),
                          controller: _ageController,
                          svgAsset: AppImages.caln,
                          keyboardType: TextInputType.number,
                          placeholder: 'Enter your age',
                        ),
                        SizedBox(height: 14.h),
                        _buildEditableField(
                          label: AppStrings.weight.tr(),
                          controller: _weightController,
                          svgAsset: AppImages.weightt,
                          keyboardType: TextInputType.number,
                          placeholder: 'Enter your weight',
                        ),
                        SizedBox(height: 16.h),
                        GradientButton(
                          text: AppStrings.save.tr(),
                          svgAsset: AppImages.saved,
                          onPressed: settingsProvider.loading
                              ? null
                              : () async {
                                  final newAge = _ageController.text.trim();
                                  final newWeight = _weightController.text.trim();

                                  final effectiveAge = newAge.isEmpty ? settingsProvider.age : newAge;
                                  final effectiveWeight = newWeight.isEmpty ? settingsProvider.weight : newWeight;

                                    if (effectiveAge == settingsProvider.age && effectiveWeight == settingsProvider.weight) {
                                    if (context.mounted) NotificationService.show(context, AppStrings.noChangesToSave.tr());
                                    return;
                                  }

                                  final ok = await settingsProvider.savePreferences(
                                    age: effectiveAge,
                                    weight: effectiveWeight,
                                  );
                                  if (ok && context.mounted) NotificationService.show(context, AppStrings.preferencesSaved.tr(), backgroundColor: AppColors.primaryGreen);
                                },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  
                  SectionTitle(title: 'CHANGE PASSWORD'),
                  SizedBox(height: 12.h),
                  Form(
                    key: _passwordFormKey,
                    child: SettingsCard(
                      child: Column(
                        children: [
                          PasswordFieldTile(
                            controller: _oldPassController, 
                            label: AppStrings.password.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your current password';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),
                          PasswordFieldTile(
                            controller: _newPassController, 
                            label: AppStrings.newPassword.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a new password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 14.h),
                          PasswordFieldTile(
                            controller: _confirmPassController, 
                            label: AppStrings.confirmPassword.tr(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please confirm your new password';
                              }
                              if (value != _newPassController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          GradientButton(
                            text: AppStrings.changePassword.tr(),
                            svgAsset: AppImages.saved,
                            onPressed: settingsProvider.loading
                                ? null
                                : () async {
                                  // Validate form before changing password
                                  if (!_passwordFormKey.currentState!.validate()) {
                                    return;
                                  }
                                  
                                  final oldPass = _oldPassController.text.trim();
                                  final newPass = _newPassController.text.trim();
                                  final confirm = _confirmPassController.text.trim();

                                  if (newPass.isEmpty || oldPass.isEmpty) {
                                    if (context.mounted) NotificationService.show(context, AppStrings.enterCurrentAndNewPassword.tr());
                                    return;
                                  }

                                  if (newPass != confirm) {
                                    if (context.mounted) NotificationService.show(context, AppStrings.passwordsDoNotMatch.tr());
                                    return;
                                  }
                                  final res = await settingsProvider.changePassword(oldPassword: oldPass, newPassword: newPass);
                                  if (res && context.mounted) NotificationService.show(context, AppStrings.passwordUpdated.tr(), backgroundColor: AppColors.primaryGreen);
                                  if (!res && context.mounted) NotificationService.show(context, AppStrings.unexpectedError.tr());
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              
                  SizedBox(height: 18.h),

                  
                  SectionTitle(title: 'SECURITY & PREFERENCES'),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        // Two-Factor Auth - Commented out as requested
                        // ToggleRow(
                        //   svgAsset: AppImages.lock,
                        //   iconBg: const Color(0xFFE7F0FF),
                        //   imageColor: const Color(0xFF155DFC),
                        //   title: 'Two-Factor Auth',
                        //   subtitle: 'Extra security for your account',
                        //   value: settingsProvider.twoFactorEnabled,
                        //   onChanged: (v) {
                        //     settingsProvider.toggleTwoFactor();
                        //   },
                        // ),
                        // const CardDivider(),
                        ToggleRow(
                          svgAsset: AppImages.bell,
                          iconBg: const Color(0xFFFFF2D9),
                          imageColor: AppColors.statusOrangeBrown,
                          title: 'Notification Sound',
                          subtitle: 'Play sound for incoming notifications',
                          value: settingsProvider.notificationSound,
                          onChanged: (v) async {
                            settingsProvider.setNotificationSound(v);
                            
                            
                            try {
                              final notifProv = Provider.of<NotificationProvider>(context, listen: false);
                              await notifProv.setPlaySound(v);
                            } catch (_) {}
                            
                            if (v) {
                              try {
                                SystemSound.play(SystemSoundType.alert);
                              } catch (_) {}
                              try {
                                await LocalNotificationService.showNotification(
                                  id: 'notif_sound_enabled',
                                  title: 'Notifications enabled',
                                  body: 'You will hear sounds for new notifications',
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
                            final selected = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()));
                            if (selected != null) {
                              settingsProvider.updateLanguage(selected);
                              final code = selected.toLowerCase();
                              if (code == 'ur' || code == 'urdu') {
                                await EasyLocalization.of(context)?.setLocale(const Locale('ur'));
                              } else if (code == 'ar' || code == 'arabic') {
                                await EasyLocalization.of(context)?.setLocale(const Locale('ar'));
                              } else {
                                await EasyLocalization.of(context)?.setLocale(const Locale('en'));
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  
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
                            Navigator.of(ctx).pop();
                            final ok = await settingsProvider.deleteAccount();
                              if (ok) {
                              try {
                                final auth = context.read<AuthProvider>();
                                await auth.signOut();
                              } catch (_) {}
                              if (context.mounted) {
                                NotificationService.show(context, AppStrings.accountDeletedSignedOut.tr());
                                context.go(AppRoutes.signin);
                              }
                            } else {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.unexpectedError.tr())));
                            }
                          },
                          onCancel: () {
                            Navigator.of(ctx).pop();
                          },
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
