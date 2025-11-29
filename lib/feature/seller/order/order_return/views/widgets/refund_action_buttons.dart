import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/common/style/textstyle.dart';
import '../../../../../../core/utils/app_colors.dart';
import '../../../../../../core/utils/sizer.dart';

/// Widget for accept/decline refund buttons
class RefundActionButtons extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final bool isProcessing;
  final bool? isAccepted;
  final bool? isRejected;

  const RefundActionButtons({
    super.key,
    required this.onAccept,
    required this.onDecline,
    this.isProcessing = false,
    this.isAccepted,
    this.isRejected,
  });

  @override
  Widget build(BuildContext context) {
    final bool disableActions =
        isProcessing || (isAccepted ?? false) || (isRejected ?? false);
    final String statusLabel = isAccepted == true
        ? 'Refund accepted'
        : isRejected == true
            ? 'Refund declined'
            : '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // accept button
        GestureDetector(
          onTap: disableActions ? null : onAccept,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // check icon
              Container(
                width: AppSizes.szW16,
                height: AppSizes.szW16,
                decoration: BoxDecoration(
                  color: AppColors.acceptColor,
                  borderRadius: BorderRadius.circular(2.r),
                ),
                child: Icon(Icons.check, color: Colors.white, size: 12.sp),
              ),

              SizedBox(width: AppSizes.szW8),

              Text(
                'Accept',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: disableActions
                      ? AppColors.acceptColor.withValues(alpha: 0.5)
                      : AppColors.acceptColor,
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: AppSizes.szW20),

        // decline button
        GestureDetector(
          onTap: disableActions ? null : onDecline,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // close icon
              SizedBox(
                width: AppSizes.szW16,
                height: AppSizes.szW16,
                child: Icon(
                  Icons.close,
                  color: AppColors.declineColor,
                  size: 14.sp,
                ),
              ),

              SizedBox(width: AppSizes.szW8),

              Text(
                'Decline',
                style: getTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: disableActions
                      ? AppColors.declineColor.withValues(alpha: 0.5)
                      : AppColors.declineColor,
                ),
              ),
            ],
          ),
        ),

        if (isProcessing) ...[
          SizedBox(width: AppSizes.szW16),
          SizedBox(
            width: 18.w,
            height: 18.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor:
                  AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          ),
        ] else if (statusLabel.isNotEmpty) ...[
          SizedBox(width: AppSizes.szW16),
          Text(
            statusLabel,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: (isAccepted ?? false)
                  ? AppColors.acceptColor
                  : AppColors.declineColor,
            ),
          ),
        ],
      ],
    );
  }
}
