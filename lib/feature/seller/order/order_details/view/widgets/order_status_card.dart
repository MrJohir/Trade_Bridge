import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/widgets/order_placed.dart';

class SellerOrderStatus extends StatelessWidget {
  final String status;
  final StatusDates? statusDates;
  final String? paymentStatus;

  const SellerOrderStatus({
    super.key,
    required this.status,
    this.statusDates,
    this.paymentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final String normalizedStatus = _normalizeStatusKey(status);

    final bool isCancelled = normalizedStatus == 'cancelled';
    final bool includeReturnRequest =
        normalizedStatus == 'return_requested' ||
        normalizedStatus == 'returned';
    final bool includeReturned = normalizedStatus == 'returned';

    final List<_TimelineStep> steps = [
      _TimelineStep(
        key: 'placed',
        title: 'Order Placed',
        description: 'Order has been placed successfully.',
        dateTime: _formatDate(statusDates?.placedAt),
      ),
      if (!isCancelled)
        _TimelineStep(
          key: 'payment_processed',
          title: 'Payment Processed',
          description: 'Customer payment has been processed.',
          dateTime: _formatPaymentDate(statusDates?.paymentProcessedAt),
        ),
      if (!isCancelled)
        _TimelineStep(
          key: 'out_for_delivery',
          title: 'Out for Delivery',
          description: 'Your order is out for delivery.',
          dateTime: _formatDate(statusDates?.outForDeliveryAt),
        ),
      if (!isCancelled)
        _TimelineStep(
          key: 'delivered',
          title: 'Delivered',
          description: 'Order delivered successfully.',
          dateTime: _formatDate(statusDates?.deliveredAt),
        ),
      if (isCancelled)
        _TimelineStep(
          key: 'cancelled',
          title: 'Order Cancelled',
          description: 'Order has been cancelled.',
          dateTime: _formatDate(statusDates?.cancelledAt),
        ),
      if (includeReturnRequest)
        _TimelineStep(
          key: 'return_requested',
          title: 'Return Requested',
          description: 'Customer requested a return.',
          dateTime: '',
        ),
      if (includeReturned)
        _TimelineStep(
          key: 'returned',
          title: 'Return Completed',
          description: 'Return process completed.',
          dateTime: '',
        ),
    ];

    final int currentIndex = steps.indexWhere(
      (step) => step.key == normalizedStatus,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.gray66, width: 0.3),
        borderRadius: BorderRadius.circular(20.r),
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Status',
            style: getTextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.black1F,
            ),
          ),
          Divider(thickness: .5.h, color: AppColors.gray66),
          20.verticalSpace,

          // ✅ Stack timeline
          Stack(
            children: [
              // vertical line
              Positioned(
                left: 15.w, // center of icon
                top: 16.h,
                bottom: 36.h,
                child: Container(
                  width: 2.w,
                  color: AppColors.grayAF.withValues(alpha: 0.6),
                ),
              ),

              // timeline steps
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(steps.length, (index) {
                  final _TimelineStep step = steps[index];
                  final bool isActive =
                      currentIndex >= 0 && index <= currentIndex;

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == steps.length - 1 ? 0 : 25.h,
                    ),
                    child: _buildStep(
                      title: step.title,
                      dateTime: step.dateTime.isNotEmpty
                          ? step.dateTime
                          : 'N/A',
                      description: step.description,
                      active: isActive,
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required String title,
    required String description,
    required bool active,
    required String dateTime,
  }) {
    return OrderPlacedWidgets(
      title: title,
      dateTime: dateTime.isNotEmpty ? dateTime : 'N/A',
      description: description,
      iconBackgroundColor: active ? AppColors.green : AppColors.grayAF,
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    try {
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  String _formatPaymentDate(DateTime? date) {
    if (date != null) {
      return _formatDate(date);
    }
    if (paymentStatus == null || paymentStatus!.trim().isEmpty) {
      return '';
    }
    final String trimmed = paymentStatus!.trim().toLowerCase();
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }
}

String _normalizeStatusKey(String rawStatus) {
  final String value = rawStatus.toLowerCase();
  switch (value) {
    case 'processing':
      return 'payment_processed';
    case 'return':
      return 'return_requested';
    default:
      return value;
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.key,
    required this.title,
    required this.description,
    required this.dateTime,
  });

  final String key;
  final String title;
  final String description;
  final String dateTime;
}
