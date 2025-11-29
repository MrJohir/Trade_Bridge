import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/constants/app_strings.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PaymentController.instance;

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
            AppStrings.orderSummary,
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),

          SizedBox(height: 24.h),

          // Order items
          Obx(
            () => Column(
              children: controller.orderSummaryItems.map((item) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildOrderRow(item.label, item.amount),
                );
              }).toList(),
            ),
          ),

          // Divider
          Divider(),

          // Total
          Obx(
            () => _buildOrderRow(
              'Total',
              controller.totalAmountRx.value,
              isTotal: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: isTotal ? const Color(0xFF898A8E) : const Color(0xFF898A8E),
          ),
        ),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${amount.toStringAsFixed(2)} ',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isTotal
                      ? const Color(0xFF6B8E23)
                      : const Color(0xFF333333),
                ),
              ),
              TextSpan(
                text: 'AED',
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: isTotal
                      ? const Color(0xFF898A8E)
                      : const Color(0xFF565656),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
