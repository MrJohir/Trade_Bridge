import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';

class PaymentActionButtons extends StatelessWidget {
  const PaymentActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaymentController>();

    return Container(
      padding: EdgeInsets.all(AppSizes.szW16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pay Button
          Obx(
            () => CommonButton(
              text:'Pay ${controller.totalAmountRx.value.toStringAsFixed(2)} AED',
              onTap: controller.processPayment,
              color: AppColors.primaryColor, // Bright yellow
              textcolor: AppColors.buttontext, // Dark teal
              height: 48.h,
            ),
          ),

          SizedBox(height: 16.h),

          // Back to Shipping Button
          CommonButton(
            text: 'Back To Shipping',
            onTap: controller.backToShipping,
            color: Colors.transparent,
            bordercolor: AppColors.buttontext, // Dark teal border
            textcolor: AppColors.buttontext, // Dark teal text
            height: 48.h,
          ),
        ],
      ),
    );
  }
}
