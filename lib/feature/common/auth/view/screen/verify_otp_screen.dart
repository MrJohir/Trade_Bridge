import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/feature/common/auth/controller/verify_otp_controller.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VerifyOtpController>();
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20.h),
              
              // Custom App Bar
              // CommonAppbar(
              //   title: '',
              //   showBackButton: true,
              //   onBackTap: () => Get.back(),
              // ),

              SizedBox(height: 32.h),

              // Title
              Text(
                'Enter the\nconfirmation code',
                textAlign: TextAlign.center,
                style: getTextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black2424,
                ),
              ),

              SizedBox(height: 32.h),

              // OTP Pin Code Fields inside a Form so validator errors are shown
              Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: PinCodeTextField(
                  // cursorColor: Colors.black,
                  // showCursor: true,
                  validator: (value) => value != null && value.length == 6
                      ? null
                      : 'Please enter complete 6-digit code',
                  keyboardType: TextInputType.number,
                  appContext: context,
                  length: 6,
                  onChanged: controller.updateOtpCode,
                  onCompleted: (value) => controller.updateOtpCode(value),
                  pinTheme: PinTheme(
                    errorBorderColor: Colors.red,
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(8.r),
                    fieldHeight: 40.h,
                    fieldWidth: 40.w,
                    activeBorderWidth: 1,
                    selectedBorderWidth: 1,
                    inactiveBorderWidth: 1,
                    borderWidth: 1,
                    activeColor: const Color(0xFFE5E6EB),
                    selectedColor: const Color(0xFFE5E6EB),
                    inactiveColor: const Color(0xFFE5E6EB),
                    activeFillColor: Colors.white,
                    selectedFillColor: Colors.white,
                    inactiveFillColor: Colors.white,
                  ),
                  enableActiveFill: true,
                  textStyle: getTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0B0A0F),
                  ),
                  backgroundColor: Colors.transparent,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                ),
              ),

              SizedBox(height: 24.h),

              // Description
              Obx(
                () => SizedBox(
                  width: 282.w,
                  child: Column(
                    children: [
                      Text(
                        'Verification code has been sent to the email address ${controller.email.value}',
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
                ),
              ),

              SizedBox(height: 32.h),

              // Continue Button
              Obx(() => 
                CommonButton(
                  text: controller.isLoading.value ? 'Please wait...' : 'Continue',
                  onTap: controller.isLoading.value 
                    ? () {} 
                    : () {
                        if (formKey.currentState?.validate() ?? false) {
                          controller.verifyOtp();
                        }
                      },
                  color: AppColors.primaryColor,
                  textcolor: AppColors.buttontext,
                  height: 48.h,
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}