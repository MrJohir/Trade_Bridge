import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/model/top_performing_product_model.dart';

/// Widget to display top performing products from promotion analytics
class TopPerformingProductsWidget extends StatelessWidget {
  final List<TopPerformingProductModel> products;
  final int maxItemsToShow;

  const TopPerformingProductsWidget({
    super.key,
    required this.products,
    this.maxItemsToShow = 5,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayProducts = products.take(maxItemsToShow.toInt()).toList();

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black1F.withValues(alpha: 0.1),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
          'Top Performing Products',
          style: getTextStyle(
            fontSize: 16,
            color: AppColors.primaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
          SizedBox(height: 16.h),
          _buildProductsList(displayProducts),
        ],
      ),
    );
  }


  Widget _buildProductsList(List<TopPerformingProductModel> displayProducts) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayProducts.length,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final product = displayProducts[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(TopPerformingProductModel product) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          _buildProductImage(product),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildProductDetails(product),
          ),
        ],
      ),
    );
  }



  Widget _buildProductImage(TopPerformingProductModel product) {
    return Container(
      width: 50.w,
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: AppColors.gray.withValues(alpha: 0.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: product.primaryImage.isNotEmpty
            ? Image.network(
                product.primaryImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildImagePlaceholder(),
              )
            : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Icon(
      Icons.image,
      color: AppColors.gray,
      size: 24.r,
    );
  }

  Widget _buildProductDetails(TopPerformingProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: getTextStyle(
            fontSize: 14,
            color: AppColors.primaryText,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 6.h),
        Text(
          product.salesSummaryText,
          style: getTextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
}