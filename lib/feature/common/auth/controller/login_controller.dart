import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/core/utils/validator_helper.dart';
import 'package:hamdann71/feature/common/auth/controller/auth_session_manager.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find();
  // Instance of NetworkCaller
  final NetworkCaller networkCaller = NetworkCaller();
  // TextEditingControllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String deviceId = '';

  // Error messages
  var emailError = RxnString();
  var passwordError = RxnString();
  // Observables
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var userData = {}.obs;

  // Password visibility
  var obscurePassword = true.obs;

  // Validate fields
  bool validateAll() {
    emailError.value = ValidatorHelper.validateEmail(emailController.text);
    passwordError.value = ValidatorHelper.validatePassword(
      passwordController.text,
    );

    return emailError.value == null && passwordError.value == null;
  }

  Future<void> login() async {
    if (!validateAll()) return;

    isLoading.value = true;
    errorMessage.value = '';

    

    try {
      final deviceInfoPlugin = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        deviceId = androidInfo.id;
        AppLoggerHelper.warning('Android Device Info ID: $deviceId');
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? 'unknown_ios_device';
        AppLoggerHelper.warning('iOS Device Info ID: $deviceId');
      } else {
        deviceId = 'unknown_platform_device';
        AppLoggerHelper.warning('Unknown platform, using fallback device ID');
      }
    } catch (e) {
      deviceId = 'fallback_device_id';
      AppLoggerHelper.error('Failed to get device info: $e', e);
    }

    String url = '${ApiConstant.baseUrl}${ApiConstant.login}';
    Map<String, dynamic> body = {
      'email': emailController.text.trim(),
      'password': passwordController.text.trim(),
      'deviceToken': deviceId,
    };
    Map<String, String> headers = {'Content-Type': 'application/json'};

    ResponseData response = await networkCaller.postRequest(
      url,
      body: body,
      headers: headers,
    );

    isLoading.value = false;

    if (response.isSuccess && response.responseData != null) {
      var data = response.responseData['data'];
      userData.value = data;

      await AuthSessionManager.handleSuccessfulAuth(data);
      AppLoggerHelper.info('Login successful: ${response.responseData}');
    } else {
      errorMessage.value = response.errorMessage;
      Get.snackbar(
        'Login Failed',
        response.responseData['message'],
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      AppLoggerHelper.error('Login failed: ${response.errorMessage}');
    }
  }

  // Clear all fields and errors
  void clearAll() {
    emailController.clear();
    passwordController.clear();
  }

  @override
  void onClose() {
    // Do NOT dispose controllers to allow reusing the controller
    super.onClose();
  }
}
