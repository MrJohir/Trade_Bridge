// order_placed.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class OrderPlacedWidgets extends StatelessWidget {
  const OrderPlacedWidgets({
    super.key,
    required this.title,
    required this.dateTime,
    this.description,
    this.icon = Icons.check,
    this.iconBackgroundColor,
  });

  final String title;
  final String dateTime;
  final String? description;
  final IconData? icon;
  final Color? iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // circle icon
        Container(
          height: 32.w,
          width: 32.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: iconBackgroundColor ?? AppColors.green,
          ),
          child: Icon(icon, color: AppColors.backgroundColor, size: 18.h),
        ),
        20.horizontalSpace,

        // details
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: getTextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.black1F,
              ),
            ),
            10.verticalSpace,
            Text(
              dateTime,
              style: getTextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.gray66,
              ),
            ),
            if (description != null) ...[
              10.verticalSpace,
              SizedBox(
                width: Get.width - 150.w,
                child: Text(
                  description!,
                  style: getTextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.gray66,
                  ),
                  maxLines: 2,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
