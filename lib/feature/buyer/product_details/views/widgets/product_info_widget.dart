import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';

class ProductInfoWidget extends StatelessWidget {
  const ProductInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Obx(() {
      final product = controller.product.value;
      final salesCount = product?.salesCount ?? 0;
      final reviewCount = product?.reviews?.length ?? 0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Title
          Text(
            product?.name ?? 'Product Name',
            style: getTextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF484848),
            ),
          ),

          SizedBox(height: AppSizes.szH16),

          // Seller Information Container
          Visibility(
            visible: product?.shopName != null && product!.shopName!.isNotEmpty,
            replacement: SizedBox.shrink(),
            child: Container(
              height: AppSizes.szH48,
              padding: EdgeInsets.symmetric(horizontal: AppSizes.szW12),
              decoration: BoxDecoration(
                color: const Color(0xFFE7EDEE),
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
              child: Row(
                children: [
                  // Store icon with background
                  Container(
                    width: AppSizes.szW24,
                    height: AppSizes.szH24,
                    padding: EdgeInsets.all(AppSizes.szR4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C4651),
                      borderRadius: BorderRadius.circular(AppSizes.szR25),
                    ),
                    child: Icon(
                      Icons.storefront,
                      size: AppSizes.szR16,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: AppSizes.szW8),
                  // Store name with underline
                  Expanded(
                    child: Text(
                      product?.shopName ?? 'Unknown Store',
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF0C4651),
                        // decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  // Store rating
                  Icon(
                    Icons.star,
                    size: AppSizes.szR16,
                    color: const Color(0xFFFFC107),
                  ),
                  SizedBox(width: AppSizes.szW4),
                  Text(
                    product?.shopReviews?.toStringAsFixed(1) ?? '0.0',
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF484848),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSizes.szH20),

          // Divider line
          Container(
            height: 1,
            width: double.infinity,
            color: const Color(0xFFE0E0E0),
          ),

          SizedBox(height: AppSizes.szH20),

          // Price and Rating Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Price Row with conditional rendering based on available prices
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Main price - prefer newPrice when the key exists, otherwise price
                  Text(
                    'AED ${(product != null ? (product.hasNewPriceKey ? (product.newPrice ?? 0.0) : (product.hasPriceKey ? (product.price ?? 0.0) : 0.0)) : 0.0).toStringAsFixed(2)}',
                    style: getTextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),

                  // Strikethrough price - only show when both keys exist (price and newPrice)
                  if (product != null &&
                      product.hasPriceKey &&
                      product.hasNewPriceKey)
                    Text(
                      'AED ${(product.price ?? 0.0).toStringAsFixed(2)}',
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF898989),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),

              SizedBox(height: AppSizes.szH16),

              // Rating and Reviews Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Stars and rating
                  Row(
                    children: [
                      // 5 Stars
                      Row(
                        children: List.generate(
                          5,
                          (index) => Padding(
                            padding: EdgeInsets.only(right: AppSizes.szW4),
                            child: Icon(
                              index < (product?.averageRating ?? 0).floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              size: AppSizes.szR20,
                              color: const Color(0xFFFFC107),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: AppSizes.szW12),

                      // Rating text
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${product?.averageRating?.toStringAsFixed(1) ?? '0.0'} ',
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF484848),
                              ),
                            ),
                            TextSpan(
                              text: '($reviewCount Reviews)',
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF898A8E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Sold count
                  Text(
                    '$salesCount Sold',
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B8E23), // Green color
                    ),
                  ),
                ],
              ),

              SizedBox(height: AppSizes.szH16),

              // Product Description
              Text(
                product?.description ??
                    'Lorem ipsum dolor sit amet consectetur. Tellus sit enim nisi sapien.',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF565656),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}
