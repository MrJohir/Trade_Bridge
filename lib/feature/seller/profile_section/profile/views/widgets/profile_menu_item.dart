import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';

class ProfileMenuItem extends StatelessWidget {
  final String iconPath;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showArrow;

  const ProfileMenuItem({
    super.key,
    required this.iconPath,
    required this.title,
    required this.onTap,
    this.trailing,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.szR12),
      child: Row(
        children: [
          // icon
          SvgPicture.asset(
            iconPath,
            width: AppSizes.szW24,
            height: AppSizes.szH24,
          ),

          SizedBox(width: AppSizes.szW8),

          // title
          Expanded(
            child: Text(
              title,
              style: getTextStyle(
                fontSize: AppSizes.font16,
                fontWeight: FontWeight.w500,
                color: AppColors.profileText565,
                letterSpacing: -0.32,
                height: 1.3,
              ),
            ),
          ),

          // trailing widget or arrow
          if (trailing != null)
            trailing!
          else if (showArrow)
            SvgPicture.asset(
              IconPath.profileArrowRight,
              width: AppSizes.szW24,
              height: AppSizes.szH24,
            ),
        ],
      ),
    );
  }
}
