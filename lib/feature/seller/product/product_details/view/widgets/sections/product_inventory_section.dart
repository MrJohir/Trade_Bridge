// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/product_details/controller/product_inventory_controller.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';

class ProductInventorySection extends StatelessWidget {
  const ProductInventorySection({super.key, required this.product});

  final SellerProductDetailModel product;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductInventoryController());

    // Fetch inventory data when widget builds
    controller.fetchInventory(product.id);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(width: 1, color: const Color(0xFFE5E5E5)),
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Text(
              'Inventory Management',
              style: TextStyle(
                color: const Color(0xFF333333),
                fontSize: 20.sp,
                fontWeight: FontWeight.w500,
                height: 1.30,
              ),
            ),
          ),

          // Content
          Obx(() {
            if (controller.isLoading.value) {
              return Padding(
                padding: EdgeInsets.all(40.r),
                child: const CircularProgressIndicator(
                  color: AppColors.primaryColor,
                ),
              );
            }

            if (controller.error.value.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  children: [
                    Text(
                      'Failed to load inventory',
                      style: TextStyle(fontSize: 14.sp, color: Colors.red),
                    ),
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: () => controller.fetchInventory(product.id),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final inventory = controller.inventory.value;

            return Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Available Stock with Progress Bar
                  _buildAvailableStockSection(inventory),

                  SizedBox(height: 32.h),

                  // Inventory Details
                  _buildInventoryDetails(inventory),

                  SizedBox(height: 32.h),

                  // Action Buttons
                  _buildActionButtons(context, controller),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAvailableStockSection(inventory) {
    final availableStock = inventory?.availableStock ?? 0;
    final percentage = inventory?.stockPercentage ?? 0.0;
    final isLowStock = inventory?.isLowStock ?? false;

    return Column(
      children: [
        // Available Stock Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available Stock',
              style: TextStyle(
                color: const Color(0xFF898A8E),
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                height: 1.50,
              ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$availableStock',
                    style: getTextStyle(
                      color: const Color(0xFF6B8E23),
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.20,
                    ),
                  ),
                  TextSpan(
                    text: ' Units',
                    style: getTextStyle(
                      color: const Color(0xFF898A8E),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.60,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: 32.h),

        // Progress Bar
        Stack(
          children: [
            // Background bar
            Container(
              width: double.infinity,
              height: 8.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5E5),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            // Progress bar
            FractionallySizedBox(
              widthFactor: percentage.clamp(0.0, 1.0),
              child: Container(
                height: 8.h,
                decoration: BoxDecoration(
                  color: isLowStock ? Colors.orange : const Color(0xFF08AD36),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInventoryDetails(inventory) {
    return Column(
      children: [
        _buildDetailRow('Stock Status', inventory?.stockStatus ?? '--'),
        SizedBox(height: 16.h),
        _buildDetailRow(
          'Low Stock Threshold',
          inventory != null ? '${inventory.lowStockThreshold} Units' : '--',
        ),
        SizedBox(height: 16.h),
        _buildDetailRow('Last Restock', inventory?.lastRestock ?? '--'),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF898A8E),
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            height: 1.50,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFF333333),
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            height: 1.30,
            letterSpacing: -0.32,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    ProductInventoryController controller,
  ) {
    return Row(
      children: [
        // Update Stock Button
        Expanded(
          child: Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: const Color(0xFF0C4651),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ElevatedButton(
              onPressed: () => _showUpdateStockDialog(context, controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C4651),
                foregroundColor: const Color(0xFFF8F7F2),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
              ),
              child: Text(
                '+ Update Stock',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.50,
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 16.w),

        // History Button
      ],
    );
  }

  void _showUpdateStockDialog(
    BuildContext context,
    ProductInventoryController controller,
  ) {
    final TextEditingController stockController = TextEditingController();

    Get.dialog(
      Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: 40.w,
          vertical: 24.h,
        ), // 👈 controls margin from screen edge
        backgroundColor: Colors.transparent,
        child: Container(
          width: 350.w, // 👈 custom dialog width (you can adjust)
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update Stock',
                style: getTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTeal,
                ),
              ),
              20.verticalSpace,
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'New Stock Quantity',
                  hintText: 'Enter stock quantity',
                  border: OutlineInputBorder(),
                ),
              ),
              24.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel'),
                  ),
                  12.horizontalSpace,
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkTeal,
                    ),
                    onPressed: () async {
                      final newStock = int.tryParse(stockController.text);
                      if (newStock != null && newStock >= 0) {
                        Get.back();

                        // Show loading indicator
                        Get.dialog(
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          ),
                          barrierDismissible: false,
                        );

                        // Call update stock API
                        final success = await controller.updateStock(
                          product.id,
                          newStock,
                        );

                        // Close loading dialog
                        Get.back();

                        if (success) {
                          Get.snackbar(
                            'Success',
                            'Stock updated successfully',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );
                        } else {
                          Get.snackbar(
                            'Error',
                            controller.error.value.isNotEmpty
                                ? controller.error.value
                                : 'Failed to update stock',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      } else {
                        Get.snackbar(
                          'Error',
                          'Please enter a valid stock quantity',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                    },
                    child: Text(
                      'Update',
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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

class _InventoryRow extends StatelessWidget {
  const _InventoryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF484848),
          ),
        ),
        Text(
          value.isEmpty ? '--' : value,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF565656),
          ),
        ),
      ],
    );
  }
}
