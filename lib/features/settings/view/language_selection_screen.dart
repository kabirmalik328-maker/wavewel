import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:provider/provider.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = context.read<SettingsViewModel>().selectedLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.chooseLanguage.tr()),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            RadioListTile<String>(
              value: 'en',
              groupValue: _selected,
              title: Text(AppStrings.english.tr()),
              onChanged: (v) => setState(() => _selected = v!),
            ),
            RadioListTile<String>(
              value: 'ur',
              groupValue: _selected,
              title: Text(AppStrings.urdu.tr()),
              onChanged: (v) => setState(() => _selected = v!),
            ),
            RadioListTile<String>(
              value: 'ar',
              groupValue: _selected,
              title: Text(AppStrings.arabic.tr()),
              onChanged: (v) => setState(() => _selected = v!),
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
                  Navigator.pop(context, _selected);
                },
                child: Text(AppStrings.next.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
