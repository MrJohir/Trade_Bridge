import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:country_picker/country_picker.dart';

import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class CountryDropdown extends StatelessWidget {
  final String label;
  final String selectedCountry;
  final Function(String) onChanged;

  const CountryDropdown({
    super.key,
    required this.label,
    required this.selectedCountry,
    required this.onChanged,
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
            color: AppColors.black56,
          ),
        ),
        SizedBox(height: 10.h),

        // Tappable container that opens the country picker
        GestureDetector(
          onTap: () {
            showCountryPicker(
              context: context,
              showPhoneCode: false,
              onSelect: (Country country) {
                onChanged(country.name);
              },
              countryListTheme: CountryListThemeData(
                flagSize: 24,
                backgroundColor: Colors.white,
                textStyle: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
                bottomSheetHeight: 500.h,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Selected country or placeholder
                Expanded(
                  child: Text(
                    selectedCountry.isEmpty
                        ? 'Select Country'
                        : selectedCountry,
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: selectedCountry.isEmpty
                          ? AppColors.subtitle89
                          : AppColors.textColor,
                    ),
                  ),
                ),

                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.subtitle89,
                  size: 24.w,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
