import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';

class ContactSupportController extends GetxController {
  /// text editing controllers for form fields
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  /// form key for validation
  final formKey = GlobalKey<FormState>();

  /// loading state
  final RxBool isLoading = false.obs;

  /// validate subject field
  String? validateSubject(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a subject';
    }
    if (value.trim().length < 5) {
      return 'Subject must be at least 5 characters';
    }
    return null;
  }

  /// validate message field
  String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your message';
    }
    if (value.trim().length < 10) {
      return 'Message must be at least 10 characters';
    }
    return null;
  }

  /// submit support request
  Future<void> submitSupportRequest() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      EasyLoading.show(status: 'Submitting request...');

      // Get user ID and token from storage
      final userId = StorageService.userId;
      final token = StorageService.token;

      if (userId == null || token == null) {
        EasyLoading.showError('User session expired. Please login again.');
        return;
      }

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        'userId': userId,
        'supportSubject': subjectController.text.trim(),
        'supportMessage': messageController.text.trim(),
      };

      debugPrint('Support request body: $requestBody');

      // Make API call
      final networkCaller = NetworkCaller();
      final url = ApiConstant.baseUrl + ApiConstant.createSupportTicket;
      final response = await networkCaller.postRequest(
        url,
        body: requestBody,
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        // Extract ticket information from response
        final responseData = response.responseData;
        String ticketId = 'N/A';

        if (responseData is Map &&
            responseData['data'] is Map &&
            responseData['data']['ticketId'] != null) {
          ticketId = responseData['data']['ticketId'].toString();
        }

        // Show success message with ticket ID
        EasyLoading.showSuccess(
          'Support ticket created successfully!\nTicket ID: $ticketId',
        );

        // Clear form and go back after showing success message
        _clearForm();
        await Future.delayed(const Duration(milliseconds: 2000));
        Get.back();
      } else {
        debugPrint('API Error: ${response.errorMessage}');
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to submit support request. Please try again.',
        );
      }
    } catch (error) {
      debugPrint('Submit support request error: $error');
      EasyLoading.showError(
        'Network error. Please check your connection and try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// clear all form fields
  void _clearForm() {
    subjectController.clear();
    messageController.clear();
  }

  @override
  void onClose() {
    subjectController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
