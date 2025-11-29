import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';

class UpdatePasswordController extends GetxController {
  /// text editing controllers for password fields
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// form key for validation
  final formKey = GlobalKey<FormState>();

  /// password visibility states
  final RxBool isCurrentPasswordVisible = false.obs;
  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;

  /// loading state
  final RxBool isLoading = false.obs;

  /// toggle current password visibility
  void toggleCurrentPasswordVisibility() {
    isCurrentPasswordVisible.value = !isCurrentPasswordVisible.value;
  }

  /// toggle new password visibility
  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  /// toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  /// validate current password
  String? validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter current password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// validate new password
  String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter new password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (value == currentPasswordController.text) {
      return 'New password must be different from current password';
    }
    return null;
  }

  /// validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// update password method
  Future<void> updatePassword() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      EasyLoading.show(status: 'Updating password...');

      // Get token from storage
      final token = StorageService.token;
      if (token == null) {
        EasyLoading.showError('User session expired. Please login again.');
        return;
      }

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        'oldPassword': currentPasswordController.text.trim(),
        'newPassword': newPasswordController.text.trim(),
      };

      debugPrint('Change password request: $requestBody');

      // Make API call
      final networkCaller = NetworkCaller();
      final url = ApiConstant.baseUrl + ApiConstant.changePassword;
      final response = await networkCaller.postRequest(
        url,
        body: requestBody,
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        // Show success message
        EasyLoading.showSuccess('Password changed successfully!');

        // Clear form and go back after showing success message
        _clearForm();
        await Future.delayed(const Duration(milliseconds: 1500));
        Get.back();
      } else {
        debugPrint('API Error: ${response.errorMessage}');
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to update password. Please try again.',
        );
      }
    } catch (error) {
      debugPrint('Update password error: $error');
      EasyLoading.showError(
        'Network error. Please check your connection and try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// clear all form fields
  void _clearForm() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
