import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/app_text_styles.dart';

class SignUpAgreementDialog extends StatefulWidget {
  final VoidCallback onAgree;

  const SignUpAgreementDialog({
    super.key,
    required this.onAgree,
  });

  @override
  State<SignUpAgreementDialog> createState() => _SignUpAgreementDialogState();
}

class _SignUpAgreementDialogState extends State<SignUpAgreementDialog> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: 760.w, maxHeight: 0.85.sh),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 16.h, 10.w, 12.h),
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.signInGradientStart.withOpacity(0.1),
                          AppColors.signInGradientEnd.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        AppImages.docs,
                        width: 18.w,
                        height: 18.h,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryGreen,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      AppStrings.firstRegistrationConsent.tr(),
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: AppColors.borderLight),
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                thickness: 6.w,
                radius: Radius.circular(12.r),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _H1(AppStrings.privacy_notice_title.tr()),
                      SizedBox(height: 14.h),
                      _H2(AppStrings.privacy_purpose_identity.tr()),
                      SizedBox(height: 8.h),
                      _P(AppStrings.privacy_paragraph_intro.tr()),
                      SizedBox(height: 16.h),
                      _H2(AppStrings.privacy_types_of_personal_data.tr()),
                      SizedBox(height: 8.h),
                      _P(
                        AppStrings.privacy_acknowledge_processing_intro.tr(),
                      ),
                      SizedBox(height: 10.h),
                      _Bullets([
                        AppStrings.privacy_bullet_basic_id.tr(),
                        AppStrings.privacy_bullet_wellness_data.tr(),
                        AppStrings.privacy_bullet_usage_data.tr(),
                      ]),
                      SizedBox(height: 18.h),
                      _H2(AppStrings.privacy_processing_and_parties.tr()),
                      SizedBox(height: 8.h),
                      _P(
                        AppStrings.privacy_processing_i_understand_intro.tr(),
                      ),
                      SizedBox(height: 10.h),
                      _Bullets([
                        AppStrings.privacy_processing_bullet1.tr(),
                        AppStrings.privacy_processing_bullet2.tr(),
                        AppStrings.privacy_processing_bullet3.tr(),
                      ]),
                      SizedBox(height: 18.h),
                      _H2(AppStrings.privacy_storage_location.tr()),
                      SizedBox(height: 8.h),
                      _P(AppStrings.privacy_storage_paragraph.tr()),
                      SizedBox(height: 18.h),
                      _H2(AppStrings.privacy_purpose_limitation.tr()),
                      SizedBox(height: 8.h),
                      _P(AppStrings.privacy_purpose_used_for.tr()),
                      SizedBox(height: 10.h),
                      _Bullets([
                        AppStrings.privacy_purpose_bullet1.tr(),
                        AppStrings.privacy_purpose_bullet2.tr(),
                        AppStrings.privacy_purpose_bullet3.tr(),
                      ]),
                      SizedBox(height: 10.h),
                      _P(AppStrings.privacy_data_will_not_be_used.tr()),
                      SizedBox(height: 18.h),
                      _H2(AppStrings.privacy_data_subject_rights.tr()),
                      SizedBox(height: 8.h),
                      _P(AppStrings.privacy_rights_intro.tr()),
                      SizedBox(height: 10.h),
                      _Bullets([
                        AppStrings.privacy_rights_bullet1.tr(),
                        AppStrings.privacy_rights_bullet2.tr(),
                        AppStrings.privacy_rights_bullet3.tr(),
                        AppStrings.privacy_rights_bullet4.tr(),
                      ]),
                      SizedBox(height: 18.h),
                      _H2(AppStrings.privacy_compliance_marketing.tr()),
                      SizedBox(height: 8.h),
                      _P(AppStrings.privacy_compliance_paragraph1.tr()),
                      SizedBox(height: 10.h),
                      _P(AppStrings.privacy_compliance_paragraph2.tr()),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, thickness: 1, color: AppColors.borderLight),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 18.h),
              child: SizedBox(
                width: double.infinity,
                height: 56.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.signInGradient,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: () {
                      widget.onAgree();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      AppStrings.agree.tr(),
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _H1 extends StatelessWidget {
  final String text;

  const _H1(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.sectionHeader.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 20.sp,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _H2 extends StatelessWidget {
  final String text;

  const _H2(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.sectionHeader.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 18.sp,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _P extends StatelessWidget {
  final String text;

  const _P(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.bodySmall.copyWith(
        color: AppColors.textSecondary,
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 1.7,
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;

  const _Bullets(this.items);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (t) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 6.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      t,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}