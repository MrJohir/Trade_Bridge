import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/order/model/buyer_order_details_model.dart';

class OrderStatusTimelineWidget extends StatelessWidget {
  final BuyerOrderDetailsModel orderDetails;

  const OrderStatusTimelineWidget({super.key, required this.orderDetails});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E1DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Status',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1F1F1F),
            ),
          ),
          SizedBox(height: 20.h),

          Stack(
            children: [
              Column(
                children: [
                  _buildTimelineItem(
                    icon: Icons.shopping_cart,
                    title: 'Order placed',
                    date: _getFormattedStatusDate('placed') ?? 'N/A',
                    description:
                        'Your order has been received and is being proceed',
                    isActive: true,
                    isCompleted: _isStatusCompleted('placed'),
                    color: const Color(0xFF08AD36),
                  ),
                  // _buildTimelineConnector(isActive: orderDetails.statusDates.paymentProcessed != null),
                  _buildTimelineItem(
                    icon: Icons.payment,
                    title: 'Payment Processed',
                    date:
                        _getFormattedStatusDate('payment_processed') ??
                        'Pending',
                    description:
                        'Payment ${orderDetails.totalAmount} has been successfully processed.',
                    isActive: _isStatusActive('payment_processed'),
                    isCompleted: _isStatusCompleted('payment_processed'),
                    color: const Color(0xFF8A38F5),
                  ),
                  // _buildTimelineConnector(isActive: orderDetails.statusDates.outForDelivery != null),
                  _buildTimelineItem(
                    icon: Icons.local_shipping,
                    title: 'Out For Delivery',
                    date:
                        _getFormattedStatusDate('out_for_delivery') ??
                        _getEstimatedDate(),
                    description: null,
                    isActive: _isStatusActive('out_for_delivery'),
                    isCompleted: _isStatusCompleted('out_for_delivery'),
                    color: const Color(0xFFFCAB3F),
                    isEstimated: !_isStatusCompleted('out_for_delivery'),
                  ),
                  // _buildTimelineConnector(isActive: orderDetails.statusDates.delivered != null),
                  _buildTimelineItem(
                    icon: Icons.check,
                    title: 'Delivered',
                    date:
                        _getFormattedStatusDate('delivered') ??
                        _getEstimatedDate(),
                    description: null,
                    isActive: _isStatusActive('delivered'),
                    isCompleted: _isStatusCompleted('delivered'),
                    // color: const Color(0xFFB3B3B3),
                    color: const Color(0xFF08AD36),
                    isEstimated: !_isStatusCompleted('delivered'),
                    isLast: true,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String date,
    String? description,
    required bool isActive,
    required bool isCompleted,
    required Color color,
    bool isEstimated = false,
    bool isLast = false,
  }) {
    final iconColor = isCompleted ? color : const Color(0xFFB3B3B3);
    final textColor = isCompleted
        ? const Color(0xFF333333)
        : const Color(0xFF898A8E);
    final dateColor = isCompleted
        ? const Color(0xFF898989)
        : const Color(0xFF969696);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 32.w,
                height: 32.h,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16.r, color: Colors.white),
              ),
              (title == 'Delivered')
                  ? SizedBox.shrink()
                  : Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 2.w,
                          color: const Color(0xFFE5E5E5),
                        ),
                      ),
                    ),
            ],
          ),
          SizedBox(width: 16.w),

          // Main content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 8.h),
                if (description != null && isCompleted) ...[
                  Text(
                    date,
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: dateColor,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    description,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF565656),
                    ),
                  ),
                ] else if (isCompleted && description == null) ...[
                  // For completed statuses without description, just show the date
                  Text(
                    date,
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: dateColor,
                    ),
                  ),
                ] else if (!isCompleted) ...[
                  Text(
                    isEstimated ? 'Estimated: $date' : date,
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: dateColor,
                    ),
                  ),
                ],
                if (!isLast) SizedBox(height: 16.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isStatusCompleted(String status) {
    return orderDetails.statusDates.hasStatusDate(status);
  }

  bool _isStatusActive(String status) {
    // Handle cancelled orders - no status after placed is active if cancelled
    if (orderDetails.status.toLowerCase() == 'cancelled') {
      return status.toLowerCase() == 'placed';
    }

    final statusOrder = [
      'placed',
      'payment_processed',
      'out_for_delivery',
      'delivered',
    ];
    final currentIndex = statusOrder.indexOf(orderDetails.status.toLowerCase());
    final checkIndex = statusOrder.indexOf(status);
    return currentIndex >= checkIndex;
  }

  /// Get formatted date for a specific status
  String? _getFormattedStatusDate(String status) {
    final dateString = orderDetails.statusDates.getDateForStatus(status);
    if (dateString == null || dateString.isEmpty) return null;
    return _formatStatusDate(dateString);
  }

  String _formatStatusDate(String dateString) {
    try {
      final DateTime date = DateTime.parse(dateString);
      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];

      // Format time
      final hour = date.hour > 12
          ? date.hour - 12
          : (date.hour == 0 ? 12 : date.hour);
      final period = date.hour >= 12 ? 'pm' : 'am';
      final minute = date.minute.toString().padLeft(2, '0');

      return '${date.day} ${months[date.month - 1]}, ${date.year}  $hour:$minute $period';
    } catch (e) {
      return dateString;
    }
  }

  String _getEstimatedDate() {
    try {
      final now = DateTime.now();
      final estimatedDate = now.add(const Duration(days: 3));
      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return '${estimatedDate.day} ${months[estimatedDate.month - 1]}, ${estimatedDate.year}';
    } catch (e) {
      return 'No date found';
    }
  }
}
