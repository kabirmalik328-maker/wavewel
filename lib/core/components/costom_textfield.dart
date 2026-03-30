import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../viewmodel/password_visibility_provider.dart';

class AppTextField extends StatelessWidget {
  final String hint;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const AppTextField({
    super.key,
    required this.hint,
    this.obscure = false,
    this.controller,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.inputHint,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.underline, width: 1.w),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.textPrimary, width: 1.2.w),
        ),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 10.h),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class PasswordField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;

  const PasswordField({
    super.key,
    this.hint = AppStrings.password,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PasswordVisibilityProvider(),
      child: Consumer<PasswordVisibilityProvider>(
        builder: (context, provider, child) {
          return AppTextField(
            controller: controller,
            hint: hint.tr(),
            obscure: provider.obscure,
            suffixIcon: IconButton(
              icon: Icon(
                provider.obscure
                    ? AppIcons.visibilityOffOutlined
                    : AppIcons.visibilityOutlined,
                size: 20.sp,
                color: AppColors.textHint,
              ),
              onPressed: provider.toggle,
            ),
          );
        },
      ),
    );
  }
}
