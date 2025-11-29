import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/buyer/product_details/controllers/product_details_controller.dart';
import 'package:logger/logger.dart';

/// Widget for the Customer Reviews section content
class CustomerReviewsContent extends StatelessWidget {
  final String? productId; // Optional productId parameter

  const CustomerReviewsContent({super.key, this.productId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailsController>();

    return Obx(() {
      final reviews = controller.product.value?.reviews ?? [];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // // Rating filter buttons
          // SingleChildScrollView(
          //   child: Row(
          //     spacing: AppSizes.szW16,
          //     children: [
          //       _buildRatingFilterButton('1'),
          //       _buildRatingFilterButton('2'),
          //       _buildRatingFilterButton('3'),
          //       _buildRatingFilterButton('4'),
          //       _buildRatingFilterButton('5'),
          //     ],
          //   ),
          // ),
          SizedBox(height: AppSizes.szH16),

          // Add Review button
          GestureDetector(
            onTap: () => _showAddReviewDialog(context, controller),
            child: Row(
              children: [
                Text(
                  'Add Review',
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(width: AppSizes.szW8),
                Icon(
                  Icons.add,
                  size: AppSizes.szR16,
                  color: AppColors.textColor,
                ),
              ],
            ),
          ),

          // Reviews list
          if (reviews.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.szH24),
              child: Center(
                child: Text(
                  'No reviews yet. Be the first to review!',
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
                return CustomerReviewWidget(
                  reviewerName: review.userId ?? 'Anonymous',
                  reviewText: review.comment ?? '',
                  date: 'Recent',
                  rating: review.rating ?? 0.0,
                );
              },
            ),
        ],
      );
    });
  }

  void _showAddReviewDialog(
    BuildContext context,
    ProductDetailsController controller,
  ) {
    final RxDouble rating = 5.0.obs;
    final TextEditingController commentController = TextEditingController();

    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.szR16),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.szW24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Add Your Review',
                style: getTextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: AppSizes.szH20),

              // Rating
              Text(
                'Rating',
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: AppSizes.szH8),
              Obx(
                () => RatingBar.builder(
                  initialRating: rating.value,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: false,
                  itemCount: 5,
                  itemSize: 40,
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Color(0xFFFFC107)),
                  onRatingUpdate: (value) {
                    rating.value = value;
                  },
                ),
              ),

              SizedBox(height: AppSizes.szH20),

              // Comment
              Text(
                'Comment',
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: AppSizes.szH8),

              // CommonTextFeild(
              //   controller: commentController,
              //   hintText: 'Write your review here...',
              //   maxlines: 4,
              // ),
              TextField(
                controller: commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Write your review here...',
                  hintStyle: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFB0B0B0),
                  ),
                  contentPadding: EdgeInsets.all(AppSizes.szW12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.szR8),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.szR8),
                    borderSide: const BorderSide(
                      color: Color(0xFF0C4651),
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.szR8),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                      width: 1,
                    ),
                  ),
                ),
              ),

              SizedBox(height: AppSizes.szH24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      text: 'Cancel',
                      onTap: () => Get.back(),
                      color: Colors.grey.shade300,
                      textcolor: AppColors.textColor,
                    ),
                  ),
                  SizedBox(width: AppSizes.szW16),
                  Expanded(
                    child: CommonButton(
                      text: 'Submit',
                      onTap: () async {
                        if (commentController.text.trim().isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please write a comment',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }

                        // Get productId from controller first, then fallback to widget parameter
                        final productId =
                            controller.currentProductId ?? this.productId;
                        Logger().w(
                          'Controller current product ID: ${controller.currentProductId}',
                        );
                        Logger().w(
                          'Widget product ID parameter: ${this.productId}',
                        );
                        Logger().w('Final product ID to use: $productId');

                        if (productId != null && productId.isNotEmpty) {
                          Get.back(); // Close dialog first
                          await controller.addReview(
                            productId:
                                controller.product.value?.id ?? productId,
                            rating: rating.value,
                            comment: commentController.text.trim(),
                          );
                        } else {
                          Get.snackbar(
                            'Error',
                            'Product ID not found. Please try again.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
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

}

/// Widget for displaying individual customer review
class CustomerReviewWidget extends StatelessWidget {
  final String reviewerName;
  final String reviewText;
  final String date;
  final double rating;

  const CustomerReviewWidget({
    super.key,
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
        // Reviewer name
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

        // SizedBox(height: AppSizes.szH8),

        // Star rating
        // Row(
        //   children: List.generate(
        //     5,
        //     (index) => Icon(
        //       index < rating.floor()
        //           ? Icons.star
        //           : (index < rating && rating % 1 != 0)
        //           ? Icons.star_half
        //           : Icons.star_border,
        //       color: const Color(0xFFFFA726),
        //       size: AppSizes.szR16,
        //     ),
        //   ),
        // ),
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
