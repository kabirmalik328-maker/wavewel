import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.chooseLanguage.tr()),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Consumer<SettingsViewModel>(
        builder: (context, settingsVm, child) {
          return Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'en',
                  groupValue: settingsVm.selectedLanguage,
                  title: Text(AppStrings.english.tr()),
                  onChanged: (v) {
                    if (v != null) {
                      settingsVm.updateLanguage(v);
                    }
                  },
                ),
                RadioListTile<String>(
                  value: 'ar',
                  groupValue: settingsVm.selectedLanguage,
                  title: Text(AppStrings.arabic.tr()),
                  onChanged: (v) {
                    if (v != null) {
                      settingsVm.updateLanguage(v);
                    }
                  },
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                    ),
                    onPressed: () {
                      Navigator.pop(context, settingsVm.selectedLanguage);
                    },
                    child: Text(AppStrings.next.tr()),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
    );
  }
}
