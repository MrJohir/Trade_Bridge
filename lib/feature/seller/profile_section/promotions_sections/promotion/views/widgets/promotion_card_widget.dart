// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/feature/seller/home/models/marketing_promotion_model.dart';

class PromotionCardWidget extends StatelessWidget {
  /// promotion card widget to display promotion information
  /// [promotion] - promotion data to display
  /// [index] - promotion index for actions
  /// [onPause] - callback function when pause button is pressed
  /// [onDetails] - callback function when details button is pressed
  const PromotionCardWidget({
    super.key,
    required this.promotion,
    required this.index,
    required this.onPause,
    required this.onDetails,
  });

  final MarketingPromotionModel promotion;
  final int index;
  final VoidCallback onPause;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 370.w,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.promotionCardBackground,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderGray, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // title and status row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  promotion.promotionName,
                  style: getTextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 70.w,
                height: 26.h,
                decoration: BoxDecoration(
                  color: promotion.isActive
                      ? AppColors.activeStatusBackground
                      : AppColors.gray.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13.5.r),
                ),
                child: Center(
                  child: Text(
                    promotion.statusText,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: promotion.isActive
                          ? AppColors.activeStatusText
                          : AppColors.gray,
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // promotion details
          Column(
            children: [
              _buildDetailRow('Type', promotion.promotionType),
              SizedBox(height: 8.h),
              _buildDetailRow('Discount', promotion.discountText),
              SizedBox(height: 8.h),
              _buildDetailRow('End Date', promotion.endDateText),
              SizedBox(height: 8.h),
              _buildDetailRow(
                'Remaining Days',
                '${promotion.remainingDays} days',
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // action buttons
          Row(
            children: [
              // pause button
              Expanded(
                child: GestureDetector(
                  onTap: onPause,
                  child: Container(
                    height: 40.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.darkTeal, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          IconPath.pauseIcon,
                          width: 16.w,
                          height: 16.h,
                          color: AppColors.darkTeal,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Pause',
                          style: getTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: 16.w),

              // details button
              Visibility(
                replacement: SizedBox.shrink(),
                visible: StorageService.subscriptionPlan == 'advance' ||
                    StorageService.subscriptionPlan == 'advanceYearly',
                child: Expanded(
                  child: CommonButton(
                    text: 'Details',
                    onTap: onDetails,
                    color: AppColors.darkTeal,
                    textcolor: AppColors.sunsetOrange,
                    height: 40.h,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// build detail row widget
  /// [label] - label text
  /// [value] - value text
  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.gray,
            letterSpacing: -0.28,
          ),
        ),
        Text(
          value,
          style: getTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }
}
