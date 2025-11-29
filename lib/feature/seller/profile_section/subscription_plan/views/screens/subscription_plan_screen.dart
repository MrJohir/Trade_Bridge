import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/controllers/subscription_plan_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/views/widgets/current_plan_indicator_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/views/widgets/subscription_plan_card_widget.dart';

class SubscriptionPlanScreen extends StatelessWidget {
  const SubscriptionPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SubscriptionPlanController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              /// app bar
              const CommonAppbar(
                title: 'Subscription Plan',
                showBackButton: true,
              ),

              SizedBox(height: 32.h),

              /// main content
              Expanded(
                child: Obx(() {
                  if (controller.isFetchingPlans.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          /// current plan indicator
                          CurrentPlanIndicatorWidget(),

                          SizedBox(height: 24.h),

                          /// subscription plans list
                          _buildPlansList(controller),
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

  /// build subscription plans list
  Widget _buildPlansList(SubscriptionPlanController controller) {
    return Obx(() {
      if (controller.expandedPlans.isEmpty) {
        return const Center(
          child: Text(
            'No subscription plans available',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        );
      }

      return Column(
        children: controller.expandedPlans.map((expandedPlan) {
          final isCurrentPlan = controller.isCurrentExpandedPlan(expandedPlan);
          final buttonText = controller.getButtonTextForExpandedPlan(expandedPlan);

          return Column(
            children: [
              SubscriptionPlanCardWidget(
                plan: expandedPlan['originalPlan'],
                expandedPlan: expandedPlan,
                isCurrentPlan: isCurrentPlan,
                buttonText: buttonText,
                onTap: controller.isLoading.value
                    ? () {}
                    : () => controller.selectExpandedPlan(expandedPlan),
              ),
              if (expandedPlan != controller.expandedPlans.last) SizedBox(height: 24.h),
            ],
          );
        }).toList(),
      );
    });
  }
}
