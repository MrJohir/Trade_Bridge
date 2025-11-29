import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/views/widgets/expandable_section.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_inventory_section.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_attributes_section.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_info_section.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/product_stats_section.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/sections/seller_customer_reviews_content.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/widgets/carousel/seller_product_image_carousel.dart';

class ProductDetailBody extends StatelessWidget {
  const ProductDetailBody({
    super.key,
    required this.product,
    required this.selectedImageIndex,
    required this.isProductDetailsExpanded,
    required this.isInventoryExpanded,
    required this.isCustomerReviewsExpanded,
  });

  final SellerProductDetailModel product;
  final RxInt selectedImageIndex;
  final RxBool isProductDetailsExpanded;
  final RxBool isInventoryExpanded;
  final RxBool isCustomerReviewsExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 418.h,
          child: SellerProductImageCarousel(
            images: product.images,
            selectedIndex: selectedImageIndex,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(AppSizes.szW16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductInfoSection(product: product),
              SizedBox(height: AppSizes.szH24),
              Divider(color: const Color(0xFFE0E0E0)),
              SizedBox(height: AppSizes.szH24),
              ProductAttributesSection(product: product),
              SizedBox(height: AppSizes.szH24),
              ExpandableSection(
                title: 'Product Details',
                isExpanded: isProductDetailsExpanded,
                content: Text(
                  product.description.isEmpty
                      ? 'No product details available.'
                      : product.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF565656),
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: AppSizes.szH16),
              Divider(),
              SizedBox(height: AppSizes.szH16),
              ExpandableSection(
                title: 'Inventory Insights',
                isExpanded: isInventoryExpanded,
                content: ProductInventorySection(product: product),
              ),
              SizedBox(height: AppSizes.szH24),
              ProductStatsSection(product: product),
              SizedBox(height: AppSizes.szH16),
              Divider(),
              SizedBox(height: AppSizes.szH16),
              ExpandableSection(
                title: 'Customer Reviews',
                isExpanded: isCustomerReviewsExpanded,
                content: SellerCustomerReviewsContent(productId: product.id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
