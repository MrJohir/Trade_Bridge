import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class StoreDescriptionTextFieldWidget extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final int maxLines;
  final double? height;

  const StoreDescriptionTextFieldWidget({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.maxLines = 5,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // label
        Text(
          label,
          style: getTextStyle(
            fontSize: AppSizes.font14,
            fontWeight: FontWeight.w400,
            color: AppColors.black56,
            letterSpacing: -0.28,
            height: 1.5,
          ),
        ),

        SizedBox(height: AppSizes.szH8),

        // multi-line text field
        SizedBox(
          height: height ?? 158,
          child: TextFormField(
            controller: controller,
            validator: validator,
            maxLines: maxLines,
            textAlignVertical: TextAlignVertical.top,
            style: getTextStyle(
              fontSize: AppSizes.font14,
              fontWeight: FontWeight.w400,
              color: AppColors.black56,
              letterSpacing: -0.28,
              height: 1.5,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xffFAFAF6),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSizes.szW16,
                vertical: AppSizes.szH16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xffE53340),
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xffE53340),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
