import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/home_screen/controllers/buyer_home_screen_controller.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/product_card.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/buyer_single_promortion_product_model.dart';
import 'package:hamdann71/feature/buyer/product_details/views/screens/product_details_screen.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class PromotionProductsScreen extends StatelessWidget {
  final String promotionId;
  final String promotionName;

  const PromotionProductsScreen({
    super.key,
    required this.promotionId,
    required this.promotionName,
  });

  @override
  Widget build(BuildContext context) {
    final BuyerHomeScreenController controller = BuyerHomeScreenController.instance;

    // Fetch promotion products when screen is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSinglePromotionProducts(promotionId);
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          promotionName,
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textColor),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: Obx(() {
        // Show loading indicator
        if (controller.isLoadingRx.value) {
          return Center(
            child: LoadingAnimationWidget.stretchedDots(
              color: AppColors.purple2A,
              size: 50.r,
            ),
          );
        }

        // Show empty state if no products
        if (controller.singlePromotionProductsListRx.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64.r,
                  color: Colors.grey,
                ),
                SizedBox(height: AppSizes.szH16),
                Text(
                  'No products found in this promotion',
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        // Flatten all products from the fetched promotions into a single list
        final List<Product> allProducts = [];
        for (final promo in controller.singlePromotionProductsListRx) {
          allProducts.addAll(promo.allProducts);
          allProducts.addAll(promo.specificProducts);
        }

        // If still empty (shouldn't happen because we checked earlier), show empty state
        if (allProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64.r,
                  color: Colors.grey,
                ),
                SizedBox(height: AppSizes.szH16),
                Text(
                  'No products found in this promotion',
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        // Show products in grid
        return Padding(
          padding: EdgeInsets.all(AppSizes.szW16),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSizes.szW12,
              mainAxisSpacing: AppSizes.szH12,
              childAspectRatio: 0.70,
            ),
            itemCount: allProducts.length,
            itemBuilder: (context, index) {
              final product = allProducts[index];

              return ProductCard(
                imageUrl: product.productImages.isNotEmpty
                    ? product.productImages.first
                    : null,
                title: product.name ?? '',
                price: product.newPrice?.toString() ?? '0',
                rating: product.averageRating?.toDouble(),
                reviewCount: product.reviews.length.toString(),
                onTap: () {
                  Get.to(() => ProductDetailsScreen(productId: product.id));
                },
              );
            },
          ),
        );
      }),
    );
  }
}
