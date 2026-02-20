import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

import '../viewmodel/account_settings_provider.dart';

// widgets
import 'widgets/account_settings_app_bar.dart';
import 'widgets/section_title.dart';
import 'widgets/settings_card.dart';
import 'widgets/labeled_field_tile.dart';
import 'widgets/password_field_tile.dart';
import 'widgets/gradient_button.dart';
import 'widgets/toggle_row.dart';
import 'widgets/nav_row.dart';
import 'widgets/card_divider.dart';
import 'widgets/danger_zone_tile.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Load profile after first frame to avoid calling async in build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AccountSettingsProvider>();
      if (!provider.loaded && !provider.loading) provider.loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const AccountSettingsAppBar(),
        body: Consumer<AccountSettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PERSONAL INFORMATION
                  SectionTitle(title: AppStrings.personalInformation.tr()),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    child: Column(
                      children: [
                        LabeledFieldTile(
                          label: 'Full Name',
                          value: settingsProvider.userName,
                          svgAsset: AppImages.pers,
                        ),
                        SizedBox(height: 14.h),
                        LabeledFieldTile(
                          label: 'Phone Number',
                          value: settingsProvider.userPhone,
                          svgAsset: AppImages.phone,
                        ),
                        SizedBox(height: 16.h),
                        GradientButton(
                          text: 'Save Changes',
                          svgAsset: AppImages.saved,
                          onPressed: settingsProvider.loading
                              ? null
                              : () async {
                                  final nameController = TextEditingController(text: settingsProvider.userName);
                                  final phoneController = TextEditingController(text: settingsProvider.userPhone);
                                  final result = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Edit Personal Information'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                            controller: nameController,
                                            decoration: const InputDecoration(labelText: 'Full name'),
                                          ),
                                          TextField(
                                            controller: phoneController,
                                            decoration: const InputDecoration(labelText: 'Phone number'),
                                            keyboardType: TextInputType.phone,
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final ok = await settingsProvider.savePersonalInfo(
                                              name: nameController.text.trim(),
                                              phone: phoneController.text.trim(),
                                            );
                                            Navigator.pop(ctx, ok);
                                          },
                                          child: const Text('Save'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (result == true) {
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
                                  }
                                },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // PROFILE PREFERENCES
                  SectionTitle(title: 'PROFILE PREFERENCES'),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    child: Column(
                      children: [
                        LabeledFieldTile(
                          label: 'Age (years)',
                          value: 'Enter your age',
                          svgAsset: AppImages.caln,
                          isPlaceholder: true,
                        ),
                        SizedBox(height: 14.h),
                        LabeledFieldTile(
                          label: 'Weight (kg)',
                          value: 'Enter your weight',
                          svgAsset: AppImages.weightt,
                          isPlaceholder: true, 
                        ),
                        SizedBox(height: 16.h),
                        GradientButton(
                          text: 'Save Preferences',
                          svgAsset: AppImages.saved,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // CHANGE PASSWORD
                  SectionTitle(title: 'CHANGE PASSWORD'),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    child: Column(
                      children: [
                        PasswordFieldTile(controller: TextEditingController(), label: 'Old Password'),
                        SizedBox(height: 14.h),
                        PasswordFieldTile(controller: TextEditingController(), label: 'New Password'),
                        SizedBox(height: 14.h),
                        PasswordFieldTile(controller: TextEditingController(), label: 'Confirm Password'),
                        SizedBox(height: 16.h),
                        GradientButton(
                          text: 'Change Password',
                          svgAsset: AppImages.saved,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // SECURITY & PREFERENCES
                  SectionTitle(title: 'SECURITY & PREFERENCES'),
                  SizedBox(height: 12.h),
                  SettingsCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ToggleRow(
                          svgAsset: AppImages.lock,
                          iconBg: const Color(0xFFE7F0FF),
                          imageColor: const Color(0xFF155DFC),
                          title: 'Two-Factor Auth',
                          subtitle: 'Extra security for your account',
                          value: settingsProvider.twoFactorEnabled,
                          onChanged: (v) {
                            // settingsProvider.setTwoFactor(v);
                          },
                        ),
                        const CardDivider(),
                        ToggleRow(
                          svgAsset: AppImages.bell,
                          iconBg: const Color(0xFFFFF2D9),
                          imageColor: const Color(0xFFE17100),
                          title: 'Notifications',
                          subtitle: 'Receive updates and alerts',
                          value: true,
                          onChanged: (v) {},
                        ),
                        const CardDivider(),
                        NavRow(
                          svgAsset: AppImages.global,

                          iconBg: const Color(0xFFE8FFF2),
                          imageColor: const Color(0xFF20B26B),
                          title: 'Language',
                          subtitle: settingsProvider.selectedLanguage,
                          onTap: () {},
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
                    onTap: () {},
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
