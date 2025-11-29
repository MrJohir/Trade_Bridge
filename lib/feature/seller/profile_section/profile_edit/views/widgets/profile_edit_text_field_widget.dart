import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProfileEditTextFieldWidget extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool enabled;
  final bool? readOnly;
  final Function(String)? onChanged;

  const ProfileEditTextFieldWidget({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.readOnly,
    this.onChanged,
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

        // text field
        SizedBox(
          height: AppSizes.szH60,
          child: TextFormField(
            readOnly: readOnly ?? false,
            enableInteractiveSelection: !(readOnly ?? false),
            contextMenuBuilder: (readOnly ?? false)
                ? (context, editableTextState) => const SizedBox.shrink()
                : null,
            controller: controller,
            keyboardType: keyboardType,
            enabled: enabled,
            validator: validator,
            onChanged: onChanged,
            style: getTextStyle(
              fontSize: AppSizes.font16,
              fontWeight: FontWeight.w500,
              color: (readOnly ?? false)
                  ? AppColors.subtitle89
                  : AppColors.textColor,
              letterSpacing: -0.32,
              height: 1.3,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: (readOnly ?? false)
                  ? const Color(0xffF5F5F5)
                  : const Color(0xffFAFAF6),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSizes.szW16,
                vertical: AppSizes.szH18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84),
                borderSide: const BorderSide(
                  color: Color(0xffE2E1DC),
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84),
                borderSide: const BorderSide(
                  color: Color(0xffE53340),
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(84),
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
