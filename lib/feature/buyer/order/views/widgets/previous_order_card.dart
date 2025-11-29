import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class PreviousOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onReorder;
  final VoidCallback onTapDetails;

  const PreviousOrderCard({
    super.key,
    required this.order,
    required this.onReorder,
    required this.onTapDetails,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['orderId'] ?? '',
                      style: getTextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _getOrderDateText(order),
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
                  color: _parseColor(order['statusBgColor'] ?? '#FF9500'),
                  borderRadius: BorderRadius.circular(26.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (order['status'] == 'Delivered') ...[
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Color(0xFF6B8E23),
                      ),
                      SizedBox(width: 4.w),
                    ],
                    Text(
                      order['status'] ?? '',
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _parseColor(order['statusColor'] ?? '#FF9500'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          /// -- Order Items Summary
          Text(
            order['itemSummary'] ?? 'No items',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
              letterSpacing: -0.32,
            ),
          ),

          // Show refund status for cancelled orders
          if (order['refundStatus'] != null) ...[
            SizedBox(height: 4.h),
            Text(
              order['refundStatus'],
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898A8E),
              ),
            ),
          ],

          SizedBox(height: 16.h),

          /// -- Total and Action Buttons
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
                    order['refundLabel'] ?? 'Total Amount',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF898A8E),
                      letterSpacing: -0.28,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  /// -- Reorder Button
                  // GestureDetector(
                  //   onTap: onReorder,
                  //   child: Container(
                  //     height: 40.h,
                  //     width: 104.w,
                  //     decoration: BoxDecoration(
                  //       color: Colors.transparent,
                  //       borderRadius: BorderRadius.circular(30.r),
                  //       border: Border.all(
                  //         color: AppColors.textColor,
                  //         width: 1,
                  //       ),
                  //     ),
                  //     child: Center(
                  //       child: Text(
                  //         'Reorder',
                  //         style: getTextStyle(
                  //           fontSize: 14,
                  //           fontWeight: FontWeight.w600,
                  //           color: AppColors.textColor,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  // SizedBox(width: 8.w),

                  /// -- Details Button
                  GestureDetector(
                    onTap: () {
                      // If order is cancelled, show the details bottom sheet.
                      // If order is delivered (or any other status), use the
                      // provided callback to navigate to the full details screen.
                      final status = (order['status'] ?? '')
                          .toString()
                          .toLowerCase()
                          .trim();
                      if (status == 'cancelled' || status == 'canceled') {
                        _showOrderDetailsSheet(context, order);
                        return;
                      }

                      // For 'delivered' and other statuses, call the callback
                      // which typically navigates to the OrderDetailsScreen.
                      onTapDetails();
                    },
                    child: Container(
                      height: 40.h,
                      width: 104.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C4651),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Center(
                        child: Text(
                          'Details',
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFF8F7F2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsSheet(
    BuildContext context,
    Map<String, dynamic> order,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF8F7F2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.60,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.r, 24.r, 16.r, 24.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order Details',
                          style: getTextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1F1F1F),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 48.r,
                            height: 48.r,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEFEFE),
                              borderRadius: BorderRadius.circular(46.r),
                              border: Border.all(
                                color: const Color(0xFFE2E1DC),
                                width: 1,
                              ),
                            ),
                            child: const Icon(Icons.close, size: 20),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12.h),
                    const Divider(color: Color(0xFFEBEBEB), height: 1),
                    SizedBox(height: 16.h),

                    // Order summary card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEFEFE),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xFFE2E1DC),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order['orderId'] ?? '#ORD-XXXX',
                                  style: getTextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF333333),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  'Placed on ${order['placedDate'] ?? ''}',
                                  style: getTextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF898A8E),
                                  ),
                                ),
                                if (order['deliveredDate'] != null) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Delivered on ${order['deliveredDate']}',
                                    style: getTextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF898A8E),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            // height: 28.h,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: order['status'] == 'Delivered'
                                  ? const Color(0xFFFDFFEA)
                                  : const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(26.r),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (order['status'] == 'Delivered') ...[
                                  const Icon(
                                    Icons.check_circle,
                                    size: 16,
                                    color: Color(0xFF6B8E23),
                                  ),
                                  SizedBox(width: 4.w),
                                ],
                                if (order['status'] == 'Cancelled') ...[
                                  const Icon(
                                    Icons.cancel,
                                    size: 16,
                                    color: Color(0xFFFF3B30),
                                  ),
                                  SizedBox(width: 4.w),
                                ],
                                Text(
                                  order['status'] ?? 'Status Unknown',
                                  style: getTextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: order['status'] == 'Delivered'
                                        ? const Color(0xFF6B8E23)
                                        : const Color(0xFFFF3B30),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Items list and totals card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEFEFE),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xFFE2E1DC),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Details',
                            style: getTextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF1F1F1F),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          ..._buildItemList(order),
                          SizedBox(height: 8.h),
                          const Divider(color: Color(0xFFE5E5E5)),
                          SizedBox(height: 12.h),
                          _totalsRow(
                            'Subtotal',
                            _formatAmount(order['subtotal']),
                          ),
                          SizedBox(height: 8.h),
                          _totalsRow(
                            'Shipping (standard)',
                            _formatAmount(order['shipping']),
                          ),
                          SizedBox(height: 8.h),
                          _totalsRow('TAX', _formatAmount(order['tax'])),
                          SizedBox(height: 8.h),
                          _totalsRow(
                            'Total',
                            _formatAmount(order['totalAmount']),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildItemList(Map<String, dynamic> order) {
    final items = order['items'] as List<dynamic>? ?? [];
    if (items.isEmpty) {
      return [
        Text(
          order['itemSummary'] ?? 'No items',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF565656),
          ),
        ),
      ];
    }

    return items.map((dynamic item) {
      final map = item as Map<String, dynamic>;
      return Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  // width: 40.r,
                  // height: 40.r,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    image: map['imageUrl'] != null
                        ? DecorationImage(
                            image: NetworkImage(map['imageUrl']),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: const Color(0xFFF2F2F2),
                  ),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 228.w,
                      child: Text(
                        map['title'] ?? map['name'] ?? 'Product Item',
                        style: getTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF565656),
                          letterSpacing: -0.32,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Qty ${map['quantity'] ?? map['qty'] ?? 1}',
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF969696),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              map['price'] ?? '',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF565656),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _totalsRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF898989),
            letterSpacing: -0.28,
          ),
        ),
        Text(
          value,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: valueColor ?? const Color(0xFF565656),
          ),
        ),
      ],
    );
  }

  String _getOrderDateText(Map<String, dynamic> order) {
    if (order['deliveredDate'] != null) {
      return 'Delivered on ${order['deliveredDate']}';
    } else if (order['cancelledDate'] != null) {
      return 'Cancelled on ${order['cancelledDate']}';
    }
    return 'Placed on ${order['placedDate']}';
  }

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
