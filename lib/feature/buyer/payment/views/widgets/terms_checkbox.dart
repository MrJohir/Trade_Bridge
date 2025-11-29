import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';

class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaymentController>();

    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox
          GestureDetector(
            onTap: () => controller.toggleTermsAcceptance(
              !controller.isTermsAccepted.value,
            ),
            child: Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.isTermsAccepted.value
                      ? const Color(0xFF0C4651)
                      : const Color(0xFFEBEBEB),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4.r),
                color: controller.isTermsAccepted.value
                    ? const Color(0xFF0C4651)
                    : Colors.transparent,
              ),
              child: controller.isTermsAccepted.value
                  ? Icon(Icons.check, size: 16.w, color: Colors.white)
                  : null,
            ),
          ),

          SizedBox(width: 8.w),

          // Terms text
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'I agree to the ',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF565656),
                    ),
                  ),
                  TextSpan(
                    text: 'Terms and Conditions',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                  TextSpan(
                    text: ' & ',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF565656),
                    ),
                  ),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
