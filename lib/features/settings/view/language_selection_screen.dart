import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selected = AppStrings.english.tr();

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
              value: AppStrings.english.tr(),
              groupValue: _selected,
              title: Text(AppStrings.english.tr()),
              onChanged: (v) => setState(() => _selected = v!),
            ),
            RadioListTile<String>(
              value: 'Urdu',
              groupValue: _selected,
              title: Text(AppStrings.urdu.tr()),
              onChanged: (v) => setState(() => _selected = v!),
            ),
            RadioListTile<String>(
              value: AppStrings.arabic.tr(),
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
