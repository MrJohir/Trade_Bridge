import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_controller.dart';

class ImageUploadWidget extends StatelessWidget {
  const ImageUploadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find<ProductController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Image
        Obx(
          () => controller.selectedImage.value != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.file(
                    controller.selectedImage.value!,
                    width: double.infinity,
                    height: 250.h,
                    fit: BoxFit.cover,
                  ),
                )
              : Container(
                  width: double.infinity,
                  height: 237.h,
                  decoration: BoxDecoration(
                    color: Color(0xFFE5E5E5),
                    border: Border.all(color: Color(0xFFB3B3B3)),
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
                        child: Icon(
                          Icons.image,
                          size: 50.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: controller.pickMainImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.gray66,
                          elevation: 0,
                          side: BorderSide(color: Color(0xFF969696)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Choose Image',
                          style: getTextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.gray66,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Recommended Size: 1024x1024px',
                        style: getTextStyle(
                          fontSize: 14,
                          color: AppColors.gray8E,
                          letterSpacing: -0.28,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        SizedBox(height: 12.h),

        // Only show More Image button & horizontal list if main image is selected
        Obx(() {
          if (controller.selectedImage.value == null) return Container();

          return Column(
            children: [
              // Additional Images Horizontal List
              controller.selectedImages.isNotEmpty
                  ? SizedBox(
                      height: 100.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.selectedImages.length,
                        separatorBuilder: (_, __) => SizedBox(width: 10.w),
                        itemBuilder: (context, index) {
                          final file = controller.selectedImages[index];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.file(
                                  file,
                                  width: 100.w,
                                  height: 100.h,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () => controller.removeImage(index),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    )
                  : Container(),

              SizedBox(height: 12.h),

              // More Image Button
              CommonButton(
                icon: Icons.add,
                text: 'More Image',
                onTap: controller.pickMultipleImages,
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
