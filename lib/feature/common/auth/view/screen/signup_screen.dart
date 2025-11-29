import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_text_feild.dart';
import 'package:hamdann71/core/common/common_widgets/textfeild_error_text.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/view/screen/adress_information.dart';
import 'package:hamdann71/feature/common/auth/controller/signup_controller.dart';
import 'package:hamdann71/feature/seller/signup_information/view/screen/adress_and_payment_informmation.dart';

//just work on controller
class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});
  final SignupController controller = Get.put(SignupController());

  @override
  Widget build(BuildContext context) {
    final String role = Get.arguments?['role'] ?? "No role";

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 70.h,
          bottom: 50.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Signup as $role',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: Text(
                'Create an account and start your journey with us, we are here for you',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 20),

            ///
            ///name textfield
            _title("Name"),
            5.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.nameController,
                    hintText: 'Enter your name',
                  ),
                  ErrorText(error: controller.nameError.value),
                ],
              ),
            ),
            20.verticalSpace,

            ///  Email textfield
            _title("Email"),
            5.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.emailController,
                    hintText: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  ErrorText(error: controller.emailError.value),
                ],
              ),
            ),
            20.verticalSpace,
            //  password field
            _title("Password"),
            5.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.passwordController,
                    hintText: 'Enter your password',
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
            20.verticalSpace,

            //  confirm password
            _title("Confirm Password"),
            5.verticalSpace,
            Obx(
              () => Column(
                children: [
                  CommonTextFeild(
                    controller: controller.confirmPasswordController,
                    hintText: 'Re-enter your password',
                    isPassword: true,
                    obscureText: controller.obscureConfirmPassword.value,
                    onSuffixIconTap: () {
                      controller.obscureConfirmPassword.value =
                          !controller.obscureConfirmPassword.value;
                    },
                  ),
                  ErrorText(error: controller.confirmPasswordError.value),
                ],
              ),
            ),

            // Expanded(child: SizedBox()),
            Spacer(),
            CommonButton(
              text: 'Signup',
              onTap: () {
                if (controller.validateAll()) {
                  debugPrint('Role: $role');
                  role == 'Buyer'
                      ? Get.to(() => BuyerAdressInformation())
                      : Get.to(() => SellerAdressAndPaymentInformmation());
                }
              },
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
