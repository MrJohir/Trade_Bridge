import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/order/model/buyer_order_details_model.dart';

class ShippingInformationWidget extends StatelessWidget {
  final ShippingAddress shippingAddress;

  const ShippingInformationWidget({super.key, required this.shippingAddress});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E1DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shipping information',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),
          SizedBox(height: 24.h),
          _buildAddressSection(),
          // SizedBox(height: 20.h),
          // _buildShippingDetails(),
        ],
      ),
    );
  }

  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Address',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF333333),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          shippingAddress.fullName,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF565656),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          '${shippingAddress.addressLine1}, ${shippingAddress.addressLine2}, ${shippingAddress.city}, ${shippingAddress.postalCode}, ${shippingAddress.country}',
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898989),
          ),
        ),
      ],
    );
  }

  // Widget _buildShippingDetails() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         'Shipping Details',
  //         style: getTextStyle(
  //           fontSize: 16,
  //           fontWeight: FontWeight.w500,
  //           color: const Color(0xFF333333),
  //         ),
  //       ),
  //       SizedBox(height: 16.h),
  //       _buildDetailRow('Carrier', 'DHL Express'),
  //       SizedBox(height: 12.h),
  //       _buildDetailRow('Tracking number', '#98593656'),
  //       SizedBox(height: 12.h),
  //       _buildDetailRow('Estimated delivery', '20 June, 2025'),
  //     ],
  //   );
  // }

  // Widget _buildDetailRow(String label, String value) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Text(
  //         label,
  //         style: getTextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w400,
  //           color: const Color(0xFF898989),
  //         ),
  //       ),
  //       Text(
  //         value,
  //         style: getTextStyle(
  //           fontSize: 16,
  //           fontWeight: FontWeight.w500,
  //           color: const Color(0xFF333333),
  //         ),
  //       ),
  //     ],
  //   );
  // }
}
