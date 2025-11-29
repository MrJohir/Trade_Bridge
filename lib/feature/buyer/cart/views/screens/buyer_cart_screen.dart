import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/pop_body.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/shimmer_widgets.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:hamdann71/feature/buyer/cart/controllers/cart_controller.dart';
import 'package:hamdann71/feature/buyer/cart/views/widgets/cart_item_widget.dart';
import 'package:hamdann71/feature/buyer/checkout/views/screen/checkout_screen.dart';
import 'package:hamdann71/feature/buyer/checkout/models/checkout_item_model.dart';

class BuyerCartScreen extends StatelessWidget {
  const BuyerCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CartController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor, // #F8F7F2
      body: PopBody(
        child: SafeArea(
          child: Column(
            children: [
              // Header wit
              //h back button and title
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () {
                        BottomNavbarController.instance.backToHome();
                      },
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
                              offset: Offset(5, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          size: 24.w,
                          color: AppColors.textColor,
                        ),
                      ),
                    ),

                    Expanded(
                      child: Center(
                        child: Obx(
                          () => RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'My Cart ',
                                  style: getTextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F1F1F),
                                  ),
                                ),
                                TextSpan(
                                  text: '(${controller.totalItemsCount})',
                                  style: getTextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF565656),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 48.w), // Balance the back button
                  ],
                ),
              ),

              // Content + Bottom Checkout (hide on scroll up, show on scroll down)
              Expanded(
                child: Stack(
                  children: [
                    // List and loading / empty states with scroll detection
                    NotificationListener<UserScrollNotification>(
                      onNotification: (notification) {
                        if (notification.direction == ScrollDirection.reverse) {
                          controller.showCheckout.value = false;
                        } else if (notification.direction ==
                            ScrollDirection.forward) {
                          controller.showCheckout.value = true;
                        }
                        return false;
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Obx(() {
                          if (controller.isLoading.value) {
                            return const CartScreenShimmer();
                          }

                          // Wrap both empty and non-empty states with a RefreshIndicator
                          return RefreshIndicator(
                            onRefresh: controller.loadCartItems,
                            child: controller.cartItems.isEmpty
                                ? SingleChildScrollView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    child: SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height -
                                          200.h,
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.shopping_cart_outlined,
                                              size: 64.w,
                                              color: Colors.grey,
                                            ),
                                            SizedBox(height: 16.h),
                                            Text(
                                              'Your cart is empty',
                                              style: getTextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              'Add some items to get started',
                                              style: getTextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.only(bottom: 100.h),
                                    itemCount: controller.sellerCarts.length,
                                    itemBuilder: (context, sellerIndex) {
                                      final sellerCart = controller.sellerCarts[sellerIndex];
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Shop Name Header
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 12.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.store,
                                                  size: 20.w,
                                                  color: AppColors.textColor,
                                                ),
                                                SizedBox(width: 8.w),
                                                Text(
                                                  sellerCart.shopName,
                                                  style: getTextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.textColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          
                                          // Items for this seller
                                          ...sellerCart.items.asMap().entries.map((entry) {
                                            final item = entry.value;
                                            final isLast = entry.key == sellerCart.items.length - 1;
                                            
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: isLast ? 20.h : 12.h,
                                              ),
                                              child: Obx(() {
                                                // Check if this item can be selected
                                                final canSelect = controller.canSelectItem(item);
                                                
                                                return Opacity(
                                                  opacity: canSelect ? 1.0 : 0.5,
                                                  child: CartItemWidget(
                                                    cartItem: item,
                                                    isSelectable: canSelect,
                                                    onCheckboxChanged: (value) {
                                                      controller.toggleItemSelection(
                                                        item.id,
                                                        value,
                                                      );
                                                    },
                                                    onQuantityIncrement: () {
                                                      controller.incrementQuantity(item.id);
                                                    },
                                                    onQuantityDecrement: () {
                                                      controller.decrementQuantity(item.id);
                                                    },
                                                  ),
                                                );
                                              }),
                                            );
                                          }),
                                        ],
                                      );
                                    },
                                  ),
                          );
                        }),
                      ),
                    ),

                    // Bottom Checkout Section with smooth animation
                    Obx(
                      () => AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        left: 0,
                        right: 0,
                        bottom:
                            controller.showCheckout.value &&
                                controller.cartItems.isNotEmpty
                            ? 0
                            : -120.h,
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDFFEA), // #FDFFEA
                            border: Border(
                              top: BorderSide(
                                color: const Color(0xFFE5E5E5),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Price Info
                              Obx(
                                () => RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Subtotal: ',
                                        style: getTextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textColor,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${controller.subtotal.toInt()} ',
                                        style: getTextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(
                                            0xFF0C4651,
                                          ),
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'AED',
                                        style: getTextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(
                                            0xFF0C4651,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          
                              // Spacer(),
                          
                              // Checkout Button (disabled when no items selected)
                              Obx(() {
                                final hasSelection =
                                    controller.selectedItemsCount > 0;
                                return GestureDetector(
                                  onTap: hasSelection
                                      ? () {
                                          final selected =
                                              controller.selectedItems;
                          
                                          // Get shop name from the selected seller
                                          String? shopName;
                                          if (selected.isNotEmpty) {
                                            final selectedSellerId = selected.first.sellerId;
                                            final sellerCart = controller.sellerCarts.firstWhereOrNull(
                                              (seller) => seller.sellerId == selectedSellerId,
                                            );
                                            shopName = sellerCart?.shopName;
                                          }
                          
                                          // Create checkout data from selected cart items
                                          final checkoutData =
                                              CheckoutData.fromCart(
                                                cartItems: selected,
                                                shopName: shopName,
                                              );
                          
                                          Get.to(
                                            () => CheckoutScreen(
                                              checkoutData: checkoutData,
                                            ),
                                          );
                                        }
                                      : null,
                                  child: Opacity(
                                    opacity: hasSelection ? 1.0 : 0.5,
                                    child: Container(
                                      height: 40.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors
                                            .primaryColor, // #E6FF2A
                                        borderRadius: BorderRadius.circular(
                                          31.r,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Check out',
                                          style: getTextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors
                                                .buttontext, // #0C4651
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
