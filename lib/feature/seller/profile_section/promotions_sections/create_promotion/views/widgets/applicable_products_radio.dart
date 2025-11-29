import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

/// radio button widget for applicable products selection
class ApplicableProductsRadio extends StatelessWidget {
  final String selectedValue;
  final Function(String) onChanged;

  const ApplicableProductsRadio({
    super.key,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Applicable Products',
          style: getTextStyle(
            fontSize: 18,
            color: const Color(0xff484848),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 20.h),
        _buildRadioOption('All Products', 'allProducts'),
        SizedBox(height: 12.h),
        _buildRadioOption('Specific Products', 'specificProducts'),
        SizedBox(height: 12.h),
        _buildRadioOption('Products Categories', 'productCategories'),
      ],
    );
  }

  Widget _buildRadioOption(String title, String value) {
    final bool isSelected = selectedValue == value;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: Row(
        children: [
          Container(
            width: 24.w,
            height: 24.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xff0C4651)
                    : const Color(0xffE0E0E1),
                width: isSelected ? 2 : 1,
              ),
              color: Colors.transparent,
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 14.w,
                      height: 14.h,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xff0C4651),
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 12.w),
          Text(
            title,
            style: getTextStyle(
              fontSize: 16,
              color: const Color(0xff565656),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
