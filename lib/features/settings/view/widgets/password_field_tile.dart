import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class PasswordFieldTile extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? hintText;

  const PasswordFieldTile({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<_PasswordFieldViewModel>(
      create: (_) => _PasswordFieldViewModel(),
      child: Consumer<_PasswordFieldViewModel>(
        builder: (context, model, child) {
          return FormField<String>(
            initialValue: controller.text,
            validator: validator,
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
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColors.cardBorderGray),
                    color: AppColors.white,
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.lock,
                        width: 20.w,
                        height: 20.h,
                        colorFilter: const ColorFilter.mode(
                          AppColors.textSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: keyboardType,
                          obscureText: model.obscure,
                          onChanged: field.didChange,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: hintText,
                            hintStyle: AppTextStyles.inputHint,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: model.toggleObscure,
                        icon: Icon(
                          model.obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20.sp,
                          color: AppColors.textSecondary,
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
        },
      ),
    );
  }
}

class _PasswordFieldViewModel extends ChangeNotifier {
  bool _obscure = true;

  bool get obscure => _obscure;

  void toggleObscure() {
    _obscure = !_obscure;
    notifyListeners();
  }
}
