import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/recent_order_model.dart';

class RecentOrdersSection extends StatelessWidget {
  const RecentOrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Orders',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),
            GestureDetector(
              onTap: () => controller.onViewAllPressed('recent orders'),
              child: Text(
                'View All',
                style: getTextStyle(
                  fontSize: AppSizes.font14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkTeal,
                  height: 1.3,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: AppSizes.szH20),

        /// orders list
        Obx(() {
          final List<RecentOrderModel> candidateOrders =
              controller.recentOrdersPreview.isNotEmpty
              ? controller.recentOrdersPreview
              : controller.recentOrders.take(3).toList();

          if (controller.isRecentOrdersPreviewLoading.value &&
              candidateOrders.isEmpty) {
            return const _RecentOrdersLoading();
          }

          if (controller.recentOrdersPreviewError.value.isNotEmpty &&
              candidateOrders.isEmpty) {
            return _RecentOrdersMessage(
              message: controller.recentOrdersPreviewError.value,
              icon: Icons.error_outline,
              color: AppColors.red2A,
            );
          }

          if (candidateOrders.isEmpty) {
            return const _RecentOrdersMessage(
              message: 'No orders yet.',
              icon: Icons.inventory_2_outlined,
              color: AppColors.gray66,
            );
          }

          final visibleOrders = candidateOrders.take(3).toList();

          return Column(
            children: visibleOrders
                .map((order) => _buildOrderItem(order, controller))
                .toList(),
          );
        }),
      ],
    );
  }

  /// helper method to build order item
  Widget _buildOrderItem(
    RecentOrderModel order,
    SellerHomeController controller,
  ) {
    final statusConfig = controller.statusColorConfig(order.status);
    final primaryItem = order.primaryItem;
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.szH12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSizes.szW16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// order id, date and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderNumber,
                      style: getTextStyle(
                        fontSize: AppSizes.font16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black56,
                        letterSpacing: -0.32,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: AppSizes.szH4),
                    Text(
                      controller.formatOrderDate(order.dateIso),
                      style: getTextStyle(
                        fontSize: AppSizes.font12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subtitle89,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),

                /// status badge
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.szW10,
                    vertical: AppSizes.szH10,
                  ),
                  decoration: BoxDecoration(
                    color: Color(statusConfig['background'] ?? 0x1A2F7EEF),
                    borderRadius: BorderRadius.circular(AppSizes.szR8),
                  ),
                  child: Text(
                    controller.orderStatusLabel(order.status),
                    style: getTextStyle(
                      fontSize: AppSizes.font12,
                      fontWeight: FontWeight.w500,
                      color: Color(statusConfig['color'] ?? 0xff2F7EEF),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: AppSizes.szH16),

            /// product info
            Row(
              children: [
                /// product image
                CachedImageWidget(
                  imageUrl: primaryItem?.imageUrl ?? '',
                  width: AppSizes.szW50,
                  height: AppSizes.szH50,
                  borderRadius: BorderRadius.circular(AppSizes.szR8),
                ),

                SizedBox(width: AppSizes.szW6),

                /// product details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryItem?.name ?? 'Product',
                        style: getTextStyle(
                          fontSize: AppSizes.font16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black56,
                          letterSpacing: -0.32,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: AppSizes.szH2),
                      Text(
                        'Qty ${primaryItem?.quantity ?? 0}',
                        style: getTextStyle(
                          fontSize: AppSizes.font12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.subtitle89,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: AppSizes.szH2),
                      Text(
                        controller.formatOrderAmount(
                          order.totalAmount,
                          order.currency,
                        ),
                        style: getTextStyle(
                          fontSize: AppSizes.font12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B8E23), // olivedrab
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 28.h),
                  child: GestureDetector(
                    onTap: () => controller.onOrderDetailsPressed(order),
                    child: Row(
                      children: [
                        Text(
                          'Details',
                          style: getTextStyle(
                            fontSize: AppSizes.font16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.darkTeal,
                            height: 1.3,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        SizedBox(width: AppSizes.szW4),
                        Icon(
                          Icons.arrow_forward,
                          size: AppSizes.szH16,
                          color: AppColors.darkTeal,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentOrdersMessage extends StatelessWidget {
  const _RecentOrdersMessage({
    required this.message,
    required this.icon,
    required this.color,
  });

  final String message;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.szH24),
      child: Column(
        children: [
          Icon(icon, color: color, size: AppSizes.szH32),
          SizedBox(height: AppSizes.szH12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: AppSizes.font14,
              fontWeight: FontWeight.w500,
              color: AppColors.gray66,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersLoading extends StatelessWidget {
  const _RecentOrdersLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (_) => const _RecentOrderSkeleton()),
    );
  }
}

class _RecentOrderSkeleton extends StatelessWidget {
  const _RecentOrderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.szH12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      padding: EdgeInsets.all(AppSizes.szW16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: AppSizes.szH14,
            width: AppSizes.szW120,
            decoration: BoxDecoration(
              color: AppColors.gray8E.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
          ),
          SizedBox(height: AppSizes.szH12),
          Container(
            height: AppSizes.szH10,
            width: AppSizes.szW80,
            decoration: BoxDecoration(
              color: AppColors.gray8E.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
          ),
          SizedBox(height: AppSizes.szH20),
          Row(
            children: [
              Container(
                width: AppSizes.szW50,
                height: AppSizes.szH50,
                decoration: BoxDecoration(
                  color: AppColors.gray8E.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSizes.szR8),
                ),
              ),
              SizedBox(width: AppSizes.szW12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: AppSizes.szH12,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.gray8E.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppSizes.szR8),
                      ),
                    ),
                    SizedBox(height: AppSizes.szH8),
                    Container(
                      height: AppSizes.szH10,
                      width: AppSizes.szW80,
                      decoration: BoxDecoration(
                        color: AppColors.gray8E.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppSizes.szR8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
