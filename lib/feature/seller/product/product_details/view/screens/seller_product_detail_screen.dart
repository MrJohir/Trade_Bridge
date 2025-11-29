
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/product/product_details/controller/seller_product_detail_controller.dart';
import 'package:hamdann71/feature/seller/product/edit_product/view/screen/edit_product_screen.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_detail_body.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_error_state.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_header_actions.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_detail_shimmer.dart';

class SellerProductDetailScreen extends StatelessWidget {
  SellerProductDetailScreen({super.key, required this.productId})
    : controller = Get.put(
        SellerProductDetailController(productId),
        tag: productId,
      ),
      _selectedImageIndex = 0.obs,
      _isProductDetailsExpanded = false.obs,
      _isInventoryExpanded = false.obs,
      _isCustomerReviewsExpanded = false.obs;

  final String productId;
  final SellerProductDetailController controller;

  final RxInt _selectedImageIndex;
  final RxBool _isProductDetailsExpanded;
  final RxBool _isInventoryExpanded;
  final RxBool _isCustomerReviewsExpanded;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ProductDetailShimmer();
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return ProductErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.fetchProductDetails,
          );
        }

        final product = controller.product.value;
        if (product == null) {
          return ProductErrorState(
            message: 'Unable to load product details.',
            onRetry: controller.fetchProductDetails,
          );
        }

        if (product.images.isEmpty ||
            _selectedImageIndex.value >= product.images.length) {
          _selectedImageIndex.value = 0;
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: controller.fetchProductDetails,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(bottom: 100.h),
                  child: ProductDetailBody(
                    product: product,
                    selectedImageIndex: _selectedImageIndex,
                    isProductDetailsExpanded: _isProductDetailsExpanded,
                    isInventoryExpanded: _isInventoryExpanded,
                    isCustomerReviewsExpanded: _isCustomerReviewsExpanded,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSizes.szW16),
                child: ProductHeaderActions(
                  onBackTap: Get.back,
                  onEditTap: () {
                    Get.to(() => EditProductScreen(product: product));
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
