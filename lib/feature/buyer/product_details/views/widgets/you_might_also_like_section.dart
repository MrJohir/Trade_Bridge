import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/product_card.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';
import 'package:hamdann71/feature/buyer/product_category_details/controllers/product_category_details_controller.dart';

class YouMightAlsoLikeSection extends StatefulWidget {
  const YouMightAlsoLikeSection({super.key});

  @override
  State<YouMightAlsoLikeSection> createState() =>
      _YouMightAlsoLikeSectionState();
}

class _YouMightAlsoLikeSectionState extends State<YouMightAlsoLikeSection> {
  late final ProductDetailsController productController;
  late final ProductCategoryDetailsController categoryController;
  String? lastFetchedCategory;
  Worker? productListener;

  @override
  void initState() {
    super.initState();
    productController = Get.find<ProductDetailsController>();
    categoryController = Get.find<ProductCategoryDetailsController>();

    // Listen to product changes and fetch category data when needed
    productListener = ever(productController.product, (ProductModel? product) {
      if (product?.category != null &&
          product!.category!.isNotEmpty &&
          lastFetchedCategory != product.category) {
        lastFetchedCategory = product.category;
        categoryController.ensureCategoryFetched(product.category!);
      }
    });
  }

  @override
  void dispose() {
    productListener?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You Might Also Like',
          style: getTextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF484848),
          ),
        ),

        SizedBox(height: AppSizes.szH16),

        Obx(() {
          final currentProduct = productController.product.value;

          // Early return if no current product or category
          if (currentProduct?.category == null ||
              currentProduct!.category!.isEmpty) {
            return const SizedBox.shrink();
          }

          final categoryProducts = categoryController.productCategoryDetailsList
              .where((product) => product.id != currentProduct.id)
              .take(6)
              .toList();

          // Show shimmer while loading and no products available
          if (categoryController.isLoading && categoryProducts.isEmpty) {
            return _buildShimmerGrid();
          }

          // Show empty state if no products found
          if (categoryProducts.isEmpty && !categoryController.isLoading) {
            return _buildEmptyState();
          }

          return _buildProductGrid(categoryProducts);
        }),
      ],
    );
  }

  Widget _buildProductGrid(List categoryProducts) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categoryProducts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSizes.szW16,
        mainAxisSpacing: AppSizes.szH16,
        childAspectRatio: 0.70,
      ),
      itemBuilder: (context, index) {
        final product = categoryProducts[index];

        return ProductCard(
          product: product,
          onTap: () {
            if (product.id != null) {
              // Since we're already on ProductDetailsScreen, update the current controller
              // instead of navigating to a new screen
              productController.initializeWithProductId(product.id!);

              // Find the primary scroll controller and scroll to top
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final primaryScrollController = PrimaryScrollController.of(
                  context,
                );
                if (primaryScrollController.hasClients) {
                  primaryScrollController.animateTo(
                    0.0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                }
              });
            }
          },
        );
      },
    );
  }

  Widget _buildShimmerGrid() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSizes.szW16,
          mainAxisSpacing: AppSizes.szH16,
          childAspectRatio: 0.70,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.szR16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(AppSizes.szR12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 32,
              color: Colors.grey[400],
            ),
            SizedBox(height: AppSizes.szH8),
            Text(
              'No related products found',
              style: getTextStyle(fontSize: 14, color: Colors.grey[600]!),
            ),
          ],
        ),
      ),
    );
  }
}
