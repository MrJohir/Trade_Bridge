import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/models/pricing_plan_model.dart';

class SubscriptionPlanCardWidget extends StatelessWidget {
  final PricingPlanModel plan;
  final Map<String, dynamic>? expandedPlan; // New parameter for expanded plan data
  final bool isCurrentPlan;
  final String buttonText;
  final VoidCallback onTap;

  const SubscriptionPlanCardWidget({
    super.key,
    required this.plan,
    this.expandedPlan,
    required this.isCurrentPlan,
    required this.buttonText,
    required this.onTap,
  });

  /// Get formatted plan title
  String get _formattedPlanTitle {
    if (expandedPlan != null) {
      final title = expandedPlan!['title'] as String? ?? plan.title;
      final isYearly = expandedPlan!['isYearly'] as bool? ?? false;
      return '$title ${isYearly ? 'Yearly' : 'Monthly'}';
    }
    return '${plan.title} Monthly';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isCurrentPlan
              ? const Color(0xFFE6FF2A)
              : const Color(0xFFE0E0E1),
          width: 1,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// current plan indicator and plan details
          _buildPlanHeader(),

          SizedBox(height: 20.h),

          /// price section
          _buildPriceSection(),

          SizedBox(height: 20.h),

          /// features section
          _buildFeaturesSection(),

          SizedBox(height: 20.h),

          /// action button
          _buildActionButton(),
        ],
      ),
    );
  }

  /// build plan header with current plan indicator
  Widget _buildPlanHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// current plan indicator (only for current plan)
        if (isCurrentPlan) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE6FF2A),
              borderRadius: BorderRadius.circular(43.r),
            ),
            child: Text(
              'Current Plan',
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF0C4651),
              ),
            ),
          ),
          SizedBox(height: 8.h),
        ],

        /// plan name
        Text(
          _formattedPlanTitle,
          style: getTextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0C4651),
          ),
        ),

        // SizedBox(height: 8.h),

        // /// plan description
        // Text(
        //   'Perfect for growing businesses',
        //   style: getTextStyle(
        //     fontSize: 16,
        //     fontWeight: FontWeight.w400,
        //     color: const Color(0xFF898A8E),
        //     height: 1.5,
        //   ),
        // ),
      ],
    );
  }

  /// build price section
  Widget _buildPriceSection() {
    final price = expandedPlan?['price'] ?? plan.formattedMonthlyPrice;
    final duration = expandedPlan?['duration'] ?? '/monthly';
    
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: price,
            style: getTextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0C4651),
              height: 1.2,
            ),
          ),
          TextSpan(
            text: duration,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6B7A00),
            ),
          ),
        ],
      ),
    );
  }

  /// build features section
  Widget _buildFeaturesSection() {
    final features = expandedPlan?['features'] ?? plan.featuresMonthly;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "What's included",
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
            height: 1.3,
          ),
        ),

        SizedBox(height: 16.h),

        /// features list
        if (features.isNotEmpty)
          Column(
            children: features
                .map<Widget>((feature) => _buildFeatureItem(feature))
                .toList(),
          )
        else
          Text(
            'No features available',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF898A8E),
            ),
          ),
      ],
    );
  }

  /// build individual feature item with check icon
  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// check icon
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

          /// feature text
          Expanded(
            child: Text(
              feature,
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF565656),
                height: 1.3,
                letterSpacing: -0.32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// build action button
  Widget _buildActionButton() {
    if (isCurrentPlan) {
      return const SizedBox.shrink(); // no button for current plan
    }

    return CommonButton(
      text: buttonText,
      onTap: onTap,
      color: const Color(0xFF0C4651),
      textcolor: const Color(0xFFE6FF2A),
      height: 48.h,
    );
  }
}
