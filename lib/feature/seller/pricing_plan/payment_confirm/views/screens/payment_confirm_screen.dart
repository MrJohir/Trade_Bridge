import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/models/pricing_plan_model.dart';
import 'package:hamdann71/feature/seller/pricing_plan/payment_confirm/controllers/payment_confirm_controller.dart';
import 'package:hamdann71/feature/buyer/payment/views/screens/payment_webview_screen.dart';

class PaymentConfirmScreen extends StatefulWidget {
  const PaymentConfirmScreen({super.key, required this.plan, this.isYearly = false});

  final PricingPlanModel plan;
  final bool isYearly;

  @override
  State<PaymentConfirmScreen> createState() => _PaymentConfirmScreenState();
}

class _PaymentConfirmScreenState extends State<PaymentConfirmScreen> {
  late final PaymentConfirmController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<PaymentConfirmController>()) {
      Get.delete<PaymentConfirmController>();
    }
    controller = Get.put(PaymentConfirmController(widget.plan, isYearly: widget.isYearly));
  }

  @override
  void dispose() {
    if (Get.isRegistered<PaymentConfirmController>()) {
      Get.delete<PaymentConfirmController>();
    }
    super.dispose();
  }

  Future<void> _handleContinueToCheckout() async {
    final checkoutUrl = await controller.initiateStripeSubscription();
    
    if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
      // Navigate to payment webview
      Get.to(
        () => const PaymentWebviewScreen(),
        arguments: {'checkoutUrl': checkoutUrl},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final features = widget.plan.getFeaturesForType(widget.isYearly);
    final price = widget.plan.getFormattedPriceForType(widget.isYearly);
    final duration = widget.plan.getDurationForType(widget.isYearly);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonAppbar(
                title: 'Pay & Confirm',
                showBackButton: true,
                onBackTap: () => Get.back(),
              ),
              SizedBox(height: 24.h),
              Text(
                widget.plan.title,
                style: getTextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Perfect for growing businesses',
                style: getTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.gray66,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 24.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: price,
                            style: getTextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textColor,
                            ),
                          ),
                          TextSpan(
                            text: duration,
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.gray66,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Includes:',
                      style: getTextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColor,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (features.isNotEmpty) ...[
                      ...features
                          .take(3)
                          .map(
                            (feature) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 8.r,
                                    height: 8.r,
                                    margin: EdgeInsets.only(top: 6.h),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.darkTeal,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Text(
                                      feature,
                                      style: getTextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.black56,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      if (features.length > 3)
                        Text(
                          '+ ${features.length - 3} more features',
                          style: getTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.gray66,
                          ),
                        ),
                    ] else
                      Text(
                        'No features available',
                        style: getTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.gray66,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              Text(
                'Payment Method',
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                width: double.infinity,
                height: 64.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.r),
                  border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFA7AEC1).withValues(alpha: 0.1),
                      blurRadius: 60,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Stripe',
                    style: getTextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF635BFF),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              CommonButton(
                text: 'Continue to Checkout',
                onTap: _handleContinueToCheckout,
                color: AppColors.darkTeal,
                textcolor: AppColors.brightYellow,
              ),
           
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
