import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/common_widgets/textfeild_error_text.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/routes/app_routes.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/common/auth/controller/login_controller.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final LoginController controller = Get.put(
    LoginController(),
    permanent: true,
  );
  @override
  Widget build(BuildContext context) {
    //clear all fields and errors

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 80,
          bottom: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Sign In",
                style: getTextStyle(
                  color: AppColors.black2424,
                  fontSize: 24,

                  fontWeight: FontWeight.w600,
                  height: 1.20,
                ),
              ),
            ),
            10.verticalSpace,
            Center(
              child: Text(
                "Enter your details to login to your account and start your journey with us",
                style: getTextStyle(
                  color: AppColors.black56,
                  fontSize: 16,
                  height: 1.50,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            20.verticalSpace,
            _title("Email"),
            10.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.emailController,
                    hintText: "Enter your email",
                    keyboardType: TextInputType.emailAddress,
                  ),
                  ErrorText(error: controller.emailError.value),
                ],
              ),
            ),
            20.verticalSpace,

            _title("Password"),
            10.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.passwordController,
                    hintText: "Enter your password",
                    isPassword: true,
                    obscureText: controller.obscurePassword.value,
                    onSuffixIconTap: () {
                      controller.obscurePassword.value =
                          !controller.obscurePassword.value;
                    },
                  ),
                  ErrorText(error: controller.passwordError.value),
                ],
              ),
            ),
            40.verticalSpace,

            /// Sign In button
            Obx(
              () => CommonButton(
                text: controller.isLoading.value ? "Signing In..." : "Sign In",
                onTap: () async {
                  if (controller.validateAll()) {
                    // Call the login API
                    await controller.login();

                    // Clear fields only if login is successful
                    if (controller.userData.isNotEmpty) {
                      controller.clearAll();
                      // Navigation is already handled inside controller.login()
                    }
                  }
                },
              ),
            ),
            50.verticalSpace,

            //forgot password
            Center(
              child: GestureDetector(
                onTap: () => Get.toNamed(AppRoute.forgetPassword),
                child: Text(
                  'Forget Password?',
                  textAlign: TextAlign.center,
                  style: getTextStyle(
                    color: const Color(0xFF333333),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                ),
              ),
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
                  "don't  have an account? ",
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
                    Get.toNamed(AppRoute.role);
                  },
                  child: Text(
                    'Sign Up',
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

  Text _title(String title) {
    return Text(
      title,
      style: getTextStyle(
        color: const Color(0xFF565656),
        fontSize: 14,
        height: 1.50,
        letterSpacing: -0.28,
      ),
    );
  }
}
