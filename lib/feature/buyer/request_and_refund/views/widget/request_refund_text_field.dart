import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class RequestRefundTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final String? hintText;
  final int maxLines;
  final bool isDropdown;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? suffixIcon;

  const RequestRefundTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.hintText,
    this.maxLines = 1,
    this.isDropdown = false,
    this.onTap,
    this.readOnly = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(
              0xFF484848,
            ), // Foundation /Jet Black/jet black-400
          ),
        ),
        SizedBox(height: 8.h),

        // Text Field
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onTap: onTap,
          readOnly: readOnly || isDropdown,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A), // Jet Black
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white, // Foundation/Ghost White/ghost white-50
            hintText: hintText,
            hintStyle: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A1A1A), // Jet Black for placeholder
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: const Color(
                  0xFFB3B3B3,
                ), // Foundation /Jet Black/jet black-200
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: const Color(
                  0xFFB3B3B3,
                ), // Foundation /Jet Black/jet black-200
                width: 1,
              ),
            ),
            // Properly set content padding and suffix at InputDecoration level
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: maxLines > 1 ? 16.h : 17.h,
            ),
            suffixIcon: suffixIcon,
            // Show error text below the field
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}

/// Specialized dropdown field for request refund
class RequestRefundDropdownField extends StatefulWidget {
  final String label;
  final String? value;
  final String hintText;
  final List<String> items;
  final void Function(String?) onChanged;
  final String? Function(String?)? validator;

  const RequestRefundDropdownField({
    super.key,
    required this.label,
    this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  @override
  State<RequestRefundDropdownField> createState() =>
      _RequestRefundDropdownFieldState();
}

class _RequestRefundDropdownFieldState
    extends State<RequestRefundDropdownField> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.value != null && widget.value!.isNotEmpty) {
      _textController.text = widget.value!;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          widget.label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF484848),
          ),
        ),
        SizedBox(height: 8.h),

        // Dropdown Menu
        DropdownMenu<String>(
          controller: _textController,
          initialSelection: widget.value?.isEmpty == true ? null : widget.value,
          hintText: widget.hintText,
          width: MediaQuery.of(context).size.width - 56.w,
          menuHeight: 300.h,
          textStyle: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF1A1A1A),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            hintStyle: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF999999),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: const Color(0xFFB3B3B3), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: const Color(0xFF0C4651),
                width: 1.5,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: const Color(0xFFB3B3B3), width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red, width: 1),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
          menuStyle: MenuStyle(
            backgroundColor: WidgetStateProperty.all(Colors.white),
            surfaceTintColor: WidgetStateProperty.all(Colors.white),
            shadowColor: WidgetStateProperty.all(Colors.black26),
            elevation: WidgetStateProperty.all(4),
            padding: WidgetStateProperty.all(
              EdgeInsets.symmetric(vertical: 8.h),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          ),
          trailingIcon: Icon(
            Icons.keyboard_arrow_down,
            color: const Color(0xFF1A1A1A),
            size: 24.sp,
          ),
          selectedTrailingIcon: Icon(
            Icons.keyboard_arrow_up,
            color: const Color(0xFF1A1A1A),
            size: 24.sp,
          ),
          onSelected: (String? value) {
            if (value != null) {
              _textController.text = value;
              widget.onChanged(value);
            }
          },
          dropdownMenuEntries: widget.items.map((String item) {
            return DropdownMenuEntry<String>(
              value: item,
              label: item,
              style: MenuItemButton.styleFrom(
                foregroundColor: const Color(0xFF1A1A1A),
                textStyle: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF1A1A1A),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
