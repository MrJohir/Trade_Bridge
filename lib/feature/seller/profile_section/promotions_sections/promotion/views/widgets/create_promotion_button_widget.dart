import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';

class CreatePromotionButtonWidget extends StatelessWidget {
  /// create promotion button widget
  const CreatePromotionButtonWidget({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 370.w,
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.brightYellow,
          borderRadius: BorderRadius.circular(62.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // add icon
            SvgPicture.asset(
              IconPath.svgAddIcon,
              width: 24.w,
              height: 24.h,
              // color: AppColors.darkTeal,
            ),
            SizedBox(width: 10.w),

            // button text
            Text(
              '+ Create new promotion',
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.darkTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
