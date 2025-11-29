import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/image_path.dart';
import 'package:hamdann71/feature/buyer/order_confirm/views/controllers/order_confirm_controller.dart';

class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderConfirmController>(
      init: OrderConfirmController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F7F2),
          body: SafeArea(
            child: Column(
              children: [
                /// Custom App Bar
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: CommonAppbar(
                    title: 'Order Confirmation',
                    showBackButton: false,
                    onBackTap: controller.goBack,
                  ),
                ),

                /// Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        SizedBox(height: 24.h),

                        /// Success Check Icon
                        Image.asset(
                          ImagePath.check,
                          width: 100.w,
                          height: 100.h,
                        ),

                        SizedBox(height: 20.h),

                        /// Thank You Section
                        _buildThankYouSection(controller),

                        SizedBox(height: 24.h),

                        /// Order Details Card
                        // _buildOrderDetailsCard(controller),
                        SizedBox(height: 16.h),

                        /// Customer Information Card
                        // _buildCustomerInformationCard(controller),
                        SizedBox(height: 16.h),

                        /// Payment Information Card
                        // _buildPaymentInformationCard(controller),
                        SizedBox(height: 32.h),

                        /// Action Buttons
                        _buildActionButtons(controller),

                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Thank You Section
  Widget _buildThankYouSection(OrderConfirmController controller) {
    return Obx(
      () => Column(
        children: [
          Text(
            'Thank You!',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),
          SizedBox(height: 16.h),
          Column(
            children: [
              Text(
                'Your order has been placed Successfully',
                textAlign: TextAlign.center,
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF898989),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Order No ${controller.orderNumber.value}',
                textAlign: TextAlign.center,
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF898989),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'A confirmation email has been sent to your email',
                textAlign: TextAlign.center,
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF898989),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }







  /// Action Buttons
  Widget _buildActionButtons(OrderConfirmController controller) {
    return Column(
      children: [
        /// Continue Shopping Button
        CommonButton(
          text: 'Continue Shopping',
          onTap: controller.navigateToHome,
          height: 48.h,
          color: const Color(0xFFE6FF2A),
          textcolor: const Color(0xFF0C4651),
        ),
        // SizedBox(height: 16.h),

        // /// View Order Status Button
        // CommonButton(
        //   text: 'View Order Status',
        //   onTap: controller.navigateToOrderStatus,
        //   height: 48.h,
        //   color: Colors.transparent,
        //   bordercolor: const Color(0xFF0C4651),
        //   textcolor: const Color(0xFF0C4651),
        // ),
      ],
    );
  }
}
