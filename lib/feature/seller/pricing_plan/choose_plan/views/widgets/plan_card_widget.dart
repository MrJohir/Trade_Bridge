import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import '../../controllers/choose_plan_controller.dart';
import '../../models/pricing_plan_model.dart';

class PlanCardWidget extends StatelessWidget {
  final PricingPlanModel plan;
  final VoidCallback onGetStarted;

  const PlanCardWidget({
    super.key,
    required this.plan,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final controller = ChoosePlanController.instance;

    return Obx(() {
      final isYearly = controller.isYearlySelected.value;
      final features = plan.getFeaturesForType(isYearly);
      final price = plan.getFormattedPriceForType(isYearly);
      final duration = plan.getDurationForType(isYearly);

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.borderColor),
        ),
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // plan name and description
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${plan.title} ${isYearly ? 'Yearly' : 'Monthly'}',
                  style: getTextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTeal,
                  ),
                ),
                // SizedBox(height: 8.h),
                // Text(
                //   'Perfect for growing businesses',
                //   style: getTextStyle(
                //     fontSize: 16,
                //     fontWeight: FontWeight.w400,
                //     color: AppColors.gray,
                //     height: 1.5,
                //   ),
                // ),
              ],
            ),

            SizedBox(height: 20.h),

            // price section
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: price,
                    style: getTextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textColor,
                      height: 1.2,
                    ),
                  ),
                  TextSpan(
                    text: duration,
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // features section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "What's included",
                  style: getTextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                    height: 1.3,
                  ),
                ),

                SizedBox(height: 16.h),

                // features list
                if (features.isNotEmpty)
                  Column(
                    children: features
                        .map((feature) => _buildFeatureItem(feature))
                        .toList(),
                  )
                else
                  Text(
                    'No features available',
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.gray,
                    ),
                  ),
              ],
            ),

            SizedBox(height: 20.h),

            // get started button
            CommonButton(
              text: "Get Started",
              onTap: onGetStarted,
              color: AppColors.darkTeal,
              textcolor: AppColors.brightYellow,
            ),
          ],
        ),
      );
    });
  }

  /// builds individual feature item with check icon
  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // check icon
          SizedBox(
            width: 24.w,
            height: 24.h,
            child: SvgPicture.asset(
              IconPath.checkIcon,
              width: 24.w,
              height: 24.h,
            ),
          ),

          SizedBox(width: 8.w),

          // feature text
          Expanded(
            child: Text(
              feature,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.black56,
                height: 1.3,
                letterSpacing: -0.32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
