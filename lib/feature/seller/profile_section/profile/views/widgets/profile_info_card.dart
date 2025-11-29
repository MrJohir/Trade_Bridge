import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProfileInfoCard extends StatelessWidget {
  final String iconPath;
  final String label;
  final String value;

  const ProfileInfoCard({
    super.key,
    required this.iconPath,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // icon
        SvgPicture.asset(
          iconPath,
          width: AppSizes.szW24,
          height: AppSizes.szH24,
        ),

        SizedBox(width: AppSizes.szW8),

        // label and value
        Expanded(
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: getTextStyle(
                  fontSize: AppSizes.font16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.profileText565,
                  letterSpacing: -0.32,
                  height: 1.3,
                ),
              ),

              SizedBox(height: AppSizes.szH4),

              Text(
                value,
                style: getTextStyle(
                  fontSize: AppSizes.font14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.profileText898,
                  letterSpacing: -0.28,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
