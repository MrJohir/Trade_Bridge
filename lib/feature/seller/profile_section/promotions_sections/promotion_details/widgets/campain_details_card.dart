import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class CampaignDetailsCard extends StatelessWidget {
  final String title;
  final String duration;
  final String discountType;
  final String discount;
  final String redemptions;
  final String salesGenerated;
  final String targetProducts;
  final double width;

  const CampaignDetailsCard({
    super.key,
    required this.title,
    required this.duration,
    required this.discountType,
    required this.discount,
    required this.redemptions,
    required this.salesGenerated,
    required this.targetProducts,
    this.width = 370,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width.w,
      padding: EdgeInsets.all(12.w),
      decoration: ShapeDecoration(
        color: const Color(0xFFFEFEFE),
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFEBEBEB)),
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow("Title", title),
          _buildRow("Duration", duration),
          _buildRow("Discount Type", discountType),
          _buildRow("Discount", discount),
          _buildRow("Redemptions", redemptions),
          _buildRow("Sales Generated", salesGenerated),
          _buildRow("Target Products", targetProducts),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: getTextStyle(
              color: const Color(0xFF898A8E),
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              letterSpacing: -0.28,
            ),
          ),
          Text(
            value,
            style: getTextStyle(
              color: const Color(0xFF333333),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
