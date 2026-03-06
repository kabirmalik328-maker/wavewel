import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class PasswordFieldTile extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  
  const PasswordFieldTile({
    super.key, 
    required this.label, 
    required this.controller, 
    this.keyboardType,
    this.validator,
  });

  @override
  State<PasswordFieldTile> createState() => _PasswordFieldTileState();
}

class _PasswordFieldTileState extends State<PasswordFieldTile> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.bodyMedium.copyWith(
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
                colorFilter: const ColorFilter.mode(AppColors.textSecondary, BlendMode.srcIn),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextFormField(
                  controller: widget.controller,
                  keyboardType: widget.keyboardType,
                  obscureText: _obscure,
                  validator: widget.validator,
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20.sp, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}