import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/common/auth/controller/signup_controller.dart';
import 'package:hamdann71/feature/seller/signup_information/controller/business_information_controller.dart';
import 'package:hamdann71/feature/seller/signup_information/controller/address_payment_controller.dart';

class SellerSignupController extends GetxController {
  final SignupController signupController = Get.find();
  final BusinessInformationController businessController = Get.find();
  final AddressPaymentController addressController = Get.find();

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  final NetworkCaller _networkCaller = NetworkCaller();

  Future<bool> submitSeller() async {
    debugPrint("submitSeller called ✅");

    // ---- Basic Info ----
    final name = signupController.nameController.text.trim();
    final email = signupController.emailController.text.trim();
    final password = signupController.passwordController.text.trim();
    final confirmPassword = signupController.confirmPasswordController.text
        .trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar(
        "Error",
        "Please fill all required fields (Name, Email, Password).",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return false;
    }

    if (password != confirmPassword) {
      Get.snackbar(
        "Error",
        "Passwords do not match.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return false;
    }

    isLoading.value = true;
    EasyLoading.show();

    try {
      // Prepare form fields as flat key-value pairs
      final Map<String, String> fields = {
        'name': name,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
        'role': 'Seller',
        'businessName': businessController.businessNameController.text.trim(),
        // Add address fields directly as flat key-value pairs
        'state': addressController.selectedState.value.trim(),
        'city': addressController.selectedCity.value.trim(),
        'zip': addressController.zipController.text.trim(),
        'streetAddress': addressController.streetAddressController.text.trim(),
        // Add business info fields directly as flat key-value pairs
        'businessType': businessController.selectedBusinessType.value,
        'businessDescription': businessController
            .businessDescriptionController
            .text
            .trim(),
        'country': businessController.selectedCountry.value,
        'phoneNumber': businessController.phoneNumberController.text.trim(),
        'checkoutSecretKey':
            addressController.checkoutSecretKeyController.text.trim(),
        'checkoutProcessingChannelId': addressController
            .checkoutProcessingChannelIdController.text
            .trim(),
      };

      // Prepare files if business logo is available
      List<http.MultipartFile> files = [];
      if (businessController.selectedBusinessLogo.value.isNotEmpty) {
        final file = File(businessController.selectedBusinessLogo.value);
        if (await file.exists()) {
          files.add(
            await http.MultipartFile.fromPath('businessLogo', file.path),
          );
        }
      }

      // Make the API call using NetworkCaller
      final ResponseData response = await _networkCaller.multipartRequest(
        '${ApiConstant.baseUrl}user/create',
        fields: fields,
        files: files,
      );

      isLoading.value = false;
      EasyLoading.dismiss();

      if (response.isSuccess) {
        return true;
      } else {
        errorMessage.value =
            response.errorMessage;
        Get.snackbar(
          "Error",
          errorMessage.value,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = "Failed to connect to server. Please try again.";
      Get.snackbar(
        "Error",
        errorMessage.value,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      debugPrint("Error during signup: $e");
      return false;
    }
  }
}
