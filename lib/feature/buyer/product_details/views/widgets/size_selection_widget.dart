import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class SizeSelectionWidget extends StatelessWidget {
  const SizeSelectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Obx(() {
      final sizes = controller.product.value?.availableSizes;

      // Don't show if sizes are null or empty
      if (sizes == null || sizes.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Size',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: AppSizes.szH16),
          Wrap(
            spacing: AppSizes.szW10,
            runSpacing: AppSizes.szH10,
            children: List.generate(
              sizes.length,
              (index) => Obx(
                () => GestureDetector(
                  onTap: () => controller.changeSelectedSize(index),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.szW20,
                      vertical: AppSizes.szH10,
                    ),
                    decoration: BoxDecoration(
                      color: controller.selectedSizeIndex.value == index
                          ? const Color(0xFF0C4651)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR8),
                      border: Border.all(
                        color: controller.selectedSizeIndex.value == index
                            ? const Color(0xFF0C4651)
                            : const Color(0xFFE0E0E0),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      sizes[index],
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: controller.selectedSizeIndex.value == index
                            ? Colors.white
                            : AppColors.textColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: AppSizes.szH24),
        ],
      );
    });
  }
}
