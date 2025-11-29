import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/feature/seller/profile_section/subscription_plan/controllers/subscription_plan_controller.dart';

class CurrentPlanIndicatorWidget extends StatelessWidget {


  const CurrentPlanIndicatorWidget({super.key,});

  @override
  Widget build(BuildContext context) {
    final planCode = StorageService.subscriptionPlan ?? 'Unknown';
    final formattedPlanName = SubscriptionPlanController.formatPlanName(planCode);
    
    return Container(
      width: double.infinity,
      // height: 72.h,
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      padding: EdgeInsets.all(12.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// current plan label
          Text(
            'Current Plan',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF333333),
            ),
          ),

          /// current plan badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFDFFEA),
              borderRadius: BorderRadius.circular(61.r),
              border: Border.all(color: const Color(0xFF0C4651), width: 1),
            ),
            child: Text(
              formattedPlanName,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0C4651),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
