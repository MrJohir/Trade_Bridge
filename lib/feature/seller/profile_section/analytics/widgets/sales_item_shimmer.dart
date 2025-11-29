import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class SalesItemShimmer extends StatelessWidget {
  const SalesItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Colors.grey.shade300;
    final highlight = Colors.grey.shade100;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Container(
          padding: EdgeInsets.all(10.h),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.white1DC),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Promotion name skeleton
                  Container(
                    height: 16.h,
                    width: 120.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  // Status badge skeleton
                  Container(
                    height: 26.h,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                  ),
                ],
              ),
              5.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Date range skeleton
                  Container(
                    height: 12.h,
                    width: 80.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  // Price skeleton
                  Container(
                    height: 16.h,
                    width: 50.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}