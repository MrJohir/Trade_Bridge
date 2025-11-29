import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class ProductSize extends StatelessWidget {
  const ProductSize({
    super.key,
    required this.onTap,
    required this.size,
    required this.isSelected,
  });

  final VoidCallback onTap;
  final String size;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.only(right: 30.w, left: 30.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.black1F : AppColors.white1DC,

          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          size,
          style: getTextStyle(
            color: isSelected ? Colors.white : AppColors.black1F,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
