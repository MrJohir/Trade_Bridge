import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_recent_orders_controller.dart';
import 'package:hamdann71/feature/seller/home/models/recent_order_model.dart';

class SellerRecentOrdersScreen extends StatelessWidget {
  const SellerRecentOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SellerRecentOrdersController controller =
        Get.isRegistered<SellerRecentOrdersController>()
        ? Get.find<SellerRecentOrdersController>()
        : Get.put(SellerRecentOrdersController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            CommonAppbar(
              title: 'Recent Orders',
              showBackButton: true,
              onBackTap: () => Get.back(),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Obx(() {
                if (controller.isRecentOrdersLoading.value) {
                  return const _RecentOrdersListLoading();
                }

                if (controller.recentOrdersError.value.isNotEmpty) {
                  return _RecentOrdersListMessage(
                    icon: Icons.error_outline,
                    color: AppColors.red2A,
                    message: controller.recentOrdersError.value,
                  );
                }

                if (controller.recentOrders.isEmpty) {
                  return const _RecentOrdersListMessage(
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.gray66,
                    message:
                        'No recent orders yet. Once customers place orders, they will appear here.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => controller.refreshRecentOrders(),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 120 &&
                          controller.hasMoreRecentOrders &&
                          !controller.isRecentOrdersFetchingMore.value &&
                          !controller.isRecentOrdersLoading.value) {
                        controller.loadMoreRecentOrders();
                      }
                      return false;
                    },
                    child: Obx(
                      () => ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        itemBuilder: (context, index) {
                          if (index >= controller.recentOrders.length) {
                            return _RecentOrdersLoadMoreIndicator(
                              isLoading:
                                  controller.isRecentOrdersFetchingMore.value,
                              hasMore: controller.hasMoreRecentOrders,
                            );
                          }
                          final RecentOrderModel order =
                              controller.recentOrders[index];
                          return _RecentOrderTile(
                            order: order,
                            controller: controller,
                          );
                        },
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemCount:
                            controller.recentOrders.length +
                            (controller.isRecentOrdersFetchingMore.value
                                ? 1
                                : 0),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  const _RecentOrderTile({required this.order, required this.controller});

  final RecentOrderModel order;
  final SellerRecentOrdersController controller;

  @override
  Widget build(BuildContext context) {
    final statusConfig = controller.statusColorConfig(order.status);
    final item = order.primaryItem;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      padding: EdgeInsets.all(AppSizes.szW16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber,
                    style: getTextStyle(
                      fontSize: AppSizes.font16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black56,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: AppSizes.szH6),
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
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.szW10,
                  vertical: AppSizes.szH8,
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
          Row(
            children: [
              CachedImageWidget(
                imageUrl: item?.imageUrl ?? '',
                width: AppSizes.szW50,
                height: AppSizes.szH50,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
              SizedBox(width: AppSizes.szW12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item?.name ?? 'Product',
                      style: getTextStyle(
                        fontSize: AppSizes.font16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black56,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: AppSizes.szH4),
                    Text(
                      'Quantity: ${item?.quantity ?? 0}',
                      style: getTextStyle(
                        fontSize: AppSizes.font12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subtitle89,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: AppSizes.szH4),
                    Text(
                      controller.formatOrderAmount(
                        order.totalAmount,
                        order.currency,
                      ),
                      style: getTextStyle(
                        fontSize: AppSizes.font12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.olive23,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (order.items.length > 1) ...[
            SizedBox(height: AppSizes.szH12),
            Text(
              '+ ${order.items.length - 1} more item(s)',
              style: getTextStyle(
                fontSize: AppSizes.font12,
                fontWeight: FontWeight.w500,
                color: AppColors.subtitle89,
                height: 1.3,
              ),
            ),
          ],
          SizedBox(height: AppSizes.szH16),
          GestureDetector(
            onTap: () => controller.onOrderDetailsPressed(order),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View Details',
                  style: getTextStyle(
                    fontSize: AppSizes.font14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTeal,
                    decoration: TextDecoration.underline,
                  ),
                ),
                SizedBox(width: AppSizes.szW6),
                Icon(
                  Icons.arrow_forward,
                  size: AppSizes.szH16,
                  color: AppColors.darkTeal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersListMessage extends StatelessWidget {
  const _RecentOrdersListMessage({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48.r, color: color),
            SizedBox(height: 20.h),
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
      ),
    );
  }
}

class _RecentOrdersListLoading extends StatelessWidget {
  const _RecentOrdersListLoading();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: Container(
          height: 160.h, // Increased height to accommodate all children
          decoration: BoxDecoration(
            color: AppColors.offWhite,
            borderRadius: BorderRadius.circular(AppSizes.szR12),
            border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
          ),
          padding: EdgeInsets.all(AppSizes.szW16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order number shimmer
              Container(
                height: AppSizes.szH14,
                width: AppSizes.szW120,
                decoration: BoxDecoration(
                  color: AppColors.gray8E.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSizes.szR8),
                ),
              ),
              SizedBox(height: AppSizes.szH12),
              // Date shimmer
              Container(
                height: AppSizes.szH10,
                width: AppSizes.szW80,
                decoration: BoxDecoration(
                  color: AppColors.gray8E.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSizes.szR8),
                ),
              ),
              SizedBox(height: AppSizes.szH16),
              // Product image shimmer
              Row(
                children: [
                  Container(
                    height: AppSizes.szH50,
                    width: AppSizes.szW50,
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
                          width: 60.w,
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
        ),
      ),
    );
  }
}

class _RecentOrdersLoadMoreIndicator extends StatelessWidget {
  const _RecentOrdersLoadMoreIndicator({
    required this.isLoading,
    required this.hasMore,
  });

  final bool isLoading;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    if (!hasMore && !isLoading) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.szH12),
      child: Center(
        child: isLoading
            ? SizedBox(
                width: AppSizes.szW24,
                height: AppSizes.szH24,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                Icons.more_horiz,
                color: AppColors.subtitle89,
                size: AppSizes.szH20,
              ),
      ),
    );
  }
}
