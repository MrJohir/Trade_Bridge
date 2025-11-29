import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';

class ProfileInfoCard extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String? avatarUrl;
  final VoidCallback? onEditTap;

  const ProfileInfoCard({
    super.key,
    required this.userName,
    required this.userEmail,
    this.avatarUrl,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 41.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: AppColors.greyText.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: avatarUrl ?? '',
                width: 41.w,
                height: 41.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Image.asset(
                  ImagePath.userAvatar,
                  width: 41.w,
                  height: 41.h,
                  fit: BoxFit.cover,
                ),
                errorWidget: (context, url, error) => Image.asset(
                  ImagePath.userAvatar,
                  width: 41.w,
                  height: 41.h,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  userName,
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  userEmail,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),

          // Edit button
          GestureDetector(
            onTap: onEditTap,
            child: Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: SvgIconHelper.buildIconWithTap(
                assetPath: IconPath.editIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
