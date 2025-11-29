import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class SellerProductImageCarousel extends StatelessWidget {
  const SellerProductImageCarousel({
    super.key,
    required this.images,
    required this.selectedIndex,
  });

  final List<String> images;
  final RxInt selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Container(
        color: const Color(0xFFE7EDEE),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported_outlined,
                size: 48.r,
                color: Colors.grey,
              ),
              SizedBox(height: AppSizes.szH12),
              const Text('No product images available'),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Obx(() {
            final index = selectedIndex.value >= images.length
                ? images.length - 1
                : selectedIndex.value;
            return CachedImageWidget(
              imageUrl: images[index],
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: _fallbackImage(),
            );
          }),
        ),
        SizedBox(height: AppSizes.szH16),
        SizedBox(
          height: AppSizes.szW80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
            itemCount: images.length,
            separatorBuilder: (_, __) => SizedBox(width: 16.w),
            itemBuilder: (_, index) {
              return GestureDetector(
                onTap: () => selectedIndex.value = index,
                child: Obx(() {
                  final isSelected = selectedIndex.value == index;
                  return Container(
                    width: AppSizes.szW80,
                    height: AppSizes.szW80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.szR12),
                      border: Border.all(
                        color: isSelected ? Colors.orange : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: CachedImageWidget(
                      imageUrl: images[index],
                      borderRadius: BorderRadius.circular(AppSizes.szR8),
                      fit: BoxFit.cover,
                      errorWidget: _fallbackThumb(),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _fallbackImage() {
    return Container(
      color: const Color(0xFFE7EDEE),
      child: const Center(
        child: Icon(Icons.broken_image_outlined, size: 60, color: Colors.grey),
      ),
    );
  }

  Widget _fallbackThumb() {
    return Container(
      color: const Color(0xFFE7EDEE),
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 24, color: Colors.grey),
      ),
    );
  }
}
