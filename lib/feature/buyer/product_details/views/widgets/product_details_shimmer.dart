import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProductDetailsShimmer extends StatelessWidget {
  const ProductDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Image section shimmer
            Container(
              height: 418.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppSizes.szR20),
                  bottomRight: Radius.circular(AppSizes.szR20),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(AppSizes.szW16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product name shimmer
                  Container(
                    height: 24.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH8),

                  // Price shimmer
                  Container(
                    height: 20.h,
                    width: 120.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH12),

                  // Rating shimmer
                  Row(
                    children: [
                      Container(
                        height: 16.h,
                        width: 80.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR4),
                        ),
                      ),
                      SizedBox(width: AppSizes.szW8),
                      Container(
                        height: 16.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR4),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: AppSizes.szH20),

                  // Divider
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: Colors.white,
                  ),

                  SizedBox(height: AppSizes.szH24),

                  // Size selection shimmer
                  Container(
                    height: 16.h,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH12),

                  Row(
                    children: List.generate(
                      4,
                      (index) => Container(
                        margin: EdgeInsets.only(right: AppSizes.szW12),
                        height: 40.h,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR8),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH24),

                  // Color selection shimmer
                  Container(
                    height: 16.h,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH12),

                  Row(
                    children: List.generate(
                      5,
                      (index) => Container(
                        margin: EdgeInsets.only(right: AppSizes.szW12),
                        height: 32.h,
                        width: 32.w,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH24),

                  // Quantity selector shimmer
                  Row(
                    children: [
                      Container(
                        height: 16.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR4),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 40.h,
                        width: 120.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR20),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: AppSizes.szH24),

                  // Expandable sections shimmer
                  ...List.generate(
                    2,
                    (index) => Column(
                      children: [
                        Container(
                          height: 48.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.szR8),
                          ),
                        ),
                        SizedBox(height: AppSizes.szH16),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSizes.szH40),

                  // You might also like section shimmer
                  Container(
                    height: 20.h,
                    width: 150.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),

                  SizedBox(height: AppSizes.szH16),

                  SizedBox(
                    height: 200.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      itemBuilder: (context, index) => Container(
                        margin: EdgeInsets.only(right: AppSizes.szW12),
                        width: 150.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR12),
                        ),
                      ),
                    ),
                  ),

                  // Extra spacing for bottom buttons
                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
