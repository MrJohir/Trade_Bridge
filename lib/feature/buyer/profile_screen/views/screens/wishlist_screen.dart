import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/feature/buyer/profile_screen/controllers/wishlist_controller.dart';
import 'package:hamdann71/feature/buyer/profile_screen/views/widgets/wishlist_product_card.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WishlistController());

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              /// -- App Bar Section
              SizedBox(height: 16.h),
              _buildAppBar(),

              SizedBox(height: 20.h),

              /// -- Action Buttons (Move to Cart & Remove)
              _buildActionButtons(controller),

              SizedBox(height: 16.h),

              /// -- Wishlist Products Grid
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return _buildLoadingState();
                  }

                  if (controller.wishlistProducts.isEmpty) {
                    return _buildEmptyWishlist();
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshWishlist,
                    color: AppColors.primaryColor,
                    backgroundColor: Colors.white,
                    child: Stack(
                      children: [
                        GridView.builder(
                          padding: EdgeInsets.zero,
                          physics: const AlwaysScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio:
                                    177.w /
                                    275.h, // Width / Height ratio from Figma
                                crossAxisSpacing: 16.w,
                                mainAxisSpacing: 20.h,
                              ),
                          itemCount: controller.wishlistProducts.length,
                          itemBuilder: (context, index) {
                            final product = controller.wishlistProducts[index];
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              child: WishlistProductCard(
                                imageUrl:
                                    product.productImages?.isNotEmpty == true
                                    ? product.productImages!.first
                                    : 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRXdUavBwbhSL5e7xQbo7ew5BFQsnH0oUlhDQ&s',
                                title: product.name ?? 'Unknown Product',
                                price: product.price?.toString() ?? '0',
                                currency: 'AED',
                                rating: product.averageRating ?? 0.0,
                                reviewCount:
                                    product.reviews?.length.toString() ?? '0',
                                isSelected: controller.selectedItems.contains(
                                  index,
                                ),
                                onSelectionChanged: (isSelected) {
                                  controller.toggleItemSelection(index);
                                },
                                onTap: () {
                                  // Navigate to product detail
                                  controller.onProductTap(index);
                                },
                              ),
                            );
                          },
                        ),

                        // Processing overlay
                        if (controller.isProcessing.value)
                          _buildProcessingOverlay(),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      children: [
        /// -- Back Button
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(46.r),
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
              size: 24.sp,
              color: AppColors.textColor,
            ),
          ),
        ),

        /// -- Title
        Expanded(
          child: Center(
            child: Text(
              'Wishlist',
              style: getTextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ),

        /// -- Spacer for balance
        SizedBox(width: 48.w),
      ],
    );
  }

  Widget _buildActionButtons(WishlistController controller) {
    return Obx(() {
      final hasSelectedItems = controller.selectedItems.isNotEmpty;
      final isProcessing = controller.isProcessing.value;
      final selectedCount = controller.selectedItems.length;

      return Column(
        children: [
          // Selection info bar
          if (hasSelectedItems)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 20.sp,
                    color: AppColors.buttontext,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '$selectedCount item${selectedCount > 1 ? 's' : ''} selected',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.buttontext,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: controller.deselectAllItems,
                    child: Text(
                      'Clear',
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.buttontext,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Action buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              /// -- Move to Cart Button
              _buildActionButton(
                text: 'Move To Cart',
                icon: IconPath.shoppingCartIcon,
                isEnabled: hasSelectedItems && !isProcessing,
                isLoading: isProcessing && hasSelectedItems,
                color: AppColors.buttontext,
                onTap: controller.moveSelectedToCart,
              ),

              SizedBox(width: 18.w),

              /// -- Remove Button
              _buildActionButton(
                text: 'Remove',
                icon: IconPath.removeIcon,
                isEnabled: hasSelectedItems && !isProcessing,
                isLoading:
                    false, // Don't show loading for remove as it's handled differently
                color: AppColors.redError,
                onTap: controller.removeSelectedItems,
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildActionButton({
    required String text,
    required String icon,
    required bool isEnabled,
    required bool isLoading,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isEnabled
              ? color.withValues(alpha: 0.1)
              : AppColors.greyText.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isEnabled
                ? color.withValues(alpha: 0.3)
                : AppColors.greyText.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isEnabled ? color : AppColors.greyText,
                decoration: TextDecoration.underline,
              ),
            ),
            SizedBox(width: 4.w),
            if (isLoading)
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            else
              SvgIconHelper.buildIcon(
                assetPath: icon,
                width: 16.w,
                height: 16.h,
                color: isEnabled ? color : AppColors.greyText,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            height: 120.h,
            decoration: BoxDecoration(
              color: AppColors.greyText.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.favorite_border,
              size: 60.sp,
              color: AppColors.greyText,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'Your wishlist is empty',
            style: getTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Start adding products you love to see them here',
            style: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.subtitle89,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'Continue Shopping',
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.stretchedDots(
            color: AppColors.purple2A,
            size: 60.r,
          ),
          SizedBox(height: 16.h),
          Text(
            'Loading your wishlist...',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.greyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.stretchedDots(
                color: AppColors.purple2A,
                size: 60.r,
              ),
              SizedBox(height: 16.h),
              Text(
                'Processing...',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
