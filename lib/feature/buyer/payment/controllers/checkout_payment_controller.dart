// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:hamdann71/core/models/response_data_model.dart';
// import 'package:hamdann71/core/services/network_caller.dart';
// import 'package:hamdann71/core/services/storage_services.dart';
// import 'package:hamdann71/core/utils/constants/api_constant.dart';
// import 'package:hamdann71/core/utils/logging/logger.dart';
// import 'package:hamdann71/routes/app_routes.dart';

// class CheckoutPaymentController extends GetxController {
//   final TextEditingController cardNumberController = TextEditingController();
//   final TextEditingController expiryMonthController = TextEditingController();
//   final TextEditingController expiryYearController = TextEditingController();
//   final TextEditingController cvvController = TextEditingController();

//   final RxBool isProcessing = false.obs;

//   late final String orderId;
//   late final double amount;

//   final NetworkCaller _networkCaller = NetworkCaller();

//   @override
//   void onInit() {
//     super.onInit();
//     final args = Get.arguments ?? {};
//     orderId = args['orderId']?.toString() ?? '';
//     amount = args['amount'] is num ? (args['amount'] as num).toDouble() : 0.0;
//     AppLoggerHelper.info(
//       'CheckoutPaymentController initialized for orderId: $orderId, amount: $amount',
//     );
//   }

//   @override
//   void onClose() {
//     cardNumberController.dispose();
//     expiryMonthController.dispose();
//     expiryYearController.dispose();
//     cvvController.dispose();
//     super.onClose();
//   }

//   bool _validateInputs() {
//     if (orderId.isEmpty) {
//       EasyLoading.showError('Order ID missing. Please try again.');
//       return false;
//     }

//     final cardNumber = cardNumberController.text.trim();
//     final sanitizedCardNumber = cardNumber.replaceAll(RegExp(r'\s+'), '');
//     final expiryMonth = expiryMonthController.text.trim();
//     final expiryYear = expiryYearController.text.trim();
//     final cvv = cvvController.text.trim();

//     if (cardNumber.isEmpty ||
//         expiryMonth.isEmpty ||
//         expiryYear.isEmpty ||
//         cvv.isEmpty) {
//       EasyLoading.showError('Please fill in all payment fields.');
//       return false;
//     }

//     if (sanitizedCardNumber.length < 12 || sanitizedCardNumber.length > 19) {
//       EasyLoading.showError('Invalid card number.');
//       return false;
//     }

//     final monthValue = int.tryParse(expiryMonth);
//     if (monthValue == null || monthValue < 1 || monthValue > 12) {
//       EasyLoading.showError('Invalid expiry month.');
//       return false;
//     }

//     final yearValue = int.tryParse(expiryYear);
//     if (yearValue == null || yearValue < DateTime.now().year) {
//       EasyLoading.showError('Invalid expiry year.');
//       return false;
//     }

//     if (cvv.length < 3 || cvv.length > 4 || int.tryParse(cvv) == null) {
//       EasyLoading.showError('Invalid CVV.');
//       return false;
//     }

//     return true;
//   }

//   Future<void> submitPayment() async {
//     if (isProcessing.value) return;
//     if (!_validateInputs()) return;

//     final accessToken = StorageService.token;
//     final refreshToken = StorageService.refreshToken;

//     if ((accessToken == null || accessToken.isEmpty) &&
//         (refreshToken == null || refreshToken.isEmpty)) {
//       EasyLoading.showError('Authentication required. Please login again.');
//       return;
//     }

//     final sanitizedCardNumber = cardNumberController.text
//         .trim()
//         .replaceAll(RegExp(r'\s+'), '');

//     final requestBody = {
//       'orderId': orderId,
//       'card': {
//         'number': sanitizedCardNumber,
//         'expiry_month': int.parse(expiryMonthController.text.trim()),
//         'expiry_year': int.parse(expiryYearController.text.trim()),
//         'cvv': cvvController.text.trim(),
//       },
//     };

//     final headers = <String, String>{};
//     if (refreshToken != null && refreshToken.isNotEmpty) {
//       headers['Cookie'] = 'refreshToken=$refreshToken';
//     }

//     isProcessing.value = true;
//     EasyLoading.show(status: 'Processing payment...');

//     try {
//       AppLoggerHelper.info(
//         'Submitting checkout payment for orderId: $orderId with payload: $requestBody',
//       );

//       final ResponseData response = await _networkCaller.postRequest(
//         ApiConstant.paymentCheckoutDirectPaymentUrl,
//         body: requestBody,
//         token: accessToken != null && accessToken.isNotEmpty
//             ? 'Bearer $accessToken'
//             : null,
//         headers: headers.isEmpty ? null : headers,
//       );

//       if (response.isSuccess && response.responseData is Map) {
//         final data = response.responseData as Map;
//         final inner = data['data'];
//         final nested = inner is Map ? inner['data'] : null;
//         final bool success = data['success'] == true &&
//             inner is Map &&
//             inner['success'] == true &&
//             nested != null;

//         if (success) {
//           EasyLoading.dismiss();
//           EasyLoading.showSuccess('Payment successful!');
//           AppLoggerHelper.info(
//             'Checkout payment succeeded: ${response.responseData}',
//           );

//           Get.offAllNamed(AppRoute.getOrderConfirmationScreen());
//           return;
//         }
//       }

//       EasyLoading.dismiss();
//       EasyLoading.showError('Payment failed. Please try again.');
//       AppLoggerHelper.error('Checkout payment failed', response.responseData);
//     } catch (error) {
//       EasyLoading.dismiss();
//       EasyLoading.showError('An error occurred. Please try again.');
//       AppLoggerHelper.error('Checkout payment error: $error', error);
//     } finally {
//       isProcessing.value = false;
//     }
//   }
// }
