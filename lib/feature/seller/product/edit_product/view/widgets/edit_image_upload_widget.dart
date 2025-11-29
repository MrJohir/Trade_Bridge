import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/edit_product/controller/edit_product_controller.dart';

class EditImageUploadWidget extends StatelessWidget {
  const EditImageUploadWidget({super.key, required this.controller});

  final EditProductController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          final File? newMain = controller.newMainImage.value;
          final List<String> existing = controller.existingImages;

          if (newMain != null) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    newMain,
                    width: double.infinity,
                    height: 250.h,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: controller.removeNewMainImage,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(6.r),
                      child: Icon(Icons.close, color: Colors.white, size: 18.r),
                    ),
                  ),
                ),
              ],
            );
          }

          if (existing.isNotEmpty) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedImageWidget(
                imageUrl: existing.first,
                width: double.infinity,
                height: 250.h,
                fit: BoxFit.cover,
              ),
            );
          }

          return Container(
            width: double.infinity,
            height: 237.h,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E5E5),
              border: Border.all(color: const Color(0xFFB3B3B3)),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100.w,
                  height: 100.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.image, size: 50.sp, color: Colors.grey),
                ),
                SizedBox(height: 16.h),
                Text(
                  'No main image available',
                  style: getTextStyle(fontSize: 14, color: AppColors.gray66),
                ),
              ],
            ),
          );
        }),

        SizedBox(height: 12.h),

        CommonButton(
          icon: Icons.camera_alt,
          text: 'Change Main Image',
          onTap: controller.pickMainImage,
        ),

        SizedBox(height: 16.h),

        Obx(() {
          final List<String> existing = controller.existingImages;
          final List<File> newImages = controller.newGalleryImages;

          if (existing.length <= 1 && newImages.isEmpty) {
            return const SizedBox.shrink();
          }

          final thumbnails = <Widget>[];

          if (existing.length > 1) {
            for (var image in existing.skip(1)) {
              thumbnails.add(
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: CachedImageWidget(
                    imageUrl: image,
                    width: 90.w,
                    height: 90.h,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            }
          }

          for (var i = 0; i < newImages.length; i++) {
            thumbnails.add(
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.file(
                      newImages[i],
                      width: 90.w,
                      height: 90.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => controller.removeGalleryImage(i),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        padding: EdgeInsets.all(4.r),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14.r,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final hasThumbnails = thumbnails.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasThumbnails)
                SizedBox(
                  height: 100.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: thumbnails.length,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemBuilder: (_, index) => thumbnails[index],
                  ),
                ),
              if (hasThumbnails) SizedBox(height: 12.h),
              CommonButton(
                icon: Icons.add,
                text: 'Add More Images',
                onTap: controller.pickGalleryImages,
                color: Colors.white,
                textcolor: AppColors.buttontext,
                bordercolor: AppColors.buttontext,
              ),
            ],
          );
        }),
      ],
    );
  }
}
