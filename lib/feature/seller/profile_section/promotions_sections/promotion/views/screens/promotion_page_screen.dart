import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/controllers/promotion_page_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/views/widgets/create_promotion_button_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/views/widgets/promotion_card_shimmer.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/views/widgets/promotion_card_widget.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/views/widgets/promotion_search_widget.dart';

class PromotionPageScreen extends StatelessWidget {
  /// promotions screen for seller to manage promotions
  const PromotionPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PromotionPageController controller = Get.put(
      PromotionPageController(),
    );

    return Scaffold(
      backgroundColor: AppColors.promotionBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              // app bar
              CommonAppbar(
                title: 'Promotions',
                showBackButton: true,
                onBackTap: () => Get.back(),
              ),

              SizedBox(height: 16.h),

              // search widget
              PromotionSearchWidget(
                controller: controller.searchController,
                onChanged: controller.searchPromotions,
              ),

              SizedBox(height: 32.h),

              // create new promotion button
              CreatePromotionButtonWidget(onTap: controller.createNewPromotion),

              SizedBox(height: 32.h),

              // promotions list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.fetchPromotions,
                  child: Obx(() {
                    // Show loading shimmer
                    if (controller.isLoading.value &&
                        controller.filteredPromotions.isEmpty) {
                      return ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: 5,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 16.h),
                        itemBuilder: (context, index) =>
                            const PromotionCardShimmer(),
                      );
                    }

                    // Show error message
                    if (controller.errorMessage.isNotEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64.sp,
                              color: AppColors.redError,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              controller.errorMessage.value,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.redError,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: controller.fetchPromotions,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.darkTeal,
                              ),
                              child: Text(
                                'Try Again',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Show empty state
                    if (controller.filteredPromotions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.local_offer_outlined,
                              size: 64.sp,
                              color: AppColors.gray,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'No promotions found',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.gray,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Create your first promotion',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.gray,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Show promotions list
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: controller.filteredPromotions.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 16.h),
                      itemBuilder: (context, index) {
                        final promotion = controller.filteredPromotions[index];

                        return PromotionCardWidget(
                          promotion: promotion,
                          index: index,
                          onPause: () => controller.pausePromotion(index),
                          onDetails: () =>
                              controller.viewPromotionDetails(index),
                        );
                      },
                    );
                  }),
                ),
              ),

              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
