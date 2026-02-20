import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/app_text_styles.dart';

class DrawerUserSection extends StatelessWidget {
  final String displayName;
  final String email;
  final String? avatarUrl;
  final String? afiaId;
  final String? afiaLabel;
  final VoidCallback? onShare;
  final VoidCallback? onCopy;
  final VoidCallback? onTap;

  const DrawerUserSection({
    super.key,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    this.afiaId,
    this.afiaLabel,
    this.onShare,
    this.onCopy,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.w),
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
                    if (afiaId != null) ...[
                      // SizedBox(height: 6.h),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              afiaId!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (onShare != null || onCopy != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (onCopy != null)
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints.tight(
                                      Size(30.w, 30.h),
                                    ),
                                    onPressed: onCopy,
                                    icon: Icon(
                                      Icons.copy,
                                      size: 16.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                if (onShare != null)
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints.tight(
                                      Size(30.w, 30.h),
                                    ),
                                    onPressed: onShare,
                                    icon: Icon(
                                      Icons.share,
                                      size: 18.sp,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ] else if (afiaLabel != null) ...[
                      // SizedBox(height: 6.h),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              afiaLabel!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (onShare != null || onCopy != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (onCopy != null)
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints.tight(
                                      Size(30.w, 30.h),
                                    ),
                                    onPressed: onCopy,
                                    icon: Icon(
                                      Icons.copy,
                                      size: 16.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                if (onShare != null)
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints.tight(
                                      Size(30.w, 30.h),
                                    ),
                                    onPressed: onShare,
                                    icon: Icon(
                                      Icons.share,
                                      size: 18.sp,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
