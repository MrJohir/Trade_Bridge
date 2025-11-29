import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class BottomActionButtons extends StatelessWidget {
  const BottomActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6.6, sigmaY: 6.6),
        child: Container(
          padding: EdgeInsets.all(AppSizes.szW16),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1)),
          child: Row(
            children: [
              // Add to Cart Button
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.addToCart(),
                  child: Container(
                    // height: AppSizes.szH48,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.szW16, // reduced from szW40
                      vertical: AppSizes.szH15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(AppSizes.szR20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min, // prevent overflow
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: AppSizes.szR20,
                          color: const Color(0xFF0C4651),
                        ),
                        SizedBox(width: AppSizes.szW8),
                        Flexible(
                          child: Text(
                            'Add To Cart',
                            overflow: TextOverflow.ellipsis,
                            style: getTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0C4651),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: AppSizes.szW10),

              // Buy Now Button
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.buyNow(),
                  child: Container(
                    // height: AppSizes.szH48,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.szW16, // reduced from szW40
                      vertical: AppSizes.szH15,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C4651),
                      borderRadius: BorderRadius.circular(AppSizes.szR20),
                    ),
                    child: Center(
                      child: Text(
                        'Buy Now',
                        overflow: TextOverflow.ellipsis,
                        style: getTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFE7EDEE),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
