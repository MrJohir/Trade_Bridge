import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/order_status_preview_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/screen/order_details.dart';

class OrderStatusSection extends StatelessWidget {
  const OrderStatusSection({super.key});

  static final RxString _expandedSection = ''.obs;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// section header
          Padding(
            padding: EdgeInsets.all(AppSizes.szW12),
            child: Text(
              'Order Status',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),
          ),

          /// order status items
          _buildOrderStatusItem(
            icon: Icons.article_outlined,
            iconBgColor: const Color(0xFFE7EDEE),
            title: 'New Orders',
            subtitle: () => '${controller.newOrders.value} orders waiting',
            count: controller.newOrders,
            previewList: controller.newOrderPreviews,
            controller: controller,
            isFirst: true,
          ),

          _buildOrderStatusItem(
            icon: Icons.access_time,
            iconBgColor: const Color(0xFFE7EDEE),
            title: 'Processing',
            subtitle: () =>
                '${controller.processingOrders.value} orders in progress',
            count: controller.processingOrders,
            previewList: controller.processingOrderPreviews,
            controller: controller,
          ),

          _buildOrderStatusItem(
            icon: Icons.done_all,
            iconBgColor: const Color(0xFFE7EDEE),
            title: 'Completed',
            subtitle: () =>
                '${controller.completedOrders.value} Orders completed',
            count: controller.completedOrders,
            previewList: controller.completedOrderPreviews,
            controller: controller,
            isLast: true,
          ),
        ],
      ),
    );
  }

  /// helper method to build order status item
  Widget _buildOrderStatusItem({
    required IconData icon,
    required Color iconBgColor,
    required String title,
    required String Function() subtitle,
    required RxInt count,
    required RxList<OrderStatusPreviewModel> previewList,
    required SellerHomeController controller,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Obx(() {
      final isExpanded = _expandedSection.value == title;
      final limit = previewList.length < 3 ? previewList.length : 3;
      final previews = limit > 0
          ? previewList.take(limit).toList()
          : <OrderStatusPreviewModel>[];

      return Container(
        padding: EdgeInsets.all(AppSizes.szW12),
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          border: Border(
            bottom: isLast
                ? BorderSide.none
                : const BorderSide(color: Color(0xFFEBEBEB), width: 1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppSizes.szR8),
              onTap: () {
                _expandedSection.value = isExpanded ? '' : title;
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.szH4),
                child: Row(
                  children: [
                    /// icon
                    Container(
                      width: AppSizes.szW32,
                      height: AppSizes.szH32,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: AppColors.textColor,
                        size: AppSizes.szH20,
                      ),
                    ),

                    SizedBox(width: AppSizes.szW12),

                    /// title and subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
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
                            subtitle(),
                            style: getTextStyle(
                              fontSize: AppSizes.font12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.subtitle89,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// count and arrow
                    Row(
                      children: [
                        Container(
                          width: AppSizes.szW32,
                          height: AppSizes.szH32,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              count.value.toString(),
                              style: getTextStyle(
                                fontSize: AppSizes.font16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkTeal,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: AppSizes.szW16),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: AppSizes.szH16,
                          color: AppColors.textColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            if (isExpanded && previews.isNotEmpty) ...[
              SizedBox(height: AppSizes.szH12),
              Column(
                children: previews
                    .map(
                      (order) => _OrderStatusPreviewTile(
                        order: order,
                        controller: controller,
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _OrderStatusPreviewTile extends StatelessWidget {
  const _OrderStatusPreviewTile({
    required this.order,
    required this.controller,
  });

  final OrderStatusPreviewModel order;
  final SellerHomeController controller;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(() => OrderDetails(orderId: order.id)),
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSizes.szH12),
        child: Row(
          children: [
            CachedImageWidget(
              imageUrl: order.primaryImage,
              width: AppSizes.szW40,
              height: AppSizes.szH40,
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            SizedBox(width: AppSizes.szW10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber.isNotEmpty ? order.orderNumber : 'Order',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: getTextStyle(
                      fontSize: AppSizes.font14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black56,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: AppSizes.szH4),
                  Text(
                    _formatDate(order.createdAt),
                    style: getTextStyle(
                      fontSize: AppSizes.font10,
                      fontWeight: FontWeight.w400,
                      color: AppColors.subtitle89,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSizes.szW8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatAmount(order.totalAmount, order.currency),
                  style: getTextStyle(
                    fontSize: AppSizes.font10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTeal,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: AppSizes.szH4),
                Text(
                  'Qty ${order.quantity}',
                  style: getTextStyle(
                    fontSize: AppSizes.font10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitle89,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double amount, String currency) {
    final bool isWhole = amount.truncateToDouble() == amount;
    final value = isWhole
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    final code = currency.isNotEmpty ? currency : 'AED';
    return '$code $value';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('MMM dd, yyyy').format(date.toLocal());
  }
}
