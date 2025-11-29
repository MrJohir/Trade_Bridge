import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/payment/controllers/payment_controller.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_app_bar.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/order_summary_card.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_methods_card.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/terms_checkbox.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_action_buttons.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_shimmer.dart';
import 'package:hamdann71/feature/buyer/payment/views/widgets/payment_action_buttons_shimmer.dart';

class BuyerPaymentScreen extends StatelessWidget {
  BuyerPaymentScreen({super.key});

  final PaymentController controller = Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            PaymentAppBar(),

            // Scrollable Content with Refresh Indicator
            Expanded(
              child: Obx(
                () => controller.isLoading.value
                    ? _buildShimmerContent()
                    : _buildMainContent(),
              ),
            ),

            // Action Buttons
            Obx(
              () => controller.isLoading.value
                  ? PaymentActionButtonsShimmer()
                  : PaymentActionButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return RefreshIndicator(
      onRefresh: controller.refreshPaymentData,
      color: AppColors.primaryColor,
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
        child: Column(
          children: [
            SizedBox(height: 24.h),

            // Order Summary Card
            OrderSummaryCard(),

            SizedBox(height: 24.h),

            // Payment Methods Card
            PaymentMethodsCard(),

            SizedBox(height: 24.h),

            // Terms and Conditions Checkbox
            TermsCheckbox(),

            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
      child: PaymentShimmer(),
    );
  }
}
