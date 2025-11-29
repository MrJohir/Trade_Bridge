import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/feature/buyer/order_confirm/views/controllers/order_confirm_controller.dart';

class PaymentCardWidget extends StatelessWidget {
  final OrderConfirmController controller;

  const PaymentCardWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFEBEBEB)),
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment information',
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF333333),
                ),
              ),
              Icon(
                Icons.edit_outlined,
                size: 24.w,
                color: const Color(0xFF333333),
              ),
            ],
          ),
          SizedBox(height: 24.h),

          /// Card Info and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  /// Visa Icon
                  SvgIconHelper.buildIcon(
                    assetPath: IconPath.visaSquareIcon,
                    height: 15.h,
                    width: 24.w,
                  ),
                  SizedBox(width: 12.w),

                  /// Card dots and number
                  Row(
                    children: [
                      _buildCardDots(),
                      SizedBox(width: 12.w),
                      _buildCardDots(),
                      SizedBox(width: 12.w),
                      _buildCardDots(),
                      SizedBox(width: 12.w),
                      Obx(
                        () => Text(
                          controller.cardNumber.value,
                          style: getTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF484848),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              /// Paid Status
              Text(
                'Paid',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF08AD36),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          /// Payment Details
          _buildPaymentDetailRow('Payment date', controller.paymentDate.value),
          SizedBox(height: 12.h),
          _buildPaymentDetailRow(
            'Transaction ID',
            controller.transactionId.value,
          ),
        ],
      ),
    );
  }

  /// Card Dots Widget
  Widget _buildCardDots() {
    return Container(
      width: 44.w,
      height: 8.h,
      decoration: BoxDecoration(
        color: const Color(0xFF484848),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          4,
          (index) => Container(
            width: 4.w,
            height: 4.h,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  /// Payment Detail Row
  Widget _buildPaymentDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898A8E),
          ),
        ),
        Text(
          value,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}
