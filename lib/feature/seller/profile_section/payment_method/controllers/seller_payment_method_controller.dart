import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/profile_section/profile/controllers/profile_controller.dart';

class SellerPaymentMethodController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController checkoutSecretKeyController =
      TextEditingController();
  final TextEditingController checkoutProcessingChannelIdController =
      TextEditingController();

  final RxBool isSubmitting = false.obs;

  // Regular expressions for validation
  static final RegExp secretKeyPattern = RegExp(r'^sk_sbox_[a-z0-9]{24}$');
  static final RegExp channelIdPattern = RegExp(r'^pc_[a-z0-9]{24}$');

  // String? validateSecretKey(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return 'Secret key is required';
  //   }
  //   if (!secretKeyPattern.hasMatch(value)) {
  //     return 'Invalid secret key format. Should start with sk_sbox_ followed by 24 characters';
  //   }
  //   return null;
  // }

  // String? validateChannelId(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return 'Channel ID is required';
  //   }
  //   if (!channelIdPattern.hasMatch(value)) {
  //     return 'Invalid channel ID format. Should start with pc_ followed by 24 characters';
  //   }
  //   return null;
  // }

  late final ProfileController profileController;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ProfileController>()) {
      profileController = ProfileController.instance;
    } else {
      profileController = Get.put(ProfileController());
    }
    // checkoutSecretKeyController.text =
    //     profileController.checkoutSecretKey.value;
    // checkoutProcessingChannelIdController.text =
    //     profileController.checkoutProcessingChannelId.value;
  }

  @override
  void onClose() {
    checkoutSecretKeyController.dispose();
    checkoutProcessingChannelIdController.dispose();
    super.onClose();
  }

  Future<void> submitPaymentCredentials() async {
    if (isSubmitting.value) return;

    // if (!formKey.currentState!.validate()) {
    //   EasyLoading.showError('Please check the form for errors');
    //   return;
    // }

    final userId = StorageService.userId;
    final token = StorageService.token;

    if (userId == null || token == null) {
      EasyLoading.showError('User session expired. Please login again.');
      return;
    }

    final refreshToken = StorageService.refreshToken;
    final headers = <String, String>{};
    if (refreshToken != null && refreshToken.isNotEmpty) {
      headers['Cookie'] = 'refreshToken=$refreshToken';
    }

    final requestBody = {
      'name': profileController.userName.value.trim(),
      'state': profileController.userState.value.trim(),
      'city': profileController.userCity.value.trim(),
      'zip': profileController.userZip.value.trim(),
      'streetAddress': profileController.userStreetAddress.value.trim(),
      'checkoutSecretKey': checkoutSecretKeyController.text.trim(),
      'checkoutProcessingChannelId': checkoutProcessingChannelIdController.text.trim(),
      'isPaidPlan': profileController.isPaidPlan.value,
      'subscriptionPlan': profileController.userPlan.value,
    };

    final url = ApiConstant.baseUrl + ApiConstant.updateProfile(userId);

    isSubmitting.value = true;
    EasyLoading.show(status: 'Updating payment details...');

    try {
      final ResponseData response = await NetworkCaller().putRequest(
        url,
        body: requestBody,
        token: token,
        headers: headers.isEmpty ? null : headers,
      );

      if (response.isSuccess) {
        EasyLoading.showSuccess('Payment credentials updated successfully!');
        profileController.checkoutSecretKey.value = checkoutSecretKeyController
            .text
            .trim();
        // profileController.checkoutProcessingChannelId.value =
        //     checkoutProcessingChannelIdController.text.trim();
        await profileController.loadUserProfile();
        Get.back();
      } else {
        final message = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update payment credentials. Please try again.';
        EasyLoading.showError(message);
        AppLoggerHelper.error(
          'Failed to update payment credentials',
          response.responseData,
        );
      }
    } catch (error) {
      EasyLoading.showError('An error occurred. Please try again.');
      AppLoggerHelper.error('Payment credentials update error', error);
    } finally {
      isSubmitting.value = false;
      EasyLoading.dismiss();
    }
  }
}
