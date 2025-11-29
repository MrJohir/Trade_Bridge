import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';

class MarketingPromotionSection extends StatelessWidget {
  const MarketingPromotionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();

    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR16),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// section header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Marketing & Promotion',
                style: getTextStyle(
                  fontSize: AppSizes.font20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black56,
                  height: 1.3,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    controller.onViewAllPressed('marketing & promotion'),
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

          SizedBox(height: AppSizes.szH16),

          /// promotions list
          Obx(() {
            // Show loading indicator
            if (controller.isPromotionsLoading.value) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: CircularProgressIndicator(color: AppColors.darkTeal),
                ),
              );
            }

            // Show error message
            if (controller.promotionsError.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: Text(
                    controller.promotionsError.value,
                    style: getTextStyle(
                      fontSize: AppSizes.font14,
                      fontWeight: FontWeight.w400,
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            // Show empty state
            if (controller.promotions.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: Text(
                    'No promotions available',
                    style: getTextStyle(
                      fontSize: AppSizes.font14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.gray,
                    ),
                  ),
                ),
              );
            }

            // Show promotions list
            return Column(
              children: controller.promotions
                  .map((promotion) => _buildPromotionItem(promotion))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  /// helper method to build promotion item
  Widget _buildPromotionItem(Map<String, dynamic> promotion) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.szH12),
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
      ),
      child: Row(
        children: [
          /// promotion info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// icon and title
                Row(
                  children: [
                    Container(
                      width: AppSizes.szW40,
                      height: AppSizes.szH40,
                      decoration: BoxDecoration(
                        color: const Color(0x1A1565D8), // blue with opacity
                        borderRadius: BorderRadius.circular(AppSizes.szR8),
                      ),
                      child: Icon(
                        Icons.local_offer_outlined,
                        color: const Color(0xFF1565D8),
                        size: AppSizes.szH20,
                      ),
                    ),
                    SizedBox(width: AppSizes.szW12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            promotion['title'] ?? '',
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
                            promotion['description'] ?? '',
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
                  ],
                ),

                SizedBox(height: AppSizes.szH8),

                /// promotion details
                Text(
                  promotion['details'] ?? '',
                  style: getTextStyle(
                    fontSize: AppSizes.font12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.gray,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          /// active status badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.szW10,
              vertical: AppSizes.szH10,
            ),
            decoration: BoxDecoration(
              color: const Color(0x1A6B8E23), // green with opacity
              borderRadius: BorderRadius.circular(AppSizes.szR8),
            ),
            child: Text(
              promotion['status'] ?? 'Active',
              style: getTextStyle(
                fontSize: AppSizes.font12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B8E23), // olivedrab
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
