import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/cart/models/cart_model.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';

class CartItemWidget extends StatelessWidget {
  final CartItem cartItem;
  final Function(bool?) onCheckboxChanged;
  final VoidCallback onQuantityIncrement;
  final VoidCallback onQuantityDecrement;
  final bool isSelectable;

  const CartItemWidget({
    super.key,
    required this.cartItem,
    required this.onCheckboxChanged,
    required this.onQuantityIncrement,
    required this.onQuantityDecrement,
    this.isSelectable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE), // #FEFEFE
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main content row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                width: 80.w,
                height: 80.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: CachedImageWidget(
                    imageUrl: cartItem.image.isNotEmpty
                        ? cartItem.image
                        : 'https://images.unsplash.com/photo-1564564321837-a57b7070ac4f?q=80&w=1176&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                    width: 80.w,
                    height: 80.h,
                    fit: BoxFit.cover,
                    errorWidget: Container(
                      color: const Color(0xFFD9D9D9),
                      child: Icon(
                        Icons.broken_image,
                        size: 40.w,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // Product Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cartItem.name,
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${cartItem.price.toInt()}',
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0C4651),
                            ),
                          ),
                          TextSpan(
                            text: '/AED',
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF898A8E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Checkbox
              GestureDetector(
                onTap: isSelectable
                    ? () => onCheckboxChanged(!cartItem.isSelected)
                    : null,
                child: Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelectable
                          ? const Color(0xFF898A8E)
                          : const Color(0xFFD0D0D0),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                    color: cartItem.isSelected
                        ? const Color(0xFF898A8E)
                        : Colors.transparent,
                  ),
                  child: cartItem.isSelected
                      ? Icon(Icons.check, size: 14.w, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Quantity Controls
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFEFEFE),
              border: Border.all(color: const Color(0xFFE5E5E5), width: 0.5),
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decrease Button
                GestureDetector(
                  onTap: onQuantityDecrement,
                  child: Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7EDEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.remove,
                      size: 24.w,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),

                SizedBox(width: 16.w),

                // Quantity Display
                Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEAEA),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFBDBDBD),
                      width: 0.357,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      cartItem.quantity.toString(),
                      style: getTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2A2A2A),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 16.w),

                // Increase Button
                GestureDetector(
                  onTap: onQuantityIncrement,
                  child: Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7EDEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      size: 24.w,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
