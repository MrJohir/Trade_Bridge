import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class VariantSelectionWidget extends StatelessWidget {
  final List<String> variantImages;
  final List<String> selectedVariants;
  final Function(String) onVariantToggle;

  const VariantSelectionWidget({
    super.key,
    required this.variantImages,
    required this.selectedVariants,
    required this.onVariantToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Variants',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.black56,
          ),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          height: 87.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: variantImages.length,
            separatorBuilder: (_, __) => SizedBox(width: 20.w),
            itemBuilder: (context, index) {
              final variant = variantImages[index];
              final isSelected = selectedVariants.contains(variant);

              return GestureDetector(
                onTap: () => onVariantToggle(variant),
                child: Container(
                  width: 97.w,
                  height: 87.h,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? AppColors.red2A : Color(0xFFE5E5E5),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Container(
                      color: Colors.grey[300],
                      child: Center(
                        child: Icon(
                          Icons.image,
                          color: Colors.grey[600],
                          size: 30.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          width: double.infinity,
          height: 48.h,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Color(0xFFE5E5E5)),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Center(
            child: Icon(Icons.add, size: 24.sp, color: AppColors.black56),
          ),
        ),
      ],
    );
  }
}
