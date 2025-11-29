import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_search_bar.dart';
import 'package:hamdann71/core/common/common_widgets/seller_common_dashboard_card.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/screen/order_details.dart';
import 'package:hamdann71/feature/seller/order/order_home/controller/order_home_controller.dart';
import 'package:hamdann71/feature/seller/order/order_home/view/widgets/seller_product.dart';
import 'package:hamdann71/feature/seller/order/order_home/view/widgets/troggle_ui.dart';

class SellerOrderHome extends StatelessWidget {
  const SellerOrderHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderHomeController>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
        child: Column(
          children: [
            CommonAppbar(title: 'Orders'),
            Expanded(
              child: Obx(
                () => RefreshIndicator(
                  onRefresh: () async {
                    // Call your controller method to fetch orders again
                    await controller.fetchOrders();
                    await controller.fetchOrderStats();
                  },
                  child: SingleChildScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(), // Important for RefreshIndicator
                    child: Column(
                      children: [
                        10.verticalSpace,
                        Row(
                          children: [
                            SellerCommonDashboardCard(
                              title: 'Total Orders',
                              count: controller.totalOrders.value.toString(),
                              assetPath: IconPath.totalProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.purple2A,
                            ),
                            10.horizontalSpace,
                            SellerCommonDashboardCard(
                              title: 'Pending Orders',
                              count: controller.pendingOrders.value.toString(),
                              assetPath: IconPath.totalvrient,
                              cncolor: Colors.white,
                              countcolor: AppColors.orange00,
                            ),
                          ],
                        ),
                        10.verticalSpace,
                        Row(
                          children: [
                            SellerCommonDashboardCard(
                              title: 'Total Sales',
                              count: controller.totalSales.value
                                  .toStringAsFixed(2),
                              assetPath: IconPath.activeProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.blueDE,
                            ),
                            10.horizontalSpace,
                            SellerCommonDashboardCard(
                              title: 'Returns',
                              count: controller.returnedOrders.value.toString(),
                              assetPath: IconPath.outofstockProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.red2A,
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        CommonSearchBar(
                          hintText: 'Search orders...',
                          controller: controller.searchTextController,
                          onChanged: controller.updateSearchQuery,
                        ),
                        SizedBox(height: 20),
                        StatusToggle(),
                        20.verticalSpace,
                        if (controller.isLoading.value)
                          ListView.separated(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: 4,
                            separatorBuilder: (_, __) => 12.verticalSpace,
                            itemBuilder: (_, __) =>
                                const SellerOrderCardShimmer(),
                          )
                        else if (controller.errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              controller.errorMessage.value,
                              style: TextStyle(
                                color: AppColors.red2A,
                                fontSize: 14.sp,
                              ),
                            ),
                          )
                        else if (controller.orders.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              controller.searchQuery.value.isNotEmpty
                                  ? 'No orders match your search.'
                                  : 'No orders found for this status.',
                              style: TextStyle(
                                color: AppColors.black1F,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.orders.length,
                            separatorBuilder: (_, __) => 12.verticalSpace,
                            itemBuilder: (context, index) {
                              final order = controller.orders[index];
                              return SellerOrderCard(
                                onTap: () => Get.to(
                                  () => OrderDetails(orderId: order.id),
                                ),
                                order: order,
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
