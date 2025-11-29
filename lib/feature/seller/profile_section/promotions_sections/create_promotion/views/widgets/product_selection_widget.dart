import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/product/product_home/model/seller_product_model.dart';

/// product selection widget for create promotion screen
class ProductSelectionWidget extends StatelessWidget {
  final List<SellerProductModel> products;
  final Set<String> selectedProductIds;
  final Function(String) onProductToggle;
  final ValueChanged<String>? onSearchChanged;
  final bool isLoading;
  final String searchPlaceholder;

  const ProductSelectionWidget({
    super.key,
    required this.products,
    required this.selectedProductIds,
    required this.onProductToggle,
    this.onSearchChanged,
    this.isLoading = false,
    this.searchPlaceholder = 'Search products by name or SKU',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xffEBEBEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // search field
          Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: const Color(0xffFCFCFC),
              borderRadius: BorderRadius.circular(49.r),
              border: Border.all(color: const Color(0xffB3B3B3)),
            ),
            child: TextField(
              style: getTextStyle(
                fontSize: 14,
                color: const Color(0xff333333),
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: searchPlaceholder,
                hintStyle: getTextStyle(
                  fontSize: 14,
                  color: const Color(0xff969696),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 12.h,
                ),
              ),
              onChanged: onSearchChanged,
            ),
          ),
          SizedBox(height: 20.h),

          if (isLoading)
            Center(
              child: SizedBox(
                height: 28.w,
                width: 28.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  ),
                ),
              ),
            )
          else if (products.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 24.h),
              decoration: BoxDecoration(
                color: const Color(0xffFAFAF6),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xffEBEBEB)),
              ),
              child: Center(
                child: Text(
                  'No products found',
                  style: getTextStyle(
                    fontSize: 14,
                    color: const Color(0xff898A8E),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            )
          else
            // products list
            ...products.map((product) => _buildProductItem(product)),
        ],
      ),
    );
  }

  Widget _buildProductItem(SellerProductModel product) {
    final bool isSelected = selectedProductIds.contains(product.id);
    final image = product.primaryImage;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      // height: 60.h,
      decoration: BoxDecoration(
        color: const Color(0xffEBEBEB),
        borderRadius: BorderRadius.circular(49.r),
        border: Border.all(color: const Color(0xffE0E0E1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onProductToggle(product.id),
            child: Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xff0C4651)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xff0C4651)
                      : const Color(0xff898A8E),
                ),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 32.w,
            height: 32.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.r),
              color: const Color(0xffD9D9D9),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _fallbackIcon(),
                    )
                  : _fallbackIcon(),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  style: getTextStyle(
                    fontSize: 14,
                    color: const Color(0xff333333),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'SKU : ${product.sku.isNotEmpty ? product.sku : 'N/A'}',
                  style: getTextStyle(
                    fontSize: 12,
                    color: const Color(0xff898A8E),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      color: const Color(0xffD9D9D9),
      child: const Icon(Icons.image, color: Colors.grey, size: 16),
    );
  }
}
