import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CurrentOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onViewDetails;

  const CurrentOrderCard({
    super.key,
    required this.order,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12.1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// -- Order Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['orderId'],
                      style: getTextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Placed on ${order['placedDate']}',
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF898A8E),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: _parseColor(order['statusBgColor'] ?? '#FFF8E1'),
                  borderRadius: BorderRadius.circular(26.r),
                ),
                child: Text(
                  order['status'],
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _parseColor(order['statusColor'] ?? '#FF9500'),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          /// -- Order Items
          ...order['items']
              .map<Widget>((item) => _buildOrderItem(item))
              .toList(),

          SizedBox(height: 16.h),

          /// -- Total and Action Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatAmount(order['totalAmount']),
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                      letterSpacing: -0.32,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Total Amount',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF898A8E),
                      letterSpacing: -0.28,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onViewDetails,
                child: Container(
                  height: 44.h,
                  width: 173.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6FF2A),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Center(
                    child: Text(
                      'View Details',
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0C4651),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: item['imageUrl'] ?? '',
              width: 51.w,
              height: 51.h,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 51.w,
                height: 51.h,
                decoration: BoxDecoration(
                  color: AppColors.greyText.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.image_outlined,
                  color: AppColors.greyText,
                  size: 24.sp,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 51.w,
                height: 51.h,
                decoration: BoxDecoration(
                  color: AppColors.greyText.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.greyText,
                  size: 24.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'],
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF898989),
                    letterSpacing: -0.32,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Qty ${item['quantity']}',
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF898A8E),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  item['price'],
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF0C4651),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// -- Format amount to string with 2 decimals
  String _formatAmount(dynamic value) {
    try {
      if (value == null) return '0.00';
      if (value is num) return value.toDouble().toStringAsFixed(2);
      if (value is String) {
        // remove any non-numeric characters except dot and minus (handles commas, currency symbols, spaces)
        final cleaned = value.replaceAll(RegExp(r'[^0-9\.\-]'), '');
        final parsed = double.tryParse(cleaned);
        if (parsed != null) return parsed.toStringAsFixed(2);
      }
    } catch (e) {
      // ignore and fall through to default
    }
    return '0.00';
  }

  /// -- Parse color string to Color object
  Color _parseColor(String colorString) {
    try {
      // Remove # if present and ensure proper format
      String cleanColor = colorString.replaceAll('#', '');
      if (cleanColor.length == 6) {
        return Color(int.parse('0xFF$cleanColor'));
      }
      return const Color(0xFFFF9500); // Default color
    } catch (e) {
      return const Color(0xFFFF9500); // Default color on error
    }
  }
}
