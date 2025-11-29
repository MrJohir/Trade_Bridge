import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/routes/app_routes.dart';
import 'package:hamdann71/feature/common/auth/controller/lets_get_controller.dart';

class LetsGetScreen extends GetView<LetsGetController> {
  const LetsGetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String role = Get.arguments?['role'] ?? "No role";
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 80.h,
          bottom: 16.h,
        ),
        child: Center(
          child: Column(
            children: [
              /// top
              Text(
                'Let’s Get Started',
                style: getTextStyle(
                  fontSize: 24,
                  color: AppColors.black2424,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                  height: 1.5,
                ),
              ),
              30.verticalSpace,

              ///signup option
              Obx(
                () => _buildSigninButton(
                  'Continue with Google',
                  IconPath.iconGoogle,
                  ontap: () async {
                    await controller.signInWithGoogle(role: role);
                  },
                  isLoading: controller.isGoogleLoading.value,
                ),
              ),

              10.verticalSpace,
              _buildSigninButton(
                'Continue with Email',
                IconPath.email,
                ontap: () {
                  Get.toNamed(AppRoute.signup, arguments: {'role': role});
                },
              ),

              50.verticalSpace,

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
      ),
    );
  }

  Widget _buildSigninButton(
    String title,
    String imagePath, {
    void Function()? ontap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: isLoading ? null : ontap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),

        width: double.infinity,

        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.white1DC),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: 20.r,
                  width: 20.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(imagePath, width: 24.w, height: 24.w),
                    SizedBox(width: 10.w),
                    Text(
                      title,
                      style: getTextStyle(
                        fontSize: 16,
                        color: AppColors.black2424,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                        height: 1.5,
                      ),
                    ),

                    ///bottom
                  ],
                ),
        ),
      ),
    );
  }
}
