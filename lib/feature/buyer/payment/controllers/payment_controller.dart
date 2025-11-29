import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/buyer/checkout/controllers/checkout_controller.dart';
import 'package:hamdann71/feature/buyer/payment/models/payment_method_model.dart';
import 'package:hamdann71/feature/buyer/payment/models/order_summary_model.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// Payment screen controller for managing payment state and business logic
class PaymentController extends GetxController {
  static PaymentController get instance => Get.find();

  // Order summary data
  final RxList<OrderSummaryItem> orderSummaryItems = <OrderSummaryItem>[].obs;

  // Payment methods
  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxString selectedPaymentMethod = ''.obs;

  final RxBool _isLoading = false.obs;
  RxBool get isLoading => _isLoading;

  // Payment details - make them reactive
  final RxDouble _subTotal = 0.0.obs;
  double get subTotal => _subTotal.value;

  final RxDouble _shippingCost = 0.0.obs;
  double get shippingCost => _shippingCost.value;

  final RxDouble _tax = 0.0.obs;
  double get tax => _tax.value;

  final RxDouble _totalAmount = 0.0.obs;
  RxDouble get totalAmountRx => _totalAmount;

  final RxInt _itemsCount = 0.obs;
  int get itemsCount => _itemsCount.value;

  final RxString _paymentMethod = ''.obs;
  String get paymentMethod => _paymentMethod.value;

  // Terms and conditions
  final RxBool isTermsAccepted = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize payment methods
    _initializePaymentMethods();

    // Fetch order details
    final orderId = CheckoutController.instance.orderId;
    AppLoggerHelper.info('PaymentController onInit - orderId: $orderId');

    if (orderId.isNotEmpty) {
      fetchOrderDetails(orderId);
    } else {
      AppLoggerHelper.error('PaymentController: No order ID found');
      EasyLoading.showError('Order ID not found. Please try again.');
    }
  }

  /// Initialize payment methods
  void _initializePaymentMethods() {
    paymentMethods.value = [
      PaymentMethodModel(
        id: 'stripe',
        name: 'Stripe',
        icon: 'assets/images/stripe.png',
        isSelected: true,
      ),
    ];
    selectedPaymentMethod.value = 'stripe';
  }

  Future<void> fetchOrderDetails(String orderId) async {
    try {
      _isLoading.value = true;
      AppLoggerHelper.info('Fetching order details for orderId: $orderId');

      final token = StorageService.token;
      if (token == null || token.isEmpty) {
        AppLoggerHelper.error(
          'No authentication token found for order details',
        );
        EasyLoading.showError('Authentication required. Please login again.');
        return;
      }

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.orderDetailsUrl(orderId),
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        final data = response.responseData['data'];
        AppLoggerHelper.info('Raw order data: $data');

        if (data['items'] is List) {
          _itemsCount.value = data['items'].length;
        }

        // Round all monetary values to avoid floating-point precision issues
        _subTotal.value = double.parse(
          (data['subtotal'] as num).toStringAsFixed(2),
        );
        _shippingCost.value = double.parse(
          (data['shippingCost'] as num).toStringAsFixed(2),
        );
        _tax.value = double.parse((data['tax'] as num).toStringAsFixed(2));
        _totalAmount.value = double.parse(
          (data['totalAmount'] as num).toStringAsFixed(2),
        );
        _paymentMethod.value =
            data['paymentMethod'] ?? 'No payment method found';

        // Update order summary items with fetched data
        _updateOrderSummaryItems();

        AppLoggerHelper.info(
          'Order details fetched successfully: ${_totalAmount.value} AED',
        );
      } else {
        AppLoggerHelper.error(
          'Failed to fetch order details - API returned error',
        );
        EasyLoading.showError('Failed to load order details');
      }
    } catch (error) {
      AppLoggerHelper.error('Error fetching order details: $error');
      EasyLoading.showError('Error loading order details');
    } finally {
      // Add a small delay to show shimmer effect even for fast API calls
      await Future.delayed(const Duration(milliseconds: 500));
      _isLoading.value = false;
    }
  }

  Future<void> checkoutPayment() async {
    try {
      if (selectedPaymentMethod.value.isEmpty) {
        EasyLoading.showError('Please select a payment method');
        return;
      }

      EasyLoading.show(status: 'Processing payment...');
      AppLoggerHelper.info(
        'Initiating payment of ${_totalAmount.value.toStringAsFixed(2)} AED via ${selectedPaymentMethod.value}',
      );

      final orderId = CheckoutController.instance.orderId;
      final token = StorageService.token;

      AppLoggerHelper.warning('Payment checkout - orderId: $orderId');
      AppLoggerHelper.info(
        'Payment checkout - token available: ${token != null && token.isNotEmpty}',
      );

      if (token == null || token.isEmpty) {
        AppLoggerHelper.error('No authentication token found');
        EasyLoading.showError('Authentication required. Please login again.');
        return;
      }

      final body = {'orderId': orderId};

      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.paymentCheckoutStripeUrl,
        token: 'Bearer $token',
        body: body,
      );

      AppLoggerHelper.info('Payment response received: ${response.responseData}');
      AppLoggerHelper.info('Response success: ${response.isSuccess}');

      if (response.isSuccess && 
          response.responseData != null &&
          response.responseData['success'] == true) {
        EasyLoading.dismiss();

        final responseData = response.responseData!;
        
        AppLoggerHelper.info('Response data structure: $responseData');
        
        // Extract checkout URL from nested structure
        String checkoutUrl = '';
        
        // Check if url is a Map with sessionUrl
        if (responseData['url'] is Map) {
          final urlMap = responseData['url'] as Map<String, dynamic>;
          checkoutUrl = urlMap['sessionUrl']?.toString() ?? '';
          AppLoggerHelper.info('Extracted sessionUrl: $checkoutUrl');
          AppLoggerHelper.info('Session ID: ${urlMap['sessionId']}');
        } 
        // Check if url is a direct string
        else if (responseData['url'] is String) {
          checkoutUrl = responseData['url'] as String;
          AppLoggerHelper.info('Direct URL: $checkoutUrl');
        }
        // Check if it's nested in data object
        else if (responseData['data'] != null) {
          final dataMap = responseData['data'] as Map<String, dynamic>;
          if (dataMap['url'] is Map) {
            final urlMap = dataMap['url'] as Map<String, dynamic>;
            checkoutUrl = urlMap['sessionUrl']?.toString() ?? '';
          } else if (dataMap['url'] is String) {
            checkoutUrl = dataMap['url'] as String;
          }
        }

        if (checkoutUrl.isNotEmpty) {
          AppLoggerHelper.info('Navigating to payment webview with URL');
          // Navigate to webview with the checkout URL
          Get.toNamed(
            '/payment-webview',
            arguments: {'checkoutUrl': checkoutUrl},
          );
        } else {
          AppLoggerHelper.error('No checkout URL in response');
          EasyLoading.showError('Payment URL not found. Please try again.');
        }
      } else {
        final errorMessage = response.responseData?['message'] ?? 
                            'Payment checkout failed';
        AppLoggerHelper.error('Payment checkout failed: $errorMessage');
        EasyLoading.showError(errorMessage);
      }
    } catch (error) {
      AppLoggerHelper.error('Error during payment processing: $error');
      EasyLoading.showError('Payment failed. Please try again.');
    } finally {
      EasyLoading.dismiss();
    }
  }

  /// Update order summary items with current values
  void _updateOrderSummaryItems() {
    orderSummaryItems.value = [
      OrderSummaryItem(
        label: '${_itemsCount.value} Items',
        amount: _subTotal.value,
      ),
      OrderSummaryItem(
        label: 'Shipping (standard)',
        amount: _shippingCost.value,
      ),
      OrderSummaryItem(label: 'TAX', amount: _tax.value),
    ];

    AppLoggerHelper.info('Order summary items updated:');
    AppLoggerHelper.info(
      '- ${_itemsCount.value} Items: ${_subTotal.value} AED',
    );
    AppLoggerHelper.info('- Shipping: ${_shippingCost.value} AED');
    AppLoggerHelper.info('- TAX: ${_tax.value} AED');
    AppLoggerHelper.info('- Total: ${_totalAmount.value} AED');
  }

  /// Select payment method
  void selectPaymentMethod(String methodId) {
    selectedPaymentMethod.value = methodId;

    // Update payment methods selection state
    for (var method in paymentMethods) {
      method.isSelected = method.id == methodId;
    }
    paymentMethods.refresh();
  }

  /// Toggle terms and conditions acceptance
  void toggleTermsAcceptance(bool? value) {
    isTermsAccepted.value = value ?? false;
  }

  /// Process payment
  Future<void> processPayment() async {
    if (!isTermsAccepted.value) {
      EasyLoading.showError(
        'Please accept the Terms and Conditions to continue.',
      );
      AppLoggerHelper.warning('Payment attempted without accepting terms');
      return;
    }

    final orderId = CheckoutController.instance.orderId;
    if (orderId.isEmpty) {
      EasyLoading.showError('Order ID not found. Please try again.');
      return;
    }

    if (selectedPaymentMethod.value == 'stripe') {
      // Use Stripe payment flow
      await checkoutPayment();
      return;
    }

    // Fallback
    EasyLoading.showError('Invalid payment method selected.');
  }

  /// Navigate back to shipping
  void backToShipping() {
    Get.back();
  }

  /// Refresh payment data
  Future<void> refreshPaymentData() async {
    final orderId = CheckoutController.instance.orderId;
    if (orderId.isNotEmpty) {
      await fetchOrderDetails(orderId);
    }
  }
}
