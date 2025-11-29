import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

/// category selection widget for create promotion screen
class CategorySelectionWidget extends StatelessWidget {
  final List<String> categories;
  final Set<String> selectedCategories;
  final ValueChanged<String> onCategoryToggle;

  const CategorySelectionWidget({
    super.key,
    required this.categories,
    required this.selectedCategories,
    required this.onCategoryToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xffEBEBEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Categories',
            style: getTextStyle(
              fontSize: 16,
              color: const Color(0xff333333),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: categories.map(_buildCategoryChip).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final bool isSelected = selectedCategories.contains(category);

    return GestureDetector(
      onTap: () => onCategoryToggle(category),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : const Color(0xffFAFAF6),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor
                : const Color(0xffE2E1DC),
          ),
        ),
        child: Text(
          category,
          style: getTextStyle(
            fontSize: 14,
            color: isSelected ? AppColors.buttontext : const Color(0xff565656),
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
