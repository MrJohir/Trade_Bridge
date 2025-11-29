import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:shimmer/shimmer.dart';

class ProductDetailShimmer extends StatelessWidget {
  const ProductDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(bottom: 100.h),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 418.h, color: Colors.grey.shade300),
                  Padding(
                    padding: EdgeInsets.all(AppSizes.szW16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _line(width: double.infinity, height: 24.h),
                        SizedBox(height: AppSizes.szH16),
                        _roundedContainer(height: 48.h),
                        SizedBox(height: AppSizes.szH24),
                        _line(width: double.infinity, height: 1),
                        SizedBox(height: AppSizes.szH24),
                        _sectionTitle(),
                        SizedBox(height: AppSizes.szH12),
                        _chipRow(),
                        SizedBox(height: AppSizes.szH24),
                        _sectionTitle(),
                        SizedBox(height: AppSizes.szH12),
                        _chipRow(),
                        SizedBox(height: AppSizes.szH24),
                        _line(width: double.infinity, height: 18.h),
                        SizedBox(height: AppSizes.szH12),
                        _paragraphLines(),
                        SizedBox(height: AppSizes.szH16),
                        _line(width: double.infinity, height: 1),
                        SizedBox(height: AppSizes.szH16),
                        _line(width: double.infinity, height: 18.h),
                        SizedBox(height: AppSizes.szH12),
                        _paragraphLines(lines: 3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 50,
          left: AppSizes.szW16,
          right: AppSizes.szW16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_circleButton(), _circleButton()],
          ),
        ),
      ],
    );
  }

  Widget _line({required double width, required double height}) {
    return Container(width: width, height: height, color: Colors.white);
  }

  Widget _roundedContainer({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
    );
  }

  Widget _sectionTitle() {
    return Container(width: 150.w, height: 18.h, color: Colors.white);
  }

  Widget _chipRow() {
    return Wrap(
      spacing: AppSizes.szW12,
      runSpacing: AppSizes.szH12,
      children: List.generate(
        3,
        (_) => Container(
          width: 80.w,
          height: 32.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.szR12),
          ),
        ),
      ),
    );
  }

  Widget _paragraphLines({int lines = 4}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(
        lines,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: AppSizes.szH8),
          child: Container(
            width: index == lines - 1 ? 180.w : double.infinity,
            height: 12.h,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _circleButton() {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}
