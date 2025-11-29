import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/checkout/models/checkout_model.dart';
import 'package:hamdann71/feature/buyer/checkout/models/checkout_item_model.dart';
import 'package:hamdann71/feature/buyer/payment/views/screens/buyer_payment_screen.dart';
import 'package:logger/logger.dart';

class CheckoutController extends GetxController {
  static CheckoutController get instance => Get.find();
  // Form key for validation
  final formKey = GlobalKey<FormState>();

  // Text controllers for form fields
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final fullNameController = TextEditingController();
  final addressController = TextEditingController();
  final apartmentController = TextEditingController();
  final cityController = TextEditingController();
  final postalCodeController = TextEditingController();

  // Reactive variables
  final selectedCountry = ''.obs;
  final isLoading = false.obs;

  String _orderId = '';
  String get orderId => _orderId;

  @override
  void onInit() {
    super.onInit();
    _loadSavedData();
  }

  // @override
  // void onClose() {
  //   // Dispose controllers
  //   emailController.dispose();
  //   phoneController.dispose();
  //   fullNameController.dispose();
  //   addressController.dispose();
  //   apartmentController.dispose();
  //   cityController.dispose();
  //   postalCodeController.dispose();
  //   super.onClose();
  // }

  /// Load any previously saved checkout data
  void _loadSavedData() {
    // Load from local storage or API
  }

  /// Update selected country
  void updateCountry(String country) {
    selectedCountry.value = country;
  }

  /// Validate form fields
  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  /// Get checkout data from form
  CheckoutModel getCheckoutData() {
    return CheckoutModel(
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      fullName: fullNameController.text.trim(),
      address: addressController.text.trim(),
      apartment: apartmentController.text.trim(),
      city: cityController.text.trim(),
      postalCode: postalCodeController.text.trim(),
      country: selectedCountry.value,
    );
  }

  /// Create order with checkout data
  Future<bool> createOrder({required CheckoutData checkoutData}) async {
    if (!validateForm()) {
      return false;
    }

    try {
      // Check if user is logged in
      if (StorageService.userId == null) {
        AppLoggerHelper.error('Cannot create order: userId is null');
        EasyLoading.showError('Please login to create order');
        return false;
      }

      isLoading.value = true;
      EasyLoading.show(status: 'Creating order...');

      // Get checkout data
      final checkoutFormData = getCheckoutData();

      // Debug logging for checkout items
      AppLoggerHelper.info('Checkout type: ${checkoutData.type}');
      AppLoggerHelper.info(
        'Checkout items received: ${checkoutData.items.length}',
      );
      AppLoggerHelper.info('Total amount: ${checkoutData.totalAmount}');

      for (int i = 0; i < checkoutData.items.length; i++) {
        final item = checkoutData.items[i];
        AppLoggerHelper.info(
          'Item $i: productId="${item.productId}", name="${item.name}", price=${item.price}, quantity=${item.quantity}',
        );
      }

      // Validate checkout items before building API items
      final invalidItems = checkoutData.items
          .where(
            (item) =>
                item.productId.isEmpty || item.price <= 0 || item.quantity <= 0,
          )
          .toList();

      if (invalidItems.isNotEmpty) {
        AppLoggerHelper.error(
          'Invalid checkout items found: ${invalidItems.length}',
        );
        for (final item in invalidItems) {
          AppLoggerHelper.error(
            'Invalid item: productId="${item.productId}", price=${item.price}, quantity=${item.quantity}',
          );
        }
        EasyLoading.showError('Some items are invalid. Please try again.');
        return false;
      }

      // Build items for API using the unified model with properly rounded prices
      final apiItems = checkoutData.items
          .map(
            (item) => {
              'productId': item.productId,
              'price': double.parse(
                item.price.toStringAsFixed(2),
              ), // Fix floating-point precision issues
              'quantity': item.quantity,
              'image': item.image,
            },
          )
          .toList();

      // Build contact info
      final contactInfo = {
        'email': checkoutFormData.email,
        'phone': checkoutFormData.phone,
      };

      // Build shipping address
      final shippingAddress = {
        'fullName': checkoutFormData.fullName,
        'addressLine1': checkoutFormData.address,
        'addressLine2': checkoutFormData.apartment,
        'city': checkoutFormData.city,
        'postalCode': checkoutFormData.postalCode,
        'country': checkoutFormData.country,
      };

      // Build request body
      final requestBody = {
        'userId': StorageService.userId!,
        'items': apiItems,
        'contactInfo': contactInfo,
        'shippingAddress': shippingAddress,
      };

      AppLoggerHelper.info('Creating order with request body: $requestBody');

      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.createOrderUrl,
        body: requestBody,
      );

      AppLoggerHelper.info(
        'Order API Response - StatusCode: ${response.statusCode}',
      );
      AppLoggerHelper.info(
        'Order API Response - IsSuccess: ${response.isSuccess}',
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        AppLoggerHelper.info('Order created successfully');
        EasyLoading.showSuccess('Order created successfully!');

        _orderId = response.responseData['data']['orderId'];
        Logger().w('Order ID: $_orderId');

        // Navigate to order confirmation or success screen
        Get.to(() => BuyerPaymentScreen());

        return true;
      } else {
        AppLoggerHelper.error(
          'Failed to create order - Status: ${response.statusCode}, Error: ${response.errorMessage}',
        );
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to create order',
        );
        return false;
      }
    } catch (error) {
      AppLoggerHelper.error('CreateOrder error', error);
      EasyLoading.showError('Failed to create order');
      return false;
    } finally {
      isLoading.value = false;
      EasyLoading.dismiss();
    }
  }

  /// Back to cart
  void backToCart() {
    Get.back();
  }

  /// Email validator
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Phone validator
  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  /// Required field validator
  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}
