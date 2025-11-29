import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quantity',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),

        SizedBox(height: AppSizes.szH16),

        Container(
          padding: EdgeInsets.all(AppSizes.szR8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEFEFE),
            borderRadius: BorderRadius.circular(AppSizes.szR25),
            border: Border.all(color: const Color(0xFFE5E5E5), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decrease button
              GestureDetector(
                onTap: () => controller.decrementQuantity(),
                child: Container(
                  width: AppSizes.szW44,
                  height: AppSizes.szH44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EDEE),
                    borderRadius: BorderRadius.circular(AppSizes.szR25),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.remove,
                      size: AppSizes.szR20,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                ),
              ),

              SizedBox(width: AppSizes.szW16),

              // Quantity display
              Obx(
                () => Container(
                  width: AppSizes.szW44,
                  height: AppSizes.szH44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEAEA),
                    borderRadius: BorderRadius.circular(AppSizes.szR25),
                    border: Border.all(
                      color: const Color(0xFFBDBDBD),
                      width: 0.357,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      controller.quantity.value.toString(),
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2A2A2A),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: AppSizes.szW16),

              // Increase button
              GestureDetector(
                onTap: () => controller.incrementQuantity(),
                child: Container(
                  width: AppSizes.szW44,
                  height: AppSizes.szH44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EDEE),
                    borderRadius: BorderRadius.circular(AppSizes.szR25),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add,
                      size: AppSizes.szR20,
                      color: const Color(0xFF0C4651),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
