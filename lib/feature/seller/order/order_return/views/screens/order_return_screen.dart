// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';
import 'package:hamdann71/feature/seller/order/order_return/controllers/order_return_controller.dart';
import 'package:hamdann71/feature/seller/order/order_return/views/widgets/order_card.dart';
import 'package:hamdann71/feature/seller/order/order_return/views/widgets/refund_action_buttons.dart';
import 'package:hamdann71/feature/seller/order/order_return/views/widgets/refund_images_widget.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

/// Order details screen showing refund request information
class OrderReturnScreen extends StatelessWidget {
  const OrderReturnScreen({
    super.key,
    required this.orderId,
    required this.order,
  });

  final String orderId;
  final SellerOrderDetailsModel order;

  Future<void> _handleDeclineRefund(
    BuildContext context,
    OrderReturnController controller,
  ) async {
    final TextEditingController reasonController = TextEditingController();
    String? validationError;

    final String? rejectionReason = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              title: Text(
                'Decline Refund',
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Please provide a reason for rejecting this refund request.',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: reasonController,
                    maxLines: 4,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF1A1A1A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter rejection reason',
                      hintStyle: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF999999),
                      ),
                      errorText: validationError,
                      errorStyle: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.red,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(
                          color: Color(0xFFE0E0E0),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(
                          color: Color(0xFFE0E0E0),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(
                          color: Color(0xFF0C4651),
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF666666),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final String reason = reasonController.text.trim();
                    if (reason.isEmpty) {
                      setState(() {
                        validationError = 'Reason is required.';
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(reason);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C4651),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                  ),
                  child: Text(
                    'Submit',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (rejectionReason != null && rejectionReason.trim().isNotEmpty) {
      // Show loading dialog
      Get.dialog(
        barrierDismissible: false,
        PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingAnimationWidget.stretchedDots(
                  color: const Color(0xFF0C4651),
                  size: 50.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Declining refund request...',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await controller.declineRefund(rejectionReason.trim());

      // Wait a bit for state to update
      await Future.delayed(const Duration(milliseconds: 300));

      // Close loading dialog using Navigator
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Show success or error dialog
      _showResultDialog(
        context,
        controller.errorMessage.value.isEmpty,
        controller.errorMessage.value.isEmpty
            ? 'Refund request declined successfully'
            : controller.errorMessage.value,
      );
    }
  }

  Future<void> _handleAcceptRefund(
    BuildContext context,
    OrderReturnController controller,
  ) async {
    final orderDetails = controller.orderDetails.value;
    if (orderDetails == null) return;

    // Show loading dialog for accept refund
    Get.dialog(
      barrierDismissible: false,
      PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.stretchedDots(
                color: const Color(0xFF0C4651),
                size: 50.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                'Accepting refund request...',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Call accept refund API
    await controller.acceptRefund();

    // Wait a bit for state to update
    await Future.delayed(const Duration(milliseconds: 300));

    // Close loading dialog
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    // Check if accept was successful
    final bool acceptSuccess = controller.errorMessage.value.isEmpty;

    if (acceptSuccess) {
      // Show confirmation dialog with OK/Cancel after successful accept
      _showAcceptSuccessDialog(context, controller);
    } else {
      // Show error dialog
      _showResultDialog(
        context,
        false,
        controller.errorMessage.value,
      );
    }
  }

  void _showResultDialog(BuildContext context, bool isSuccess, String message) {
    Get.dialog(
      barrierDismissible: false,
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSuccess
                    ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                    : const Color(0xFFF44336).withValues(alpha: 0.1),
              ),
              child: Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
                size: 40.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              isSuccess ? 'Success' : 'Error',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0C4651),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
                child: Text(
                  'OK',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAcceptSuccessDialog(
    BuildContext context,
    OrderReturnController controller,
  ) {
    final orderDetails = controller.orderDetails.value;
    final amount = controller.formatAmount(orderDetails?.refundAmount);
    final currency = orderDetails?.currency ?? 'AED';

    Get.dialog(
      barrierDismissible: false,
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Refund Request Accepted',
          style: getTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Do you want to process the refund of',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '$amount $currency',
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0C4651),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'to the customer via Stripe?',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text(
              'Cancel',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF666666),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();

              // Show loading dialog for Stripe refund
              Get.dialog(
                barrierDismissible: false,
                PopScope(
                  canPop: false,
                  child: AlertDialog(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LoadingAnimationWidget.stretchedDots(
                          color: const Color(0xFF0C4651),
                          size: 50.sp,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Processing Stripe refund...',
                          style: getTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );

              // Process Stripe refund
              final stripeSuccess = await controller.processStripeRefund();

              // Close loading dialog
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }

              // Show Stripe refund result
              _showStripeRefundResult(
                context,
                stripeSuccess,
                stripeSuccess
                    ? 'Stripe refund processed successfully'
                    : controller.errorMessage.value,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0C4651),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 24.w,
                vertical: 12.h,
              ),
            ),
            child: Text(
              'OK',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStripeRefundResult(BuildContext context, bool isSuccess, String message) {
    Get.dialog(
      barrierDismissible: false,
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSuccess
                    ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                    : const Color(0xFFF44336).withValues(alpha: 0.1),
              ),
              child: Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
                size: 40.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              isSuccess ? 'Success' : 'Error',
              style: getTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0C4651),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
                child: Text(
                  'OK',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetX<OrderReturnController>(
      init: OrderReturnController(orderId: orderId, orderSummary: order),
      builder: (controller) {
        final orderDetails = controller.orderDetails.value;

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: SafeArea(
            child: Builder(
              builder: (_) {
                if (controller.isLoading.value && orderDetails == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    orderDetails == null) {
                  return _ErrorState(message: controller.errorMessage.value);
                }

                if (orderDetails == null) {
                  return const _ErrorState(message: 'Refund details unavailable');
                }

                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.szW16,
                        vertical: AppSizes.szW16,
                      ),
                      child: CommonAppbar(
                        title: 'Order Details',
                        showBackButton: true,
                        onBackTap: () => Get.back(),
                      ),
                    ),

                    if (controller.isLoading.value)
                      const LinearProgressIndicator(minHeight: 2),

                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => controller.fetchRefundRequest(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.szW16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: AppSizes.szW24),

                              OrderCard(
                                orderDetails: orderDetails,
                                fullOrderDetails: order,
                              ),

                              SizedBox(height: AppSizes.szW40),

                              _RefundDetailsSection(controller: controller),

                              SizedBox(height: AppSizes.szW40),

                              RefundActionButtons(
                                onAccept: () => _handleAcceptRefund(context, controller),
                                onDecline: () =>
                                    _handleDeclineRefund(context, controller),
                                isProcessing: controller.isProcessingAction.value,
                                isAccepted: controller.refundRequest.value?.isAccepted,
                                isRejected:
                                    controller.orderDetails.value?.isRejected,
                              ),

                              SizedBox(height: AppSizes.szW40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _RefundDetailsSection extends StatelessWidget {
  const _RefundDetailsSection({required this.controller});

  final OrderReturnController controller;

  @override
  Widget build(BuildContext context) {
    final orderDetails = controller.orderDetails.value!;
    final resolution = controller.resolutionLabel;
    final amountLabel = controller.formatAmount(orderDetails.refundAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionText(
          title: 'Reason for refund',
          value: orderDetails.reasonForRefund ?? '--',
        ),
        SizedBox(height: AppSizes.szW20),
        _SectionText(
          title: 'Description',
          value: orderDetails.description ?? '--',
        ),
        if ((orderDetails.rejectionReason ?? '').isNotEmpty) ...[
          SizedBox(height: AppSizes.szW20),
          _SectionText(
            title: 'Rejection reason',
            value: orderDetails.rejectionReason!,
          ),
        ],
        if (resolution != null && resolution.isNotEmpty) ...[
          SizedBox(height: AppSizes.szW20),
          _SectionText(
            title: 'Preferred resolution',
            value: resolution,
          ),
        ],
        SizedBox(height: AppSizes.szW20),
        RefundImagesWidget(images: orderDetails.refundImages),
        SizedBox(height: AppSizes.szW20),
        _RefundSummaryTile(
          amountLabel: amountLabel,
          currency: orderDetails.currency,
        ),
      ],
    );
  }
}

class _SectionText extends StatelessWidget {
  const _SectionText({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.reasonLabelColor,
            letterSpacing: -0.28,
            height: 1.5,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.textColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _RefundSummaryTile extends StatelessWidget {
  const _RefundSummaryTile({
    required this.amountLabel,
    required this.currency,
  });

  final String amountLabel;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
      decoration: BoxDecoration(
        color: AppColors.refundSectionBackground,
        borderRadius: BorderRadius.circular(AppSizes.szW16),
      ),
      child: Row(
        children: [
          Icon(Icons.adjust, color: AppColors.textColor, size: 24.sp),
          SizedBox(width: AppSizes.szW12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Refund Amount',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textColor,
                    height: 1.5,
                  ),
                ),
                TextSpan(
                  text: ' ($amountLabel $currency)',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.reasonLabelColor,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.szW24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: getTextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.red2A,
          ),
        ),
      ),
    );
  }
}
