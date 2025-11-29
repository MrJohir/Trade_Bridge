import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class CommonDropdownField<T> extends StatelessWidget {
  final T? value;
  final String? hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final Widget? prefixIcon;

  const CommonDropdownField({
    super.key,
    this.value,
    this.hintText,
    required this.items,
    required this.onChanged,
    this.validator,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        items: items,
        validator: validator,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898989),
          ),
          filled: true,
          fillColor: const Color(0xFFFAFAF6),
          prefixIcon: prefixIcon,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(84),
            borderSide: BorderSide(color: AppColors.white1DC, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(84),
            borderSide: const BorderSide(color: AppColors.white1DC, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(84),
            borderSide: const BorderSide(color: AppColors.white1DC, width: 1),
          ),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_outlined,
          color: Color(0xFF898989),
        ),
        style: getTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF333333),
        ),
      ),
    );
  }
}
