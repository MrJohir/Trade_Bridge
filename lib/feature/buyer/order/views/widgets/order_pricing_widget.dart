import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class OrderPricingWidget extends StatelessWidget {
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double totalAmount;
  final String currency;

  const OrderPricingWidget({
    super.key,
    required this.subtotal,
    required this.shippingCost,
    required this.tax,
    required this.totalAmount,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(height: 1.h, color: const Color(0xFFE2E1DC)),
        SizedBox(height: 20.h),
        _buildPriceRow('Subtotal', subtotal, false),
        SizedBox(height: 12.h),
        _buildPriceRow('Shipping (standard)', shippingCost, false),
        SizedBox(height: 12.h),
        _buildPriceRow('TAX', tax, false),
        SizedBox(height: 12.h),
        _buildPriceRow('Total', totalAmount, true),
      ],
    );
  }

  Widget _buildPriceRow(String label, double amount, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w500 : FontWeight.w400,
            color: isTotal ? const Color(0xFF333333) : const Color(0xFF898989),
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} $currency',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isTotal ? const Color(0xFF0C4651) : const Color(0xFF565656),
          ),
        ),
      ],
    );
  }
}
