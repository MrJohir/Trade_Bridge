import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/product_image_carousel.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/product_info_widget.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/color_selection_widget.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/size_selection_widget.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/quantity_selector.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/expandable_section.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/you_might_also_like_section.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/bottom_action_buttons.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/customer_reviews_content.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/product_details_shimmer.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    debugPrint('🔍 ProductDetailsScreen build called');
    debugPrint('🔍 Product ID: $productId');

    final ProductDetailsController controller =
        Get.find<ProductDetailsController>();
    final RxBool isProductDetailsExpanded = false.obs;
    final RxBool isCustomerReviewsExpanded = false.obs;

    // Initialize controller with product ID
    controller.initializeWithProductId(productId);

    /// Load product details from API
    Future<void> loadProductDetails() async {
      await controller.fetchProductDetails(productId);
      await controller.checkIsWishList();
    }

    /// Build error state widget
    Widget buildErrorState() {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.r, color: Colors.grey),
            SizedBox(height: AppSizes.szH16),
            Text(
              'Failed to load product details',
              style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
            ),
            SizedBox(height: AppSizes.szH16),
            ElevatedButton(
              onPressed: loadProductDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Obx(() {
        // Show shimmer while loading
        if (controller.isLoading.value) {
          return const ProductDetailsShimmer();
        }

        // Show error state if needed
        if (controller.product.value == null && !controller.isLoading.value) {
          return buildErrorState();
        }

        // Show main content with RefreshIndicator
        return RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: loadProductDetails,
          child: Stack(
            children: [
              // Main content
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Product image section with overlay
                    SizedBox(
                      height: 418.h, // Figma height
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: ProductImageCarousel(),
                      ),
                    ),

                    // Content section
                    Padding(
                      padding: EdgeInsets.all(AppSizes.szW16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product information
                          ProductInfoWidget(),

                          SizedBox(height: AppSizes.szH20),

                          // Divider
                          Divider(),

                          SizedBox(height: AppSizes.szH24),

                          // Size selection
                          SizeSelectionWidget(),

                          // Color selection
                          ColorSelectionWidget(),

                          SizedBox(height: AppSizes.szH24),

                          // Quantity selector
                          QuantitySelector(),

                          SizedBox(height: AppSizes.szH24),

                          // Product Details expandable section
                          Obx(
                            () => ExpandableSection(
                              title: 'Product Details',
                              isExpanded: isProductDetailsExpanded,
                              content: Text(
                                controller.product.value?.description ??
                                    'No product details available.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF565656),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                          // Divider
                          Divider(),
                          // Customer Reviews expandable section
                          ExpandableSection(
                            title: 'Customer Reviews',
                            isExpanded: isCustomerReviewsExpanded,
                            content: CustomerReviewsContent(
                              productId: productId,
                            ),
                          ),

                          SizedBox(height: AppSizes.szH40),

                          // You Might Also Like section
                          YouMightAlsoLikeSection(),

                          // Extra spacing for bottom buttons
                          SizedBox(height: 100.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Fixed top overlay: back and favorite buttons stay visible while scrolling
              Positioned(
                top: MediaQuery.of(context).padding.top + 8.h,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 48.w,
                          height: 48.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 19.4,
                                offset: const Offset(5, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            size: AppSizes.szR24,
                            color: const Color(0xFF0C4651),
                          ),
                        ),
                      ),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.szR25),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10.65, sigmaY: 10.65),
                          child: Container(
                            width: AppSizes.szW48,
                            height: AppSizes.szH48,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Obx(
                              () => IconButton(
                                icon: Icon(
                                  controller.isFavorite.value
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: AppSizes.szR24,
                                  color: controller.isFavorite.value
                                      ? Colors.red
                                      : Colors.white,
                                ),
                                onPressed: controller.toggleIsFavorite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom action buttons (fixed at bottom)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Builder(builder: (ctx) {
                  // Detect system bottom inset (navigation bar).
                  // If inset is large enough (threshold), we assume 3-button navigation
                  // and add that inset as padding so buttons move above the nav bar.
                  final double bottomInset = MediaQuery.of(ctx).viewPadding.bottom;
                  final bool isThreeButtonNav = bottomInset >= 20.0;

                  return Padding(
                    padding: EdgeInsets.only(bottom: isThreeButtonNav ? bottomInset : 0),
                    child: BottomActionButtons(),
                  );
                }),
              ),
            ],
          ),
        );
      }),
    );
  }
}
