import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class CommonTextFeild extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final Widget? prefixIcon;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onSuffixIconTap;
  final String? Function(String?)? validator;
  final String? errorText;
  final TextInputType keyboardType;
  final int maxlines;
  final double? redius;
  final Color? fillColor;

  const CommonTextFeild({
    super.key,
    this.controller,
    this.hintText,
    this.prefixIcon,
    this.isPassword = false,
    this.obscureText = false,
    this.onSuffixIconTap,
    this.validator,
  this.errorText,
    this.keyboardType = TextInputType.text,
    this.maxlines = 1,
    this.redius,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // height: 60,
      child: TextFormField(
        controller: controller,
        maxLines: maxlines, // This now works properly

        keyboardType: keyboardType,
        obscureText: isPassword ? obscureText : false,
        validator: validator,
        style: getTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF898989),
        ),
        decoration: InputDecoration(
          hintText: hintText,

          hintStyle: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898989),
          ),
          filled: true,
          fillColor: fillColor ?? Color(0xFFFAFAF6),
          prefixIcon: prefixIcon,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    color: const Color(0xFF898989),
                  ),
                  onPressed: onSuffixIconTap,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 16,
          ),
          // If an explicit errorText is provided, show it. This helps when
          // validation is handled externally via controllers and reactive
          // error strings.
          errorText: errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(redius ?? 84),
            borderSide: BorderSide(color: AppColors.white1DC, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(redius ?? 84),
            borderSide: const BorderSide(color: AppColors.white1DC, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(redius ?? 84),
            borderSide: const BorderSide(color: AppColors.white1DC, width: 1),
          ),
        ),
      ),
    );
  }
}
