import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/order/controllers/order_details_controller.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/order_status_timeline_widget.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/order_items_widget.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/order_pricing_widget.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/shipping_information_widget.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/need_help_widget.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/order_actions_menu_widget.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId; // will come from MyOrderScreen

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderDetailsController>();

    // Initialize controller with order ID
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeWithOrderId(orderId);
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              // Custom App Bar
              _buildCustomAppBar(controller),
              SizedBox(height: 24.h),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading) {
                    return _buildLoadingState();
                  }

                  if (controller.orderDetails == null) {
                    return _buildErrorState(controller);
                  }

                  return _buildOrderContent(controller);
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(OrderDetailsController controller) {
    return Obx(() {
      return SizedBox(
        height: 48.h,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 19.4,
                      offset: const Offset(5, 4),
                    ),
                  ],
                ),
                child: Icon(Icons.arrow_back, size: 24.r, color: Colors.black),
              ),
            ),
            Text(
              'Order Details',
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F1F1F),
              ),
            ),
            OrderActionsMenuWidget(
              canCancelOrder: controller.canCancelOrder,
              canRequestRefund: controller.canRequestRefund,
              onCancelOrder: () => _handleCancelOrder(controller),
              onRequestRefund: controller.navigateToRequestRefund,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLoadingState() {
    return Center(
      child: LoadingAnimationWidget.stretchedDots(
        color: AppColors.darkTeal,
        size: 40.r,
      ),
    );
  }

  Future<void> _handleCancelOrder(OrderDetailsController controller) async {
    // Show loading dialog with animation
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.stretchedDots(
                color: AppColors.primaryColor,
                size: 50.r,
              ),
              SizedBox(height: 16.h),
              Text(
                'Cancelling order...',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      // Call controller to cancel order
      await controller.cancelOrder();
      // Close loading dialog
      Get.back();
      // Close the order actions menu/screen (if opened as a sheet)
      Get.back();
    } catch (error) {
      // Close loading dialog on error
      Get.back();
    }
  }

  Widget _buildErrorState(OrderDetailsController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.r, color: Colors.grey),
          SizedBox(height: 16.h),
          Text(
            controller.errorMessage.isNotEmpty
                ? controller.errorMessage
                : 'Failed to load order details',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: controller.refreshOrderDetails,
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderContent(OrderDetailsController controller) {
    final orderDetails = controller.orderDetails!;

    return RefreshIndicator(
      onRefresh: controller.refreshOrderDetails,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // Order ID and Date
            _buildOrderHeader(orderDetails),
            SizedBox(height: 24.h),

            // Order Status Timeline
            OrderStatusTimelineWidget(orderDetails: orderDetails),
            SizedBox(height: 24.h),

            // Order Details (Items + Pricing)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xFFE2E1DC)),
              ),
              child: Column(
                children: [
                  OrderItemsWidget(
                    items: orderDetails.items,
                    currency: orderDetails.currency,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: OrderPricingWidget(
                      subtotal: orderDetails.subtotal,
                      shippingCost: orderDetails.shippingCost,
                      tax: orderDetails.tax,
                      totalAmount: orderDetails.totalAmount,
                      currency: orderDetails.currency,
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Shipping Information
            ShippingInformationWidget(
              shippingAddress: orderDetails.shippingAddress,
            ),
            SizedBox(height: 24.h),

            // Need Help Section
            NeedHelpWidget(
              onContactSupport: controller.navigateToContactSupport,
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHeader(orderDetails) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order ID',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898A8E),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              orderDetails.orderNumber,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF333333),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Order Date',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF898A8E),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              _formatOrderDate(orderDetails.createdAt),
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatOrderDate(String dateString) {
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
      return '${date.day} ${months[date.month - 1]}, ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
