import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/reusable_chart_widget.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/create_promotion/views/screens/create_and_update_promotion_screen.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/controller/summer_sale_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/widgets/campain_details_card.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/widgets/top_performing_products_widget.dart';
import 'package:shimmer/shimmer.dart';

class SummerSale extends StatelessWidget {
  const SummerSale({
    super.key,
    required this.promotionId,
    required this.promotionname,
  });

  final String promotionId;
  final String promotionname;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      SummerSaleController(promotionId: promotionId),
      tag: promotionId,
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0),
          child: Column(
            children: [
              CommonAppbar(title: promotionname, showBackButton: true),
              16.verticalSpace,
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refreshPromotionDetails,
                  child: Obx(() {
                    // Show loading state
                    if (controller.isLoading.value &&
                        controller.promotionDetails.value == null) {
                      return _buildLoadingSkeleton();
                    }

                    // Show error state
                    if (controller.errorMessage.isNotEmpty) {
                      return _buildErrorView(
                        controller.errorMessage.value,
                        controller.fetchPromotionDetails,
                      );
                    }

                    // Show empty state
                    if (controller.promotionDetails.value == null) {
                      return _buildEmptyView();
                    }

                    final promotion = controller.promotionDetails.value!;

                    // Show promotion details
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildStatusCard(
                            status: promotion.statusText,
                            statusColor: Color(promotion.statusColor),
                            endDate: promotion.endDateText,
                          ),
                          20.verticalSpace,
                          CampaignDetailsCard(
                            title: promotion.promotionName,
                            duration: promotion.durationText,
                            discountType: promotion.discountTypeText,
                            discount: promotion.discountText,
                            redemptions: promotion.redemptionsText,
                            salesGenerated: promotion.salesGeneratedText,
                            targetProducts: promotion.targetProductsText,
                          ),
                          20.verticalSpace,
                          Text(
                            'Performance Matrices',
                            style: TextStyle(
                              color: const Color(0xFF484848),
                              fontSize: 20,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              height: 1.30,
                            ),
                          ),
                          20.verticalSpace,
                          Obx(() {
                            final analytics = controller.analyticsData.value;
                            final promotion = controller.promotionDetails.value!;
                            
                            return Row(
                              children: [
                                Expanded(
                                  child: buildStatCard(
                                    label: "Total Views",
                                    value: analytics?.totalViewsText ?? promotion.totalViewsText,
                                  ),
                                ),
                                10.horizontalSpace,
                                Expanded(
                                  child: buildStatCard(
                                    label: "Redemption Rate",
                                    value: analytics?.redemptionRate ?? promotion.clickThroughRateText,
                                  ),
                                ),
                              ],
                            );
                          }),
                          20.verticalSpace,
                          Text(
                            'Promotions Analytics',
                            style: TextStyle(
                              color: const Color(0xFF484848),
                              fontSize: 20,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              height: 1.30,
                            ),
                          ),
                          20.verticalSpace,
                          Obx(() {
                            if (controller.isAnalyticsLoading.value) {
                              return _buildShimmerBox(height: 350.h);
                            }
                            if (controller.analyticsErrorMessage.isNotEmpty) {
                              return _buildAnalyticsErrorView();
                            }
                            
                            // Add extra safety check for chart model
                            final chartModel = controller.chartModel.value;
                            if (chartModel.hasError) {
                              return _buildAnalyticsErrorView();
                            }
                            
                            return SizedBox(
                              height: 350.h,
                              child: ReusableChartWidget(
                                chartModel: chartModel,
                                height: 350,
                                onRefresh: controller.fetchAnalyticsData,
                              ),
                            );
                          }),
                          20.verticalSpace,
                          Obx(() {
                            final analytics = controller.analyticsData.value;
                            if (analytics != null && analytics.topPerformingProducts.isNotEmpty) {
                              return TopPerformingProductsWidget(
                                products: analytics.topPerformingProducts, maxItemsToShow: analytics.topPerformingProducts.length,
                              );
                            }
                            return const SizedBox();
                          }),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: Obx(() {
            final promotion = controller.promotionDetails.value;
            if (promotion == null) {
              return const SizedBox();
            }

            final bool isUpdating = controller.isStatusUpdating.value;
            final bool isActive = promotion.isActive;
            final pauseLabel = isActive
                ? 'Pause Promotion'
                : 'Resume Promotion';

            return Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: pauseLabel,
                    isLoading: isUpdating,
                    filled: false,
                    onTap: isUpdating ? null : controller.togglePromotionStatus,
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: _buildActionButton(
                    label: 'Edit Promotion',
                    isLoading: false,
                    filled: true,
                    onTap: () async {
                      final result = await Get.to(
                        () => CreatePromotionScreen(
                          isEdit: true,
                          promotion: promotion,
                        ),
                      );
                      if (result == true) {
                        await controller.fetchPromotionDetails();
                      }
                    },
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildShimmerBox(height: 48.h),
          20.verticalSpace,
          _buildShimmerBox(height: 200.h),
          20.verticalSpace,
          Row(
            children: [
              Expanded(child: _buildShimmerBox(height: 100.h)),
              10.horizontalSpace,
              Expanded(child: _buildShimmerBox(height: 100.h)),
            ],
          ),
          10.verticalSpace,
          Row(
            children: [
              Expanded(child: _buildShimmerBox(height: 100.h)),
              10.horizontalSpace,
              Expanded(child: _buildShimmerBox(height: 100.h)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerBox({required double height}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  Widget _buildErrorView(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.sp, color: AppColors.redError),
          16.verticalSpace,
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.redError),
          ),
          16.verticalSpace,
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkTeal,
            ),
            child: Text(
              'Try Again',
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_offer_outlined, size: 64.sp, color: AppColors.gray),
          16.verticalSpace,
          Text(
            'No promotion details found',
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.gray,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsErrorView() {
    final controller = Get.find<SummerSaleController>(tag: promotionId);
    return Container(
      height: 350.h,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_outlined, size: 48.sp, color: Colors.grey.shade400),
            12.verticalSpace,
            Text(
              'Analytics unavailable',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            4.verticalSpace,
            Text(
              controller.analyticsErrorMessage.value,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: controller.fetchAnalyticsData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatusCard({
    required String status,
    required Color statusColor,
    required String endDate,
    double width = 370,
    double height = 48,
  }) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: statusColor.withValues(alpha: 0.1), // light background
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: statusColor),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: (height / 2) - 8, // vertically center 16x16 icon
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: getTextStyle(
                    color: statusColor,
                    fontSize: 14,

                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            top: (height / 2) - 10,
            child: Text(
              'Ends on: $endDate',
              style: getTextStyle(
                color: Color(0xFF333333),
                fontSize: 14,

                fontWeight: FontWeight.w400,
                height: 1.5,
                letterSpacing: -0.28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatCard({
    required String label,
    required String value,
    double width = double.infinity,
    double height = 100,
  }) {
    return Container(
      width: width,
      height: height.h,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: getTextStyle(
                color: const Color(0xFF898A8E),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.5,
                letterSpacing: -0.28,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              value,
              style: getTextStyle(
                color: const Color(0xFF333333),
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool isLoading,
    required bool filled,
    required VoidCallback? onTap,
  }) {
    final bool isDisabled = onTap == null;
    final Color primaryColor = AppColors.primaryColor;
    final Color outlineColor = AppColors.darkTeal;
    final VoidCallback effectiveTap = onTap ?? () {};

    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: (isLoading || isDisabled) ? 0.6 : 1,
          child: CommonButton(
            text: isLoading ? 'Please wait...' : label,
            onTap: (isLoading || isDisabled) ? () {} : effectiveTap,
            color: filled ? primaryColor : Colors.transparent,
            bordercolor: filled ? Colors.transparent : outlineColor,
            textcolor: filled ? AppColors.buttontext : outlineColor,
          ),
        ),
        if (isLoading)
          SizedBox(
            height: 18.w,
            width: 18.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                filled ? AppColors.buttontext : outlineColor,
              ),
            ),
          ),
      ],
    );
  }
}
