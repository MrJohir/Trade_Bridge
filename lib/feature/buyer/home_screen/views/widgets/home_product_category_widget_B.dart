// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/common/widgets/shimmer_widgets.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/home_screen/controllers/buyer_home_screen_controller.dart';
import 'package:hamdann71/feature/buyer/product_category_details/views/screen/product_category_details_screen.dart';
class HomeProductCategoryWidget extends StatelessWidget {
   const HomeProductCategoryWidget({super.key});

  

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = BuyerHomeScreenController.instance;
      final categories = controller.categoryModelListRx;
      final isLoading = controller.isLoadingRx.value;

      // Show shimmer while loading and categories are empty
      if (isLoading && categories.isEmpty) {
        return const CategoryListShimmer();
      }

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 35.w,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var category in categories)
                GestureDetector(
                  onTap: () {
                    Get.to(
                      () => ProductCategoryDetailsScreen(
                        categoryName: category.name ?? '',
                      ),
                    );
                  },
                  child: Column(
                    children: [
                        Container(
                          height: 60.h,
                          width: 60.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(color: AppColors.gray.withValues(alpha: 0.20)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black2424.withValues(alpha: 0.06),
                                blurRadius: 6.r,
                                offset: Offset(0, 2.h),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: CachedImageWidget(
                              imageUrl: category.image ?? '',
                              fit: BoxFit.cover,
                              height: 60.h,
                              width: 60.w,
                              errorWidget: Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 24.r,
                                  color: AppColors.gray,
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 8.h),
                      Text(
                        category.name ?? '',
                        style: getTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black2424,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}
