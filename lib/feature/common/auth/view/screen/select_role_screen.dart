import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/feature/common/auth/controller/signup_controller.dart';
import 'package:hamdann71/routes/app_routes.dart';

class SelectRoleScreen extends StatelessWidget {
  const SelectRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SignupController controller = Get.put(SignupController());

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 80.h,
          bottom: 16.h,
        ),
        child: Column(
          children: [
            //top text
            Center(
              child: Text(
                'Select Your Role',
                style: getTextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
            ),
            10.verticalSpace,
            Center(
              child: Text(
                'Choose a role that matches your interest.',
                style: getTextStyle(
                  color: AppColors.black56,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            20.verticalSpace,

            // Buyer role
            Obx(
              () => roleSelect(
                title: "Buyer",
                subtitle: "Shop unique, local products.",
                icon: IconPath.buyerRole,
                isSelected: controller.selectedRole.value == "Buyer",
                onTap: () => controller.selectRole("Buyer"),
              ),
            ),

            20.verticalSpace,

            // Seller role
            Obx(
              () => roleSelect(
                title: "Seller",
                subtitle: "Sell your amazing products.",
                icon: IconPath.sellerRole,
                isSelected: controller.selectedRole.value == "Seller",
                onTap: () => controller.selectRole("Seller"),
              ),
            ),

            30.verticalSpace,

            CommonButton(
              text: 'Continue',
              onTap: () {
                if (controller.selectedRole.isEmpty) {
                  Get.snackbar("Error", "Please select a role first!");
                  return;
                }
                Get.offAllNamed(
                  AppRoute.letsGetStart,
                  arguments: {"role": controller.selectedRole.value},
                );
              },
            ),

            60.verticalSpace,

            ///already have an account
            ///
            ///
            ///bottom
            Row(
              children: [
                Expanded(child: Divider()),
                10.horizontalSpace,
                Text(
                  "or",
                  style: getTextStyle(
                    fontSize: 16,
                    color: AppColors.subtitle89,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    height: 1.5,
                  ),
                ),
                10.horizontalSpace,
                Expanded(child: Divider()),
              ],
            ),
            20.verticalSpace,
            //already have an account
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: getTextStyle(
                    fontSize: 16,
                    color: AppColors.subtitle89,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    height: 1.5,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Get.offAllNamed(AppRoute.login);
                  },
                  child: Text(
                    'Log in',
                    style: getTextStyle(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w500,
                      color: AppColors.buttontext,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget roleSelect({
    required String title,
    required String subtitle,
    required String icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.1)
              : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : AppColors.white1DC,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Image.asset(icon, height: 48.h, width: 48.w),
            10.horizontalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                5.verticalSpace,
                Text(
                  subtitle,
                  style: getTextStyle(
                    color: AppColors.black56,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
