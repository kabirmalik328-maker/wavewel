import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import 'round_back_button.dart';

class AccountSettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AccountSettingsAppBar({super.key});

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + 12.h);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: BoxDecoration(
        color: Colors.white,
         boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 3,
              spreadRadius: 0,
            ),
          ],
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: RoundBackButton(onTap: () => Navigator.pop(context)),
          ),
          Expanded(
            child: Center(
              child: Text(
                AppStrings.accountSettings.tr(),
                style: AppTextStyles.heading3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          SizedBox(width: 64.w), // same width as leading to balance row
        ],
      ),
    );
  }
}
