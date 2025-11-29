import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/product/product_details/controller/seller_product_detail_controller.dart';

/// Widget for the Customer Reviews section content (Seller View)
class SellerCustomerReviewsContent extends StatelessWidget {
  final String productId;

  const SellerCustomerReviewsContent({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerProductDetailController>(tag: productId);

    return Obx(() {
      final product = controller.product.value;
      // Get reviews from raw data
      final reviewsData = product?.raw['reviews'] as List<dynamic>? ?? [];
      final reviews = reviewsData.map((review) {
        if (review is Map<String, dynamic>) {
          return ReviewData(
            userId: review['userId']?.toString() ?? 'Anonymous',
            comment: review['comment']?.toString() ?? '',
            rating: (review['rating'] is num)
                ? (review['rating'] as num).toDouble()
                : 0.0,
          );
        }
        return ReviewData(userId: 'Anonymous', comment: '', rating: 0.0);
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rating filter buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildRatingFilterButton('1'),
                SizedBox(width: AppSizes.szW12),
                _buildRatingFilterButton('2'),
                SizedBox(width: AppSizes.szW12),
                _buildRatingFilterButton('3'),
                SizedBox(width: AppSizes.szW12),
                _buildRatingFilterButton('4'),
                SizedBox(width: AppSizes.szW12),
                _buildRatingFilterButton('5'),
              ],
            ),
          ),

          SizedBox(height: AppSizes.szH16),

          // Reviews list
          if (reviews.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.szH24),
              child: Center(
                child: Text(
                  'No reviews yet for this product.',
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF898A8E),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              separatorBuilder: (context, index) => Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.szH16),
                child: Divider(
                  color: const Color(0xFFE0E0E0),
                  thickness: 1,
                  height: 1,
                ),
              ),
              itemBuilder: (context, index) {
                final review = reviews[index];
                return _CustomerReviewWidget(
                  reviewerName: review.userId,
                  reviewText: review.comment,
                  date: 'Recent',
                  rating: review.rating,
                );
              },
            ),
        ],
      );
    });
  }

  Widget _buildRatingFilterButton(String rating) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.szW16,
        vertical: AppSizes.szH8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.szR8),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating,
            style: getTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(width: AppSizes.szW4),
          Icon(
            Icons.star,
            size: AppSizes.szR14,
            color: const Color(0xFFFFA726),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying individual customer review
class _CustomerReviewWidget extends StatelessWidget {
  final String reviewerName;
  final String reviewText;
  final String date;
  final double rating;

  const _CustomerReviewWidget({
    required this.reviewerName,
    required this.reviewText,
    required this.date,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Reviewer name and rating
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              reviewerName,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.szW16,
                vertical: AppSizes.szH8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.szR8),
                border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    rating.toDouble().toStringAsFixed(0),
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textColor,
                    ),
                  ),
                  SizedBox(width: AppSizes.szW4),
                  Icon(
                    Icons.star,
                    size: AppSizes.szR14,
                    color: const Color(0xFFFFA726),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: AppSizes.szH12),

        // Review text
        Text(
          reviewText,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textColor,
            height: 1.5,
          ),
        ),

        SizedBox(height: AppSizes.szH8),

        // Date
        Text(
          date,
          style: getTextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w400,
            color: AppColors.textColor.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

/// Simple data class to hold review information
class ReviewData {
  final String userId;
  final String comment;
  final double rating;

  ReviewData({
    required this.userId,
    required this.comment,
    required this.rating,
  });
}
