import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/seller/order/order_home/model/seller_order_model.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class SellerOrderCard extends StatelessWidget {
  const SellerOrderCard({super.key, required this.order, this.onTap});

  final SellerOrderModel order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SellerOrderItem? firstItem = order.items.isNotEmpty
        ? order.items.first
        : null;
    final String statusLabel = order.status.isNotEmpty
        ? order.status.replaceAll('_', ' ').capitalizeFirst ??
            order.status.replaceAll('_', ' ')
        : 'N/A';
    final String dateLabel = _formatDate(order.placedAt ?? order.createdAt);
    final String currencyLabel = order.currency.isNotEmpty
        ? order.currency
        : 'AED';
    final String title = firstItem?.productName.isNotEmpty == true
        ? firstItem!.productName
        : order.items.length == 1
        ? 'Product'
        : '${order.items.length} items';
    final int quantity =
        firstItem?.quantity ??
        order.items.fold<int>(
          0,
          (previousValue, element) => previousValue + element.quantity,
        );

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.black56.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: 20.h, left: 10.w, right: 10.w),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber.isNotEmpty
                            ? '#${order.orderNumber}'
                            : '#${order.id}',
                        style: getTextStyle(
                          color: AppColors.textColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      10.verticalSpace,
                      Text(
                        dateLabel,
                        style: getTextStyle(
                          color: AppColors.textColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      10.verticalSpace,
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    height: 32.h,
                    width: 80.w,
                    decoration: BoxDecoration(
                      color: AppColors.orange00.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        statusLabel,
                        style: getTextStyle(
                          color: AppColors.orange00,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              10.verticalSpace,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductImage(firstItem?.imageUrl),
                  10.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: getTextStyle(
                            color: AppColors.black1F,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        10.verticalSpace,
                        Text(
                          'Qty $quantity',
                          style: getTextStyle(
                            color: AppColors.black1F,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        10.verticalSpace,
                        SizedBox(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$currencyLabel ${order.totalAmount.toStringAsFixed(2)}',
                                style: getTextStyle(
                                  color: AppColors.black1F,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              InkWell(
                                onTap: onTap,
                                child: Row(
                                  children: [
                                    Text(
                                      'Details',
                                      style: getTextStyle(
                                        color: AppColors.teal51,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_right_alt,
                                      color: AppColors.teal51,
                                      size: 24.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedImageWidget(
        imageUrl: imageUrl ?? '',
        height: 51.w,
        width: 51.w,
        fit: BoxFit.cover,
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('MMM d, yyyy').format(date.toLocal());
  }
}

class SellerOrderCardShimmer extends StatelessWidget {
  const SellerOrderCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.black56.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 20.h,
          left: 10.w,
          right: 10.w,
          bottom: 16.h,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: 100.w, height: 16.h),
                    10.verticalSpace,
                    _shimmerBox(width: 80.w, height: 12.h),
                  ],
                ),
                _shimmerBox(width: 70.w, height: 24.h, borderRadius: 12.r),
              ],
            ),
            10.verticalSpace,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 51.w, height: 51.w, borderRadius: 8.r),
                10.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(width: 160.w, height: 16.h),
                      10.verticalSpace,
                      _shimmerBox(width: 100.w, height: 12.h),
                      10.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _shimmerBox(width: 60.w, height: 12.h),
                          _shimmerBox(width: 80.w, height: 16.h),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    double borderRadius = 8,
  }) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE0E0E0),
      highlightColor: const Color(0xFFF5F5F5),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
