import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/reusable_chart_widget.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/controller/analytics_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/controller/single_seller_promotion_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/single_seller_promotion_model.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/widgets/sales_item_shimmer.dart';
import '../models/analytics_models.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AnalyticsController controller = Get.put(AnalyticsController());
    final SingleSellerPromotionController promotionController = Get.find<SingleSellerPromotionController>();

    // Initialize sales trends data
    controller.loadSalesTrendsData();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16.w, right: 16.w),
          child: Column(
            children: [
              CommonAppbar(title: 'Analytics', showBackButton: true),
              16.verticalSpace,
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _onRefresh(controller),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMetricsGrid(controller),
                        20.verticalSpace,
                        // WalletCard(amount: 1000, onWithdraw: () {}),
                        20.verticalSpace,
                        _buildSectionHeader('Sale Trends'),
                        16.verticalSpace,
                        _buildSalesTrendsChart(controller),
                        20.verticalSpace,

                        20.verticalSpace,

                        // CustomerInsightsGraph(
                        //   newCustomerPercentage: 30,
                        //   returningCustomerPercentage: 60,
                        // ),
                        // _buildAverageCustomerSpend(controller),
                        30.verticalSpace,
                        // _buildConversionFunnel(
                        //   viewProgress: controller.viewProgress,
                        //   detailsViewProgress: controller.detailsViewProgress,
                        //   addToCartProgress: controller.addToCartProgress,
                        //   purchaseProgress: controller.purchaseProgress,
                        // ),
                        20.verticalSpace,
                        _buildSectionHeader('Promotions Analytics'),
                        16.verticalSpace,
                        _buildPromotionsAnalyticsChart(controller),
                        20.verticalSpace,
                        _buildSalesListView(promotionController),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handle refresh indicator pull-to-refresh
  Future<void> _onRefresh(AnalyticsController controller) async {
    await Future.wait([
      controller.loadSellerStatistics(),
      controller.loadSalesTrendsData(),
      controller.loadPromotionsAnalyticsData(),
    ]);
  }

  // ---------------- Section Header ----------------
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: getTextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.black1F,
      ),
    );
  }

  // ---------------- Metrics Grid ----------------
  Widget _buildMetricsGrid(AnalyticsController controller) {
    return Obx(() {
      final metrics = controller.computedMetrics;
      
      return Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.8,
            ),
            itemCount: metrics.length,
            itemBuilder: (context, index) {
              final metric = metrics[index];
              return _buildMetricCard(metric);
            },
          ),
          if (metrics.isNotEmpty && metrics.length > 4) ...[
            20.verticalSpace,
            // _buildMetricCard(metrics.last),
          ],
        ],
      );
    });
  }

  Widget _buildMetricCard(MetricItem metric) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white1DC),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  metric.title,
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.gray66,
                  ),
                ),
              ),
              if (metric.percentage.isNotEmpty)
                Text(
                  "${metric.isPositive ? '+' : '-'}${metric.percentage}",
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: metric.isPositive
                        ? AppColors.green81
                        : AppColors.red2A,
                  ),
                ),
            ],
          ),
          Text(
            metric.value,
            style: getTextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: AppColors.black1F,
            ),
          ),
        ],
      ),
    );
  }

  // Removed unused methods _buildCountView and _buildRatingView

  // ---------------- Sales Trends Chart ----------------
  Widget _buildSalesTrendsChart(AnalyticsController controller) {
    return Obx(() {
      return ReusableChartWidget(
        chartModel: controller.salesTrendsModel.value,
        showDropdown: false,
        height: 350,
        onRefresh: controller.refreshSalesTrends,
      );
    });
  }

  // ---------------- Promotions Analytics Chart ----------------
  Widget _buildPromotionsAnalyticsChart(AnalyticsController controller) {
    return Obx(() {
      return ReusableChartWidget(
        chartModel: controller.promotionsModel.value,
        showDropdown: false,
        height: 350,
        onRefresh: controller.loadPromotionsAnalyticsData,
      );
    });
  }

  // ---------------- Average Customer Spend ----------------
  // Widget _buildAverageCustomerSpend(AnalyticsController controller) {
  //   final isPositive = controller.isSpendPositive;
  //   final changePercentage = controller.averageSpendChange;
  //   final spendValue = controller.averageCustomerSpend;

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         'Average Customer Spend',
  //         style: getTextStyle(
  //           fontSize: 20,
  //           fontWeight: FontWeight.w500,
  //           color: AppColors.black1F,
  //         ),
  //       ),
  //       10.verticalSpace,
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             '\$${spendValue.toStringAsFixed(2)}',
  //             style: getTextStyle(
  //               fontSize: 24,
  //               fontWeight: FontWeight.w600,
  //               color: AppColors.black1F,
  //             ),
  //           ),
  //           Row(
  //             children: [
  //               Icon(
  //                 isPositive ? Icons.arrow_upward : Icons.arrow_downward,
  //                 color: isPositive ? AppColors.green81 : AppColors.red2A,
  //                 size: 18,
  //               ),
  //               4.horizontalSpace,
  //               Text(
  //                 '${changePercentage.toStringAsFixed(0)}%',
  //                 style: getTextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.w500,
  //                   color: isPositive ? AppColors.green81 : AppColors.red2A,
  //                 ),
  //               ),
  //             ],
  //           ),
  //           SizedBox(),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // Removed unused _buildConversionFunnel and _buildStage methods

  // ---------------- Sales List ----------------
  Widget _buildSalesListView(SingleSellerPromotionController promotionController) {
    return Obx(() {
      if (promotionController.isLoading) {
        return Column(
          children: [
            16.verticalSpace,
            // Show shimmer loading for 3 items
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return const SalesItemShimmer();
              },
            ),
          ],
        );
      }

      return Column(
        children: [
          16.verticalSpace,
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: promotionController.promotions.length,
            itemBuilder: (context, index) {
              return _buildSalesItem(promotionController.promotions[index], promotionController);
            },
          ),
          // if (promotionController.promotions.isNotEmpty)
          //   Center(
          //     child: TextButton(
          //       onPressed: () {
          //         // Get.toNamed(AppRoute.getAllSalesScreen());
          //       },
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         children: [
          //           Text(
          //             'View All',
          //             style: getTextStyle(
          //               fontSize: 16,
          //               fontWeight: FontWeight.w500,
          //               color: AppColors.red2A,
          //               decoration: TextDecoration.underline,
          //             ),
          //           ),
          //           Icon(Icons.arrow_forward, color: AppColors.red2A),
          //         ],
          //       ),
          //     ),
          //   ),
        ],
      );
    });
  }

  Widget _buildSalesItem(PromotionData promotion, SingleSellerPromotionController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Container(
        padding: EdgeInsets.all(10.h),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.white1DC),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    promotion.promotionName ?? 'No Name',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.black1F,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: (promotion.isActive ?? false)
                        ? AppColors.green81.withValues(alpha: .1)
                        : AppColors.red2A.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Text(
                    controller.getPromotionStatus(promotion),
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: (promotion.isActive ?? false)
                          ? AppColors.green81
                          : AppColors.red2A,
                    ),
                  ),
                ),
              ],
            ),
            5.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.getFormattedDateRange(promotion),
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.gray66,
                  ),
                ),
                Text(
                  controller.getDiscountDisplay(promotion),
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.teal51,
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
