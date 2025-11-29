import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/controller/request_refund_controller.dart';

class AddPhotoWidget extends StatelessWidget {
  const AddPhotoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = RequestRefundController.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title and description
        Text(
          'Upload image',
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A), // Jet Black
          ),
        ),

        SizedBox(height: 12.h),

        Text(
          'Please upload clear images showing the product\'s condition. Maximum 5 images, 5MB each (JPG, PNG).',
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(
              0xFF484848,
            ), // Foundation /Jet Black/jet black-400
          ),
        ),

        SizedBox(height: 16.h),

        // Images grid
        Obx(() {
          return Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              // Add photo button (always visible if less than 5 images)
              if (controller.selectedImages.length < 5)
                _buildAddPhotoButton(controller),

              // Selected images
              ...controller.selectedImages.asMap().entries.map((entry) {
                final index = entry.key;
                final image = entry.value;
                return _buildImageItem(image, index, controller);
              }),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildAddPhotoButton(RequestRefundController controller) {
    return GestureDetector(
      onTap: controller.showImagePickerBottomSheet,
      child: Container(
        width: 132.w,
        height: 108.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFB3B3B3),
            style: BorderStyle.solid,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Add icon
            Container(
              width: 48.w,
              height: 48.h,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: Icon(
                Icons.add,
                size: 28.sp,
                color: const Color(0xFF666666),
              ),
            ),

            SizedBox(height: 8.h),

            // Add photo text
            Text(
              'Add photo',
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(
                  0xFF666666,
                ), // Foundation /Jet Black/jet black-300
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageItem(
    File image,
    int index,
    RequestRefundController controller,
  ) {
    return Container(
      width: 132.w,
      height: 108.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFB3B3B3), width: 1),
      ),
      child: Stack(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.file(
              image,
              width: 132.w,
              height: 108.h,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 132.w,
                  height: 108.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.image,
                    color: Colors.grey[600],
                    size: 24.sp,
                  ),
                );
              },
            ),
          ),

          // Remove button
          Positioned(
            top: 8.h,
            right: 8.w,
            child: GestureDetector(
              onTap: () => controller.removeImage(index),
              child: Container(
                width: 24.w,
                height: 24.h,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 16.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
