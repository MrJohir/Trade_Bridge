import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class ContactSupportTextFieldWidget extends StatelessWidget {
  final TextEditingController? controller;
  final String labelText;
  final String hintText;
  final String? Function(String?)? validator;
  final int maxLines;
  final double? height;

  const ContactSupportTextFieldWidget({
    super.key,
    this.controller,
    required this.labelText,
    required this.hintText,
    this.validator,
    this.maxLines = 1,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// label text
        Text(
          labelText,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF565656),
          ),
        ),
        SizedBox(height: 8.h),

        /// text field
        SizedBox(
          height: height ?? (maxLines > 1 ? 136.h : 60.h),
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            validator: validator,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF1A1A1A),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898A8E),
              ),
              filled: true,
              fillColor: const Color(0xFFE2E1DC),
              contentPadding: EdgeInsets.symmetric(
                vertical: maxLines > 1 ? 16.h : 18.h,
                horizontal: 16.w,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(maxLines > 1 ? 24.r : 84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(maxLines > 1 ? 24.r : 84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(maxLines > 1 ? 24.r : 84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(maxLines > 1 ? 24.r : 84.r),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(maxLines > 1 ? 24.r : 84.r),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
