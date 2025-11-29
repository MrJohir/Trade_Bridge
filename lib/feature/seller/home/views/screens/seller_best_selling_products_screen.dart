import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/best_selling_product_model.dart';
import 'package:shimmer/shimmer.dart';

class SellerBestSellingProductsScreen extends StatelessWidget {
  const SellerBestSellingProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SellerHomeController controller = Get.find<SellerHomeController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.szW16,
            vertical: AppSizes.szH16,
          ),
          child: Column(
            children: [
              const CommonAppbar(
                title: 'Best Selling Products',
                showBackButton: true,
              ),
              SizedBox(height: AppSizes.szH16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refreshBestSellingProducts,
                  child: Obx(() {
                    if (controller.isBestSellingLoading.value &&
                        controller.bestSellingProducts.isEmpty) {
                      return const _ProductSkeletonList();
                    }

                    if (controller.bestSellingError.isNotEmpty) {
                      return _ErrorView(
                        message: controller.bestSellingError.value,
                        onRetry: controller.refreshBestSellingProducts,
                      );
                    }

                    if (controller.bestSellingProducts.isEmpty) {
                      return const _EmptyView();
                    }

                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent -
                                    AppSizes.szH80 &&
                            controller.hasMoreBestSellingProducts &&
                            !controller.isBestSellingFetchingMore.value &&
                            !controller.isBestSellingLoading.value) {
                          controller.loadMoreBestSellingProducts();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount:
                            controller.bestSellingProducts.length +
                            (controller.isBestSellingFetchingMore.value
                                ? 1
                                : 0),
                        itemBuilder: (context, index) {
                          if (index >= controller.bestSellingProducts.length) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSizes.szH12,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          final product = controller.bestSellingProducts[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: AppSizes.szH12),
                            child: _ProductTile(product: product),
                          );
                        },
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final BestSellingProductModel product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSizes.szW12),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: AppColors.borderGray, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductImage(url: product.primaryImage),
          SizedBox(width: AppSizes.szW12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: AppSizes.font16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black56,
                    letterSpacing: -0.32,
                  ),
                ),
                SizedBox(height: AppSizes.szH4),
                Text(
                  'SKU: ${product.sku}',
                  style: TextStyle(
                    fontSize: AppSizes.font12,
                    color: AppColors.gray8E,
                  ),
                ),
                SizedBox(height: AppSizes.szH4),
                Text(
                  'Sold: ${product.salesCount}',
                  style: TextStyle(
                    fontSize: AppSizes.font12,
                    color: AppColors.gray8E,
                  ),
                ),
                SizedBox(height: AppSizes.szH4),
                Text(
                  'Price: AED ${product.priceLabel}',
                  style: TextStyle(
                    fontSize: AppSizes.font14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkTeal,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSizes.szW8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Tag(label: product.category),
              SizedBox(height: AppSizes.szH4),
              _Tag(
                label: product.averageRating > 0
                    ? '${product.averageRating.toStringAsFixed(1)} ★'
                    : 'No rating',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return CachedImageWidget(
      imageUrl: url,
      width: AppSizes.szW64,
      height: AppSizes.szW64,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(AppSizes.szR8),
      errorWidget: Container(
        width: AppSizes.szW64,
        height: AppSizes.szW64,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(AppSizes.szR8),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: AppSizes.szH32,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}

class _ProductSkeletonList extends StatelessWidget {
  const _ProductSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: AppSizes.szH12),
      itemBuilder: (_, __) => const _ProductSkeletonTile(),
    );
  }
}

class _ProductSkeletonTile extends StatelessWidget {
  const _ProductSkeletonTile();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: EdgeInsets.all(AppSizes.szW12),
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppSizes.szR12),
          border: Border.all(color: AppColors.borderGray, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.szW64,
              height: AppSizes.szW64,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
              ),
            ),
            SizedBox(width: AppSizes.szW12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: AppSizes.szH14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH8),
                  Container(
                    height: AppSizes.szH12,
                    width: AppSizes.szW100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.szR4),
                    ),
                  ),
                  SizedBox(height: AppSizes.szH8),
                  Container(
                    height: AppSizes.szH12,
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
            Column(
              children: [
                Container(
                  height: AppSizes.szH12,
                  width: AppSizes.szW40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.szR4),
                  ),
                ),
                SizedBox(height: AppSizes.szH8),
                Container(
                  height: AppSizes.szH12,
                  width: AppSizes.szW40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.szR4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.szW8,
        vertical: AppSizes.szH4,
      ),
      decoration: BoxDecoration(
        color: AppColors.uploadBackground,
        borderRadius: BorderRadius.circular(AppSizes.szR8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: AppSizes.font10, color: AppColors.black56),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No best selling products found.',
        style: TextStyle(fontSize: AppSizes.font14, color: AppColors.gray8E),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: AppSizes.szH16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.font14,
              color: AppColors.redError,
            ),
          ),
          SizedBox(height: AppSizes.szH12),
          ElevatedButton(onPressed: onRetry, child: const Text('Try Again')),
        ],
      ),
    );
  }
}
