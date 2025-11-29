import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/controllers/choose_plan_controller.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/views/widgets/plan_card_widget.dart';
import 'package:hamdann71/routes/app_routes.dart';

class ChoosePlanScreen extends StatelessWidget {
  const ChoosePlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChoosePlanController());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              CommonAppbar(
                title: "Choose Your Plan",
                showBackButton: true,
                onBackTap: () {
                  Get.toNamed(AppRoute.getLoginScreen());
                  StorageService.logoutUser();
                },
              ),
              SizedBox(height: 20.h),

              /// Subscription type toggle (monthly/yearly)
              _buildSubscriptionTypeToggle(controller),

              SizedBox(height: 20.h),

              // scrollable content
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (controller.pricingPlans.isEmpty) {
                    return const Center(
                      child: Text(
                        'No subscription plans available',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshPlans,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          // pricing plans
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.pricingPlans.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 24.h),
                            itemBuilder: (context, index) {
                              final plan = controller.pricingPlans[index];
                              return PlanCardWidget(
                                plan: plan,
                                onGetStarted: () =>
                                    controller.selectPlan(index),
                              );
                            },
                          ),

                          SizedBox(height: 40.h),

                          // skip button
                          CommonButton(
                            text: "Back to Login",
                            onTap: () => controller.skipPlanSelection(),
                            color: AppColors.brightYellow,
                            textcolor: AppColors.darkTeal,
                          ),

                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build subscription type toggle (monthly/yearly)
  Widget _buildSubscriptionTypeToggle(ChoosePlanController controller) {
    return Obx(() {
      return Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: const Color(0xFFE0E0E1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (controller.isYearlySelected.value) {
                    controller.toggleSubscriptionType();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: !controller.isYearlySelected.value
                        ? const Color(0xFF0C4651)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Monthly',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: !controller.isYearlySelected.value
                          ? const Color(0xFFE6FF2A)
                          : const Color(0xFF898A8E),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (!controller.isYearlySelected.value) {
                    controller.toggleSubscriptionType();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: controller.isYearlySelected.value
                        ? const Color(0xFF0C4651)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Yearly',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: controller.isYearlySelected.value
                          ? const Color(0xFFE6FF2A)
                          : const Color(0xFF898A8E),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
