import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class ColorSelectionWidget extends StatelessWidget {
  const ColorSelectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Obx(() {
      final colors = controller.product.value?.availableColors;

      // Don't show if colors are null or empty
      if (colors == null || colors.isEmpty) {
        return const SizedBox.shrink();
      }

      // Parse hex colors from API
      final List<Color> colorList = colors.map((colorHex) {
        try {
          // Remove # if present and parse hex color
          final hex = colorHex.replaceAll('#', '');
          return Color(int.parse('FF$hex', radix: 16));
        } catch (e) {
          // Fallback to grey if parsing fails
          return Colors.grey;
        }
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Color',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: AppSizes.szH16),
          Wrap(
            direction: Axis.horizontal,
            // spacing: AppSizes.szW10,
            runSpacing: AppSizes.szH10,
            children: List.generate(
              colorList.length,
              (index) => Obx(
                () => GestureDetector(
                  onTap: () => controller.changeSelectedColor(index),
                  child: Container(
                    margin: EdgeInsets.only(right: AppSizes.szW12),
                    width: AppSizes.szW40,
                    height: AppSizes.szH40,
                    decoration: BoxDecoration(
                      color: colorList[index],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: controller.selectedColorIndex.value == index
                            ? const Color(0xFF0C4651)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: controller.selectedColorIndex.value == index
                        ? Icon(
                            Icons.check,
                            color: Colors.white,
                            size: AppSizes.szR20,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
