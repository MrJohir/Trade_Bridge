import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/common/auth/controller/set_new_password_controller.dart';

class SetNewPasswordScreen extends StatelessWidget {
  const SetNewPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SetNewPasswordController>();
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
              SizedBox(height: 20.h),
              
              // Custom App Bar
              // CommonAppbar(
              //   title: '',
              //   showBackButton: true,
              //   onBackTap: () => Get.back(),
              // ),

              SizedBox(height: 32.h),

              // Title and Description
              Column(
                children: [
                  Text(
                    'Set New Password',
                    style: getTextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black2424,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Please enter your new password and confirm it.',
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.black56,
                      letterSpacing: -0.28,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 40.h),

              // Password Input Section
              Column(
                children: [
                  // Password Field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Password',
                        style: getTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                          letterSpacing: -0.28,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Obx(
                        () => CommonTextFeild(
                          controller: controller.passwordController,
                          hintText: 'Enter new password',
                          isPassword: true,
                          obscureText: controller.obscurePassword.value,
                          onSuffixIconTap: controller.togglePasswordVisibility,
                          fillColor: const Color(0xFFFAFAF6),
                          redius: 84,
                          validator: (value) {
                            controller.validateFields();
                            return controller.passwordError.value;
                          },
                          errorText: controller.passwordError.value,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Confirm Password Field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Confirm Password',
                        style: getTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black56,
                          letterSpacing: -0.28,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Obx(
                        () => CommonTextFeild(
                          controller: controller.confirmPasswordController,
                          hintText: 'Confirm new password',
                          isPassword: true,
                          obscureText: controller.obscureConfirmPassword.value,
                          onSuffixIconTap: controller.toggleConfirmPasswordVisibility,
                          fillColor: const Color(0xFFFAFAF6),
                          redius: 84,
                          validator: (value) {
                            controller.validateFields();
                            return controller.confirmPasswordError.value;
                          },
                          errorText: controller.confirmPasswordError.value,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 40.h),

              // Update Password Button
              Obx(
                () => CommonButton(
                  text: controller.isLoading.value ? 'Updating...' : 'Update Password',
                  onTap: controller.isLoading.value 
                    ? () {} 
                    : () {
                        if (formKey.currentState?.validate() ?? false) {
                          controller.resetPassword();
                        }
                      },
                  color: AppColors.primaryColor,
                  textcolor: AppColors.buttontext,
                  height: 48.h,
                ),
              ),

              const Spacer(),
            ],
          ), // Column
        ), // Form
      ), // Padding
    ), // SafeArea
  ); // Scaffold
  }
}