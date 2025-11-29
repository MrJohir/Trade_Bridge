import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class CommonSearchBar extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final IconData? prefixIcon;
  final double width;
  final double height;

  const CommonSearchBar({
    super.key,
    this.hintText = "Search anything...",
    this.controller,
    this.onChanged,
    this.onTap,
    this.prefixIcon,
    this.width = 370,
    this.height = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width.w,
      height: height.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: ShapeDecoration(
        color: const Color(0xFFFDFDFB),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32.r),
        ),
        shadows: [
          BoxShadow(
            color: const Color(0x0F0D0A2C),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          /// Optional prefix icon
          if (prefixIcon != null)
            Icon(prefixIcon, color: const Color(0xFF898A8E), size: 22.sp),
          if (prefixIcon != null) 8.horizontalSpace,

          /// TextField for input
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onTap: onTap,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textColor,
                height: 1.5,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF898A8E),
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
