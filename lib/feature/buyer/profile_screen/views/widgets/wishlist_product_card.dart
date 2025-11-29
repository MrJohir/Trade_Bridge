import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/common/widgets/cached_image_widget.dart';

class WishlistProductCard extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String price;
  final String currency;
  final double rating;
  final String reviewCount;
  final bool isSelected;
  final Function(bool) onSelectionChanged;
  final VoidCallback? onTap;

  const WishlistProductCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.price,
    this.currency = 'AED',
    required this.rating,
    required this.reviewCount,
    required this.isSelected,
    required this.onSelectionChanged,
    this.onTap,
  });

  @override
  State<WishlistProductCard> createState() => _WishlistProductCardState();
}

class _WishlistProductCardState extends State<WishlistProductCard> {
  late bool _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.isSelected;
  }

  @override
  void didUpdateWidget(covariant WishlistProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSelected != widget.isSelected) {
      _selected = widget.isSelected;
    }
  }

  void _toggleSelection() {
    setState(() => _selected = !_selected);
    widget.onSelectionChanged(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: widget.onTap,
        child: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(235, 235, 235, 1),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// -- Checkbox (Top Left)
              Row(
                children: [
                  // Use an IconButton inside a fixed-size Container so taps are reliably handled
                  Container(
                    width: 20.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(color: AppColors.greyText, width: 2),
                      color: _selected
                          ? AppColors.buttontext
                          : Colors.transparent,
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleSelection,
                      child: Center(
                        child: _selected
                            ? Icon(
                                Icons.check,
                                size: 14.sp,
                                color: Colors.white,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),

              SizedBox(height: 8.h),

              /// -- Product Image (flexible to avoid overflow inside grid cell)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: CachedImageWidget(
                    imageUrl: widget.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorWidget: Container(
                      color: const Color.fromRGBO(217, 217, 217, 1),
                      child: Icon(
                        Icons.broken_image,
                        size: 40.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 8.h),

              /// -- Product Title
              Text(
                widget.title,
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black56,
                  letterSpacing: -0.32,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 8.h),

              /// -- Price and Rating Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// -- Price
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: widget.price,
                          style: getTextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor,
                          ),
                        ),
                        TextSpan(
                          text: ' ${widget.currency}',
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.subtitle89,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// -- Rating
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: const Color(0xFFF8DB05),
                        size: 16.sp,
                      ),
                      SizedBox(width: 4.w),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: widget.rating.toString(),
                              style: getTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFF8DB05),
                              ),
                            ),
                            TextSpan(
                              text: ' (${widget.reviewCount})',
                              style: getTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.subtitle89,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
