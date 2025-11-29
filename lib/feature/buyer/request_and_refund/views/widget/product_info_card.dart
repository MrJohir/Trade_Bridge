import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';

class ProductInfoCard extends StatelessWidget {
  final String productImage;
  final String productName;
  final String orderId;
  final String deliveryStatus;
  final String deliveryDate;
  final String price;
  final String quantity;

  const ProductInfoCard({
    super.key,
    required this.productImage,
    required this.productName,
    required this.orderId,
    required this.deliveryStatus,
    required this.deliveryDate,
    required this.price,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white, // Foundation/Ghost White/ghost white-50
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(
            0xFFE5E5E5,
          ), // Foundation /Ghost White/ghost white-600
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product details row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              Container(
                width: 60.w,
                height: 70.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    productImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.image,
                          color: Colors.grey[600],
                          size: 24.sp,
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              // Product details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name
                    Text(
                      productName,
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1A1A1A), // Jet Black
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Order ID
                    Text(
                      orderId,
                      style: getTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(
                          0xFF666666,
                        ), // Foundation /Jet Black/jet black-300
                      ),
                    ),

                    SizedBox(height: 11.h),

                    // Status and date row
                    Row(
                      children: [
                        // Delivery status
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 4.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0x3310B981,
                            ), // rgba(16,185,129,0.2)
                            borderRadius: BorderRadius.circular(13.5.r),
                          ),
                          child: Text(
                            deliveryStatus,
                            style: getTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF10B981), // Emerald-500
                            ),
                          ),
                        ),

                        SizedBox(width: 18.w),

                        // Delivery date
                        Text(
                          deliveryDate,
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(
                              0xFF666666,
                            ), // Foundation /Jet Black/jet black-300
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Price and quantity
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Price
              Text(
                price,
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0C4651), // Dark teal
                ),
              ),

              SizedBox(height: 4.h),

              // Quantity
              Text(
                quantity,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(
                    0xFF666666,
                  ), // Foundation /Jet Black/jet black-300
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
