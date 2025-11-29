import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';

class CommonButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final double? height;
  final double? width;
  final Color? color;
  final Color? bordercolor;
  final Color? textcolor;
  final IconData? icon;

  const CommonButton({
    super.key,
    required this.text,
    required this.onTap,
    this.height,
    this.width,
    this.color,
    this.bordercolor,
    this.textcolor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 48.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: color ?? AppColors.primaryColor,
          border: Border.all(color: bordercolor ?? Colors.transparent),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon != null
                  ? Icon(icon, color: textcolor ?? AppColors.buttontext)
                  : const SizedBox.shrink(),
              10.horizontalSpace,
              Text(
                text,
                style: getTextStyle(
                  color: textcolor ?? AppColors.buttontext,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
