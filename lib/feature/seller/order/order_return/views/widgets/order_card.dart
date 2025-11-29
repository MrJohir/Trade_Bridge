import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/seller/order/order_return/models/order_details_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';

/// Custom widget for order card display - shows all products
class OrderCard extends StatelessWidget {
  final OrderDetailsModel orderDetails;
  final SellerOrderDetailsModel? fullOrderDetails;

  const OrderCard({
    super.key,
    required this.orderDetails,
    this.fullOrderDetails,
  });

  @override
  Widget build(BuildContext context) {
    final displayOrderId = orderDetails.orderNumber.isNotEmpty
        ? orderDetails.orderNumber
        : orderDetails.orderId;

    // Use full order details if available, otherwise show single item
    final hasMultipleItems = fullOrderDetails != null && fullOrderDetails!.items.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Details',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              Text(
                displayOrderId,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF666666),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Product Items List
          if (hasMultipleItems)
            ...fullOrderDetails!.items.asMap().entries.map((entry) {
              final item = entry.value;
              final isLast = entry.key == fullOrderDetails!.items.length - 1;

              return Column(
                children: [
                  _ProductRow(
                    image: item.image ?? '',
                    name: item.productName ?? 'Product',
                    quantity: item.quantity,
                    price: item.price,
                    currency: fullOrderDetails!.currency,
                  ),
                  if (!isLast) SizedBox(height: 12.h),
                ],
              );
            })
          else
            _ProductRow(
              image: orderDetails.productImage ?? '',
              name: orderDetails.productName ?? 'Product',
              quantity: orderDetails.quantity ?? 1,
              price: orderDetails.price ?? 0,
              currency: orderDetails.currency,
            ),

          if (hasMultipleItems) ...[
            SizedBox(height: 16.h),
            Divider(color: const Color(0xFFE5E5E5), height: 1),
            SizedBox(height: 12.h),

            // Subtotal
            _buildPriceRow(
              'Subtotal',
              '${fullOrderDetails!.currency} ${fullOrderDetails!.subtotal.toStringAsFixed(2)}',
            ),
            SizedBox(height: 8.h),

            // Shipping
            _buildPriceRow(
              'Shipping',
              '${fullOrderDetails!.currency} ${fullOrderDetails!.shippingCost.toStringAsFixed(2)}',
            ),
            SizedBox(height: 8.h),

            // Tax
            _buildPriceRow(
              'Tax',
              '${fullOrderDetails!.currency} ${fullOrderDetails!.tax.toStringAsFixed(2)}',
            ),
            SizedBox(height: 12.h),
            Divider(color: const Color(0xFFE5E5E5), height: 1),
            SizedBox(height: 12.h),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  '${fullOrderDetails!.currency} ${fullOrderDetails!.totalAmount.toStringAsFixed(2)}',
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF666666),
          ),
        ),
        Text(
          value,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final String image;
  final String name;
  final int quantity;
  final double price;
  final String currency;

  const _ProductRow({
    required this.image,
    required this.name,
    required this.quantity,
    required this.price,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Product Image
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.network(
            image,
            width: 40.w,
            height: 40.w,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.image,
                  color: Colors.grey[600],
                  size: 20.sp,
                ),
              );
            },
          ),
        ),
        SizedBox(width: 12.w),

        // Product Name and Quantity
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Text(
                'Qty $quantity',
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF666666),
                ),
              ),
            ],
          ),
        ),

        // Price
        Text(
          '$currency ${price.toStringAsFixed(2)}',
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}
