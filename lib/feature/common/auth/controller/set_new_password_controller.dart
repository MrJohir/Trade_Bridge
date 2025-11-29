import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/core/utils/validators/app_validator.dart';
import 'package:hamdann71/routes/app_routes.dart';

class SetNewPasswordController extends GetxController {
  static SetNewPasswordController get instance => Get.find();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  var passwordError = RxnString();
  var confirmPasswordError = RxnString();
  var isLoading = false.obs;
  var obscurePassword = true.obs;
  var obscureConfirmPassword = true.obs;
  var email = ''.obs;
  var otp = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Get data from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      email.value = args['email'] ?? '';
      otp.value = args['otp'] ?? '';
    }
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// Validate form fields
  bool validateFields() {
    passwordError.value = AppValidator.validatePassword(passwordController.text);
    confirmPasswordError.value = AppValidator.validateConfirmPassword(
      passwordController.text,
      confirmPasswordController.text,
    );

    return passwordError.value == null && confirmPasswordError.value == null;
  }

  /// Reset password
  Future<void> resetPassword() async {
    if (!validateFields()) return;

    try {
      isLoading.value = true;
      // EasyLoading.show(status: 'Updating password...');

      Map<String, dynamic> body = {
        'email': email.value,
        'code': otp.value,
        'newPassword': passwordController.text.trim(),
      };

      ResponseData response = await NetworkCaller().postRequest(ApiConstant.setNewPasswordUrl, body: body);

      if (response.isSuccess) {
        EasyLoading.showSuccess('Password updated successfully');

        // Navigate back to login screen
        Get.offAllNamed(AppRoute.getLoginScreen());

        AppLoggerHelper.info('Password reset successful');
      } else {
        EasyLoading.showError(
          response.responseData?['message'] ?? 'Failed to update password',
        );
        AppLoggerHelper.error('Password reset failed: ${response.errorMessage}');
      }
    } catch (error) {
      EasyLoading.showError('Something went wrong. Please try again.');
      AppLoggerHelper.error('Password reset error: $error', error);
    } finally {
      isLoading.value = false;
      EasyLoading.dismiss();
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}