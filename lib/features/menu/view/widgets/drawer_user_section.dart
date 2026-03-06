import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_images.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_text_styles.dart';

class DrawerUserSection extends StatelessWidget {
  final String displayName;
  final String email;
  final String? avatarUrl;
  final String? afiaId;
  final String? sahhaId;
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
    this.sahhaId,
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
                width: 68.w,
                height: 68.h,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.10),
                  shape: BoxShape.circle,
                   boxShadow: [
          BoxShadow(
            color: AppColors.stableGreen.withOpacity(0.18),
            blurRadius: 20,
            spreadRadius: 4,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x40000000), // #000000 at 25% opacity
            offset: const Offset(0, 12),
            blurRadius: 30,
            spreadRadius: -6,
          ),
        ],
                ),
                child: Center(
                  child: Builder(
                    builder: (_) {
                      final url = avatarUrl?.trim();
                      if (url != null && url.isNotEmpty) {
                        return ClipOval(
                            child: Image.network(
                            url,
                            width: 62.w,
                            height: 62.h,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => SvgPicture.asset(
                              AppImages.pers,
                              width: 24.w,
                              height: 24.h,
                              colorFilter: const ColorFilter.mode(AppColors.primaryGreen, BlendMode.srcIn),
                            ),
                          ),
                        );
                      }

                      return SvgPicture.asset(
                        AppImages.pers,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(AppColors.primaryGreen, BlendMode.srcIn),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: AppTextStyles.drawerUserName,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.h),
                    Text(
                      email,
                      style: AppTextStyles.drawerUserEmail,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Profile ID display commented out as requested
                    if (afiaId != null) ...[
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
                    ],
                    // if (sahhaId != null) ...[
                    //   Row(
                    //     children: [
                    //       Expanded(
                    //         child: Text(
                    //           sahhaId!,
                    //           style: AppTextStyles.bodySmall.copyWith(
                    //             color: AppColors.textSecondary,
                    //             fontSize: 12.sp,
                    //           ),
                    //           overflow: TextOverflow.ellipsis,
                    //         ),
                    //       ),
                    //       IconButton(
                    //         padding: EdgeInsets.zero,
                    //         constraints: BoxConstraints.tight(
                    //           Size(30.w, 30.h),
                    //         ),
                    //         onPressed: () async {
                    //           await Clipboard.setData(ClipboardData(text: sahhaId!));
                    //           if (context.mounted) {
                    //             ScaffoldMessenger.of(context).showSnackBar(
                    //               SnackBar(content: Text(AppStrings.healthIdCopied.tr())),
                    //             );
                    //           }
                    //         },
                    //         icon: Icon(
                    //           Icons.copy,
                    //           size: 16.sp,
                    //           color: AppColors.textSecondary,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ] else if (afiaLabel != null) ...[
                    //   Row(
                    //     children: [
                    //       Expanded(
                    //         child: Text(
                    //           afiaLabel!,
                    //           style: AppTextStyles.bodySmall.copyWith(
                    //             color: AppColors.textSecondary,
                    //             fontSize: 12.sp,
                    //           ),
                    //           overflow: TextOverflow.ellipsis,
                    //         ),
                    //       ),
                    //       if (onShare != null || onCopy != null)
                    //         Row(
                    //           mainAxisSize: MainAxisSize.min,
                    //           children: [
                    //             if (onCopy != null)
                    //               IconButton(
                    //                 padding: EdgeInsets.zero,
                    //                 constraints: BoxConstraints.tight(
                    //                   Size(30.w, 30.h),
                    //                 ),
                    //                 onPressed: onCopy,
                    //                 icon: Icon(
                    //                   Icons.copy,
                    //                   size: 16.sp,
                    //                   color: AppColors.textSecondary,
                    //                 ),
                    //               ),
                    //             if (onShare != null)
                    //               IconButton(
                    //                 padding: EdgeInsets.zero,
                    //                 constraints: BoxConstraints.tight(
                    //                   Size(30.w, 30.h),
                    //                 ),
                    //                 onPressed: onShare,
                    //                 icon: Icon(
                    //                   Icons.share,
                    //                   size: 18.sp,
                    //                   color: AppColors.primaryBlue,
                    //                 ),
                    //               ),
                    //           ],
                    //         ),
                    //     ],
                    //   ),
                    // ],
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
