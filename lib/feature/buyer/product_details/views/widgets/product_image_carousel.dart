import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class ProductImageCarousel extends StatelessWidget {
  const ProductImageCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Obx(() {
      final images = controller.productImages;

      return Column(
        children: [
          // Main large image
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFE7EDEE)),
              child: Image.network(
                images[controller.selectedImageIndex.value],
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFE7EDEE),
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 60,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: AppSizes.szH16),

          // Thumbnail images row
          SizedBox(
            height: AppSizes.szW80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
              itemCount: images.length,
              separatorBuilder: (_, __) => SizedBox(width: 16.w),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => controller.changeSelectedImage(index),
                  child: Obx(() {
                    final isSelected =
                        controller.selectedImageIndex.value == index;
                    return Container(
                      width: AppSizes.szW80,
                      height: AppSizes.szW80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.szR12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.orange
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.szR8),
                        child: Image.network(
                          images[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFE7EDEE),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 24,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
