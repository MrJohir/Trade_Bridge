import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';

class PaymentMethodsCard extends StatelessWidget {
  const PaymentMethodsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaymentController>();

    return Container(
      padding: EdgeInsets.all(AppSizes.szW16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Payment Methods',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),

          SizedBox(height: 24.h),

          Obx(() {
            final methods = controller.paymentMethods;
            return Column(
              children: methods
                  .map((method) => _buildPaymentMethodItem(method, controller))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodItem(dynamic method, PaymentController controller) {
    return GestureDetector(
      onTap: () => controller.selectPaymentMethod(method.id),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            // Radio button
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: method.isSelected
                      ? const Color(0xFF0C4651)
                      : const Color(0xFFEBEBEB),
                  width: 2,
                ),
              ),
              child: method.isSelected
                  ? Center(
                      child: Container(
                        width: 11.w,
                        height: 11.h,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF0C4651),
                        ),
                      ),
                    )
                  : null,
            ),

            SizedBox(width: 12.w),

            // Payment method name
            Text(
              method.name,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF333333),
              ),
            ),

            const Spacer(),

            _buildPaymentIcon(method.icon),
          ],
        ),
      ),
    );
}

  Widget _buildPaymentIcon(String iconPath) {
    final isNetworkImage = iconPath.startsWith('http');

    final imageWidget = isNetworkImage
        ? Image.network(
            iconPath,
            width: 61.w,
            height: 31.h,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.credit_card),
          )
        : Image.asset(
            iconPath,
            width: 61.w,
            height: 31.h,
            fit: BoxFit.cover,
          );

    return Container(
      width: 61.w,
      height: 31.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: imageWidget,
      ),
    );
  }
}
