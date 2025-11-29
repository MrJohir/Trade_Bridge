// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/order/controllers/order_controller.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/best_selling_product_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/screen/order_details.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/screens/seller_product_detail_screen.dart';
import 'package:shimmer/shimmer.dart';

class BestSellingProductsSection extends StatelessWidget {
  const BestSellingProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();
    final OrderController orderController = Get.put(OrderController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Best Selling Products',
              style: getTextStyle(
                fontSize: AppSizes.font20,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),
            GestureDetector(
              onTap: () => controller.onViewAllPressed('best selling products'),
              child: Text(
                'View All',
                style: getTextStyle(
                  fontSize: AppSizes.font14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkTeal,
                  height: 1.3,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: AppSizes.szH20),

        /// products list
        Obx(() {
          if (controller.isBestSellingPreviewLoading.value &&
              controller.bestSellingPreviewProducts.isEmpty) {
            return Column(
              children: List.generate(
                3,
                (_) => const _BestSellingSkeletonItem(),
              ),
            );
          }

          if (controller.bestSellingPreviewError.isNotEmpty) {
            return Center(
              child: Text(
                controller.bestSellingPreviewError.value,
                style: getTextStyle(
                  fontSize: AppSizes.font14,
                  color: AppColors.redError,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (controller.bestSellingPreviewProducts.isEmpty) {
            return Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.gray,
                    size: AppSizes.szH32,
                  ),
                  SizedBox(height: AppSizes.szH12),
                  Text(
                    "no Best Selling Products Yet",
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: AppSizes.font14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.gray66,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: controller.bestSellingPreviewProducts
                .take(3)
                .map((product) => _buildProductItem(product))
                .toList(),
          );
        }),
      ],
    );
  }

  /// helper method to build product item
  Widget _buildProductItem(BestSellingProductModel product) {
    return GestureDetector(
      onTap: () {
        Get.to(() => SellerProductDetailScreen(productId: product.id));
      },
      onLongPress: () {
        Get.to(() => OrderDetails);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: AppSizes.szH8),
        padding: EdgeInsets.all(AppSizes.szW8),
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppSizes.szR12),
          border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        ),
        child: Row(
          children: [
            /// product image
            CachedImageWidget(
              imageUrl: product.primaryImage,
              width: AppSizes.szW40,
              height: AppSizes.szH40,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(AppSizes.szR4),
              errorWidget: _FallbackImage(size: AppSizes.szH20),
            ),

            SizedBox(width: AppSizes.szW12),

            /// product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: getTextStyle(
                      fontSize: AppSizes.font16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black56,
                      letterSpacing: -0.32,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    'Sold: ${product.salesCount}',
                    style: getTextStyle(
                      fontSize: AppSizes.font12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF484848),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            /// price
            Text(
              "AED ${product.priceLabel}",
              style: getTextStyle(
                fontSize: AppSizes.font18,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackImage extends StatelessWidget {
  const _FallbackImage({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[300],
      child: Icon(Icons.image, color: Colors.grey[600], size: size),
    );
  }
}

class _BestSellingSkeletonItem extends StatelessWidget {
  const _BestSellingSkeletonItem();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.szH8),
      padding: EdgeInsets.all(AppSizes.szW8),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Row(
          children: [
            Container(
              width: AppSizes.szW40,
              height: AppSizes.szH40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR4),
              ),
            ),
            SizedBox(width: AppSizes.szW12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: AppSizes.szH12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH8),
                  Container(
                    height: AppSizes.szH10,
                    width: AppSizes.szW80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSizes.szW12),
            Container(
              height: AppSizes.szH14,
              width: AppSizes.szW40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
