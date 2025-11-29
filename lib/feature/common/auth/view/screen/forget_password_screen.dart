import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/common/auth/controller/forget_password_controller.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgetPasswordController>();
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
                    'Forget Password',
                    style: getTextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black2424,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Please enter your email address for confirmation code.',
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

              // Email Input Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Email',
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.black56,
                      letterSpacing: -0.28,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Obx(() => CommonTextFeild(
                      controller: controller.emailController,
                      hintText: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                      fillColor: const Color(0xFFFAFAF6),
                      redius: 84,
                      // Validator that triggers on form validation
                      validator: (value) {
                        controller.validateEmail();
                        return controller.emailError.value;
                      },
                      errorText: controller.emailError.value,
                    )),
                  
                ],
              ),

              SizedBox(height: 40.h),

              // Send Button
              Obx(() => 
                CommonButton(
                  text: controller.isLoading.value ? 'Sending...' : 'Send',
                  onTap: controller.isLoading.value 
                    ? () {} 
                    : () {
                        if (formKey.currentState?.validate() ?? false) {
                          controller.sendForgetPasswordRequest();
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