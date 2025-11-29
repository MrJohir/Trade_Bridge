import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';

class InventoryStatusSection extends StatelessWidget {
  const InventoryStatusSection({super.key});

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
                'Inventory Status',
                style: getTextStyle(
                  fontSize: AppSizes.font20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black56,
                  height: 1.3,
                ),
              ),
              GestureDetector(
                onTap: () => controller.onViewAllPressed('inventory'),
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

          /// inventory items
          Obx(() {
            // Show loading indicator
            if (controller.isInventoryLoading.value) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: CircularProgressIndicator(color: AppColors.darkTeal),
                ),
              );
            }

            // Show error message
            if (controller.inventoryError.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: Text(
                    controller.inventoryError.value,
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
            if (controller.inventoryItems.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.szH20),
                  child: Text(
                    'No inventory data available',
                    style: getTextStyle(
                      fontSize: AppSizes.font14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.gray,
                    ),
                  ),
                ),
              );
            }

            // Show inventory items
            return Column(
              children: controller.inventoryItems
                  .map((item) => _buildInventoryItem(item))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  /// helper method to build inventory item
  Widget _buildInventoryItem(Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.szH16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// item name
          Text(
            item['name'] ?? '',
            style: getTextStyle(
              fontSize: AppSizes.font16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF666666),
              letterSpacing: -0.32,
              height: 1.3,
            ),
          ),

          SizedBox(height: AppSizes.szH2),

          /// progress bar and remaining count
          Row(
            children: [
              /// progress bar
              Expanded(
                child: Container(
                  height: AppSizes.szH8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E5E5),
                    borderRadius: BorderRadius.circular(AppSizes.szR4),
                  ),
                  child: Stack(
                    children: [
                      /// background bar
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E5E5),
                          borderRadius: BorderRadius.circular(AppSizes.szR4),
                        ),
                      ),

                      /// progress bar
                      FractionallySizedBox(
                        widthFactor: item['progress'] ?? 0.0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.darkTeal,
                            borderRadius: BorderRadius.circular(AppSizes.szR4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: AppSizes.szW12),

              /// remaining count
              Text(
                '${item['remaining']} left',
                style: getTextStyle(
                  fontSize: AppSizes.font14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.gray,
                  letterSpacing: -0.28,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
