import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

/// custom text field widget for create promotion screen
class PromotionTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final TextInputType keyboardType;
  final int maxLines;

  const PromotionTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.isReadOnly = false,
    this.onTap,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            color: const Color(0xff565656),
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: maxLines == 1 ? 60.h : null,
          constraints: maxLines > 1 ? BoxConstraints(minHeight: 117.h) : null,
          decoration: BoxDecoration(
            color: maxLines == 1 ? const Color(0xffFAFAF6) : Colors.white,
            borderRadius: BorderRadius.circular(maxLines == 1 ? 84.r : 12.r),
            border: Border.all(
              color: maxLines == 1
                  ? const Color(0xffE2E1DC)
                  : const Color(0xffEBEBEB),
            ),
          ),
          child: TextField(
            controller: controller,
            readOnly: isReadOnly,
            onTap: onTap,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: getTextStyle(
              fontSize: 14,
              color: AppColors.textColor,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: getTextStyle(
                fontSize: 14,
                color: const Color(0xff898A8E),
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: maxLines == 1 ? 16.w : 12.w,
                vertical: maxLines == 1 ? 20.h : 12.h,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
