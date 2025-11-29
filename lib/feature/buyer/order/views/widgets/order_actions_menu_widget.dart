import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/order/controllers/order_details_controller.dart';

class OrderActionsMenuWidget extends StatelessWidget {
  final bool canCancelOrder;
  final bool canRequestRefund;
  final VoidCallback? onCancelOrder;
  final VoidCallback? onRequestRefund;

  const OrderActionsMenuWidget({
    super.key,
    required this.canCancelOrder,
    required this.canRequestRefund,
    this.onCancelOrder,
    this.onRequestRefund,
  });

  /// Handle cancel order with loading animation
  Future<void> _handleCancelOrder() async {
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
                color: AppColors.purple2A,
                size: 50.r,
              ),
              SizedBox(height: 10.h),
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
      // Get controller instance and call cancel order
      final controller = OrderDetailsController.instance;
      await controller.cancelOrder();

      // Close loading dialog
      Get.back();

      // Close the order actions menu/screen
      Get.back();
    } catch (error) {
      // Close loading dialog on error
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: Colors.white,
      icon: Icon(Icons.more_vert, size: 24.r, color: const Color(0xFF333333)),
      offset: Offset(0, 40.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'cancel',
          enabled: canCancelOrder,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Text(
              'Cancel Order',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: canCancelOrder
                    ? AppColors.logoutRed
                    : const Color(0xFFB3B3B3),
              ),
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'refund',
          enabled: canRequestRefund,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Text(
              'Request Refund',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: canRequestRefund
                    ? const Color(0xFF484848)
                    : const Color(0xFFB3B3B3),
              ),
            ),
          ),
        ),
      ],
      onSelected: (String value) async {
        switch (value) {
          case 'cancel':
            if (canCancelOrder) {
              await _handleCancelOrder();
            }
            break;
          case 'refund':
            if (canRequestRefund && onRequestRefund != null) {
              onRequestRefund!();
            }
            break;
        }
      },
    );
  }
}
