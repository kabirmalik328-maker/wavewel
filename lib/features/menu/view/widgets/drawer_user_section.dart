import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/app_text_styles.dart';

class DrawerUserSection extends StatelessWidget {
  final String displayName;
  final String email;
  final String? avatarUrl;

  const DrawerUserSection({
    super.key,
    required this.displayName,
    required this.email,
    this.avatarUrl, required Null Function() onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Builder(
                builder: (_) {
                  final url = avatarUrl?.trim();
                  if (url != null && url.isNotEmpty) {
                    return ClipOval(
                      child: Image.network(
                        url,
                        width: 48.w,
                        height: 48.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          AppIcons.person,
                          color: AppColors.primaryGreen,
                          size: 24.sp,
                        ),
                      ),
                    );
                  }

                  return Icon(
                    AppIcons.person,
                    color: AppColors.primaryGreen,
                    size: 24.sp,
                  );
                },
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: AppTextStyles.drawerUserName,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  email,
                  style: AppTextStyles.drawerUserEmail,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}