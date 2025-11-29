import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/core/utils/validators/app_validator.dart';
import 'package:hamdann71/routes/app_routes.dart';

class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  final TextEditingController emailController = TextEditingController();


  var emailError = RxnString();
  var isLoading = false.obs;

  /// Validate email field
  bool validateEmail() {
    emailError.value = AppValidator.validateEmail(emailController.text);
    return emailError.value == null;
  }

  /// Send forget password request
  Future<void> sendForgetPasswordRequest() async {
    if (!validateEmail()) return;

    try {
      isLoading.value = true;
      // EasyLoading.show(status: 'Sending...');

      Map<String, dynamic> body = {
        'email': emailController.text.trim(),
      };

      ResponseData response = await NetworkCaller().postRequest(ApiConstant.forgetPasswordUrl, body: body);

      if (response.isSuccess) {
        EasyLoading.showSuccess('Verification code sent to your email');
        
        // Navigate to OTP screen with email parameter
        Get.toNamed(AppRoute.verifyOtp, arguments: {
          'email': emailController.text.trim(),
        });

        AppLoggerHelper.info('Forget password request sent successfully');
      } else {
        EasyLoading.showError(
          response.responseData?['message'] ?? 'Failed to send request',
        );
        AppLoggerHelper.error('Forget password failed: ${response.errorMessage}');
      }
    } catch (error) {
      EasyLoading.showError('Something went wrong. Please try again.');
      AppLoggerHelper.error('Forget password error: $error', error);
    } finally {
      isLoading.value = false;
      EasyLoading.dismiss();
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}