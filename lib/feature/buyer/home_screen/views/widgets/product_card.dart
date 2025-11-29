import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/feature/buyer/product_details/views/screens/product_details_screen.dart';

class ProductCard extends StatelessWidget {
  /// Optional product model. If provided, other visual fields will be
  /// computed from the model. Passing both is allowed; explicit fields
  /// take precedence when non-null.
  final ProductModel? product;

  final String? imageUrl;
  final String? title;
  final String? price;
  final String currency;
  final double? rating;
  final String? reviewCount;
  final bool showBestSeller;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    this.product,
    this.imageUrl,
    this.title,
    this.price,
    this.currency = 'AED',
    this.rating,
    this.reviewCount,
    this.showBestSeller = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Navigate to productDetailsScreen on tap
      onTap: () {
        // Prefer parent-provided handler if available (works well inside GridView)
        if (onTap != null) return onTap!();
        if (product?.id != null) {
          Get.to(() => ProductDetailsScreen(productId: product!.id!));
        }
      },
      child: Container(
        // width: 185.w,
        padding: EdgeInsets.all(AppSizes.szR8),
        decoration: BoxDecoration(
          color: const Color(0xFFEBEBEB),
          borderRadius: BorderRadius.circular(AppSizes.szR16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Product Image with Best Seller Badge
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 161 / 177,
                  child: Container(
                    // width: double.infinity,
                    // height: 177.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.szR12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.szR12),
                      // Compute display values from either `product` or the
                      // fallback fields passed to the widget.
                      child: Builder(
                        builder: (context) {
                          final String? img =
                              product?.productImages != null &&
                                  product!.productImages!.isNotEmpty
                              ? product!.productImages!.first
                              : (product?.variations != null &&
                                        product!.variations!.isNotEmpty
                                    ? product!.variations!.first
                                    : imageUrl);

                          final displayImage = img ?? '';

                          if (displayImage.startsWith('http')) {
                            return CachedImageWidget(
                              imageUrl: displayImage,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              borderRadius: BorderRadius.circular(
                                AppSizes.szR12,
                              ),
                            );
                          }

                          return Image.asset(
                            displayImage.isNotEmpty
                                ? displayImage
                                : 'assets/images/placeholder.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xFFEBEBEB),
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (showBestSeller)
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x660C4651),
                        borderRadius: BorderRadius.circular(AppSizes.szR12),
                      ),
                      child: Text(
                        'Best Seller',
                        style: getTextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: 8.h),

            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Product Title
                  Text(
                    product?.name ?? title ?? '',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black56,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5.h),
                  // Rating and Reviews — entire row is a single text so it
                  // ellipsizes at the right when constrained.
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${product != null && product!.price != null ? product!.price!.toStringAsFixed(2) : (price ?? '0.00')} ',
                          style: getTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textColor,
                          ),
                        ),
                        TextSpan(
                          text: currency,
                          style: getTextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textColor,
                          ),
                        ),
                        const TextSpan(text: ' '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Icon(
                              Icons.star_border_outlined,
                              color: const Color(0xFFFFC107),
                              size: 14.sp,
                            ),
                          ),
                        ),
                        TextSpan(
                          text:
                              product != null && product!.averageRating != null
                              ? product!.averageRating!.toStringAsFixed(1)
                              : (rating?.toStringAsFixed(1) ?? '0.0'),
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black2424,
                          ),
                        ),
                        const TextSpan(text: '  '),
                        TextSpan(
                          text:
                              '(${product?.salesCount?.toString() ?? reviewCount ?? '0'})',
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.subtitle89,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
