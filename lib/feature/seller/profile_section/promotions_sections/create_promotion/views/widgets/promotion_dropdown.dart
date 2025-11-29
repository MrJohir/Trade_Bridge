import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

/// custom dropdown widget for create promotion screen
class PromotionDropdown extends StatelessWidget {
  final String label;
  final String hintText;
  final String? selectedValue;
  final List<String> items;
  final Function(String?) onChanged;

  const PromotionDropdown({
    super.key,
    required this.label,
    required this.hintText,
    required this.selectedValue,
    required this.items,
    required this.onChanged,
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
          height: 60.h,
          decoration: BoxDecoration(
            color: const Color(0xffFAFAF6),
            borderRadius: BorderRadius.circular(84.r),
            border: Border.all(color: const Color(0xffE2E1DC)),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: selectedValue?.isNotEmpty == true
                ? selectedValue
                : null,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: getTextStyle(
                fontSize: 14,
                color: const Color(0xff898A8E),
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 20.h,
              ),
            ),
            style: getTextStyle(
              fontSize: 14,
              color: const Color(0xff333333),
              fontWeight: FontWeight.w400,
            ),
            dropdownColor: Colors.white,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xff898A8E),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: getTextStyle(
                    fontSize: 14,
                    color: const Color(0xff333333),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
