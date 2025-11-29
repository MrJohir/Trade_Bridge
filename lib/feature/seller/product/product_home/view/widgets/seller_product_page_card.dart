import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class SellerProductPageCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String sku;
  final String status;
  final Color statusColor;
  final String category;
  final int stock;
  final double stockProgress;
  final VoidCallback? onTap;

  const SellerProductPageCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.sku,
    required this.status,
    required this.statusColor,
    required this.category,
    required this.stock,
    required this.stockProgress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.r),
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 1,
              color: AppColors.gray8E.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row → Image + Text + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Image + Title + SKU
                Row(
                  children: [
                    CachedImageWidget(
                      imageUrl: imageUrl,
                      height: 40.h,
                      width: 40.w,
                      borderRadius: BorderRadius.circular(4.r),
                      errorWidget: Container(
                        height: 40.h,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: AppColors.gray8E.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 18.r,
                          color: AppColors.gray66,
                        ),
                      ),
                    ),
                    8.horizontalSpace,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 200.w,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getTextStyle(
                              color: AppColors.black56,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        4.verticalSpace,
                        SizedBox(
                          width: 200.w,
                          child: Text(
                            "SKU : $sku",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getTextStyle(
                              color: AppColors.black56,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                /// Status Chip
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 4.5.h,
                  ),
                  decoration: ShapeDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13.5.r),
                    ),
                  ),
                  child: Text(
                    status,
                    style: getTextStyle(
                      color: statusColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            12.verticalSpace,

            /// Bottom Row → Category + Stock Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Category
                Text(
                  category,
                  style: getTextStyle(
                    color: AppColors.black56,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                /// Stock Progress
                SizedBox(
                  width: 120.w,
                  child: Row(
                    children: [
                      Text(
                        stock.toString(),
                        style: getTextStyle(
                          color: AppColors.green81,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.28,
                        ),
                      ),
                      8.horizontalSpace,
                      Expanded(
                        child: LinearProgressIndicator(
                          value: stockProgress,
                          color: AppColors.green81,
                          backgroundColor: AppColors.gray8E,
                          minHeight: 6.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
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
}
