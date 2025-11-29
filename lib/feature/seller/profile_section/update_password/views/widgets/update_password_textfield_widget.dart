import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class UpdatePasswordTextFieldWidget extends StatelessWidget {
  final TextEditingController? controller;
  final String labelText;
  final String hintText;
  final bool obscureText;
  final VoidCallback? onSuffixIconTap;
  final String? Function(String?)? validator;

  const UpdatePasswordTextFieldWidget({
    super.key,
    this.controller,
    required this.labelText,
    this.hintText = '',
    this.obscureText = false,
    this.onSuffixIconTap,
    this.validator,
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

        /// password text field
        SizedBox(
          height: 60.h,
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            validator: validator,
            style: getTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A1A1A),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A1A),
              ),
              filled: true,
              fillColor: const Color(0xFFFAFAF6),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0xFF898989),
                  size: 24,
                ),
                onPressed: onSuffixIconTap,
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 18.h,
                horizontal: 16.w,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E1DC),
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84.r),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84.r),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
