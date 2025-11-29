import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/constants/app_strings.dart';

class PaymentAppBar extends StatelessWidget {
  const PaymentAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16, vertical: 16.h),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: AppSizes.szW48,
              height: AppSizes.szH48,
              decoration: BoxDecoration(
                color: const Color(0xFFFEFEFE),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 19.4,
                    offset: const Offset(5, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back,
                size: AppSizes.szR24,
                color: const Color(0xFF0C4651),
              ),
            ),
          ),

          // Title
          Expanded(
            child: Center(
              child: Text(
                AppStrings.payment,
                style: getTextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
            ),
          ),

          // Balance space for back button
          SizedBox(width: AppSizes.szW48),
        ],
      ),
    );
  }
}
