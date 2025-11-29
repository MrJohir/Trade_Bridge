import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/buyer/sign_up_information/controller/payment_controller.dart';
import 'package:hamdann71/feature/common/auth/controller/signup_controller.dart';
import 'information_controller.dart';
import 'preference controller.dart';

class BuyerSignupController extends GetxController {
  final NetworkCaller networkCaller = NetworkCaller();
  final BuyerPreferencesController preferencesController = Get.find();
  final BuyerPaymentController paymentController = Get.find();
  final BuyerSignupInformationController addressController = Get.find();
  final SignupController signupController = Get.find();

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  /// Returns true if signup is successful, false otherwise
  Future<bool> submitBuyer() async {
    debugPrint("submitBuyer called");

    isLoading.value = true;
    errorMessage.value = '';

    final body = {
      "name": signupController.nameController.text.trim(),
      "email": signupController.emailController.text.trim(),
      "password": signupController.passwordController.text.trim(),
      "confirmPassword": signupController.confirmPasswordController.text.trim(),
      "role": "Buyer",
      if (signupController.phoneController.text.trim().isNotEmpty)
        "phone": signupController.phoneController.text.trim(),
      if (preferencesController.selectedItems.isNotEmpty)
        "preferences": preferencesController.selectedItems.toList(),
      if (addressController.selectedState.value.isNotEmpty ||
          addressController.selectedCity.value.isNotEmpty ||
          addressController.streetAddressController.text.trim().isNotEmpty ||
          addressController.postalCodeController.text.trim().isNotEmpty)
        "address": {
          if (addressController.selectedState.value.isNotEmpty)
            "state": addressController.selectedState.value,
          if (addressController.selectedCity.value.isNotEmpty)
            "city": addressController.selectedCity.value,
          if (addressController.streetAddressController.text.trim().isNotEmpty)
            "streetAddress": addressController.streetAddressController.text
                .trim(),
          if (addressController.postalCodeController.text.trim().isNotEmpty)
            "zip": addressController.postalCodeController.text.trim(),
        },
      if (paymentController.cardNumberController.text.trim().isNotEmpty &&
          paymentController.cvvController.text.trim().isNotEmpty &&
          paymentController.expiryController.text.trim().isNotEmpty)
        "paymentMethods": [
          {
            "method": "Visa",
            "cardNumber":
                int.tryParse(
                  paymentController.cardNumberController.text.trim(),
                ) ??
                0,
            "expiryDate": paymentController.expiryController.text.trim(),
            "cvv":
                int.tryParse(paymentController.cvvController.text.trim()) ?? 0,
            "isDefault": true,
          },
        ],
    };

    try {
      final url = '${ApiConstant.baseUrl}${ApiConstant.signup}';
      final headers = {'Content-Type': 'application/json'};
      final response = await networkCaller.postRequest(
        url,
        body: body,
        headers: headers,
      );

      isLoading.value = false;

      if (response.isSuccess && response.responseData != null) {
        Get.snackbar(
          'Success',
          'Signup successful!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true; // ✅ success
      } else {
        errorMessage.value = 'Signup failed: ${response.errorMessage}';
        Get.snackbar(
          'Error',
          errorMessage.value,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return false; // ❌ failure
      }
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        errorMessage.value,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return false; // ❌ failure
    }
  }
}
