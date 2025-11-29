import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/routes/app_routes.dart';

class VerifyOtpController extends GetxController {
  static VerifyOtpController get instance => Get.find();
  
  var otpCode = ''.obs;
  var isLoading = false.obs;
  var email = ''.obs;
  var isFromForgetPassword = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Get data from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      email.value = args['email'] ?? '';
    }
  }

  /// Update OTP code as user types
  void updateOtpCode(String code) {
    otpCode.value = code;
    debugPrint('OTP Code updated: $code');
  }

  /// Verify OTP code
  Future<void> verifyOtp() async {
    if (otpCode.value.length != 6) return;
    try {
      isLoading.value = true;
      // EasyLoading.show(status: 'Verifying...');

      Map<String, dynamic> body = {
        'email': email.value,
        'otp': otpCode.value,
      };

      ResponseData response = await NetworkCaller().postRequest(ApiConstant.verifyOtpUrl, body: body);

      if (response.isSuccess) {
        EasyLoading.showSuccess('OTP verified successfully');

        Get.toNamed(AppRoute.setNewPassword, arguments: {
          'email': email.value,
          'otp': otpCode.value,
        });
      
        AppLoggerHelper.info('OTP verification successful');
      } else {
        EasyLoading.showError(
          response.errorMessage,
        );
        AppLoggerHelper.error('OTP verification failed: ${response.errorMessage}');
      }
    } catch (error) {
      EasyLoading.showError('Something went wrong. Please try again.');
      AppLoggerHelper.error('OTP verification error: $error', error);
    } finally {
      isLoading.value = false;
      EasyLoading.dismiss();
    }
  }

  /// Resend OTP (Note: User requested not to implement resend functionality)
  Future<void> resendOtp() async {
    // This method is intentionally left empty as per user request
    // The UI will not show a resend button
  }
}