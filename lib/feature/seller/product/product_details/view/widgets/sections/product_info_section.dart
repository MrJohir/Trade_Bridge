import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';

class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final SellerProductDetailModel product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name.isEmpty ? 'Untitled Product' : product.name,
          style: getTextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF484848),
          ),
        ),
        SizedBox(height: AppSizes.szH16),
        Container(
          height: AppSizes.szH48,
          padding: EdgeInsets.symmetric(horizontal: AppSizes.szW12),
          decoration: BoxDecoration(
            color: const Color(0xFFE7EDEE),
            borderRadius: BorderRadius.circular(AppSizes.szR8),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.szW24,
                height: AppSizes.szH24,
                padding: EdgeInsets.all(AppSizes.szR4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C4651),
                  borderRadius: BorderRadius.circular(AppSizes.szR25),
                ),
                child: Icon(
                  Icons.storefront,
                  size: AppSizes.szR16,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: AppSizes.szW8),
              Expanded(
                child: Text(
                  product.brand.isEmpty
                      ? 'No brand information'
                      : product.brand,
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF0C4651),
                    decoration: TextDecoration.underline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                product.category.isEmpty ? 'Uncategorised' : product.category,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF484848),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSizes.szH20),
        Divider(height: 1, color: const Color(0xFFE0E0E0)),
        SizedBox(height: AppSizes.szH20),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              '\$${product.priceLabel}',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            10.horizontalSpace,
            SizedBox(
              width: 200.w,
              child: Text(
                'SKU: ${product.sku.isEmpty ? '--' : product.sku}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF898989),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
