// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/pop_body.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:hamdann71/feature/buyer/order/controllers/order_controller.dart';
import 'package:hamdann71/feature/buyer/order/views/screens/order_details_screen.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/current_order_card.dart';
import 'package:hamdann71/feature/buyer/order/views/widgets/previous_order_card.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class MyOrderScreen extends StatelessWidget {
  const MyOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());

    return PopBody(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              /// -- App Bar
              _buildAppBar(),

              /// -- Orders Content
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(child: LoadingAnimationWidget.stretchedDots(color: AppColors.purple2A, size: 45));
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshOrders,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20.h),

                          /// -- Current Orders Section
                          _buildCurrentOrdersSection(controller),

                          SizedBox(height: 32.h),

                          /// -- Previous Orders Section
                          _buildPreviousOrdersSection(controller),

                          SizedBox(height: 24.h),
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

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          /// -- Back Button
          GestureDetector(
            onTap: () => BottomNavbarController.instance.backToHome(),
            child: Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(46.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 19.4,
                    offset: const Offset(5, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back,
                size: 24.sp,
                color: AppColors.textColor,
              ),
            ),
          ),

          /// -- Title
          Expanded(
            child: Center(
              child: Text(
                'My Orders',
                style: getTextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
            ),
          ),

          /// -- Spacer for balance
          SizedBox(width: 48.w),
        ],
      ),
    );
  }

  Widget _buildCurrentOrdersSection(OrderController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// -- Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Current Orders',
              style: getTextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
            if (controller.currentOrders.isNotEmpty)
              Text(
                '${controller.currentOrders.length} Active',
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B8E23),
                ),
              ),
          ],
        ),

        SizedBox(height: 20.h),

        /// -- Current Order Cards
        if (controller.currentOrders.isEmpty)
          _buildEmptyState('No current orders')
        else
          ...controller.currentOrders.map(
            (order) => Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: CurrentOrderCard(
                order: order,
                onViewDetails: () => Get.to(
                  () => OrderDetailsScreen(
                    orderId: order['id'] ?? order['_id'] ?? '',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPreviousOrdersSection(OrderController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// -- Section Header
        Text(
          'Previous Orders',
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),

        SizedBox(height: 20.h),

        /// -- Previous Order Cards
        if (controller.previousOrders.isEmpty)
          _buildEmptyState('No previous orders')
        else
          ...controller.previousOrders.map(
            (order) => Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: PreviousOrderCard(
                order: order,
                onReorder: () => controller.reorderItems(order['id']),
                onTapDetails: () => Get.to(
                  () => OrderDetailsScreen(
                    orderId: order['id'] ?? order['_id'] ?? '',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: Column(
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64.sp,
              color: AppColors.greyText,
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
