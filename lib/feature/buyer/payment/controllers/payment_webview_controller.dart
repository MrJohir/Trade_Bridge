import 'package:get/get.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/views/screens/bottom_nav_bar_screen.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/routes/app_routes.dart';

/// Simplified controller for managing payment webview functionality
/// Now mainly handles payment status detection since WebView management
/// is handled by RobustWebViewWidget
class PaymentWebviewController extends GetxController {
  static PaymentWebviewController get instance => Get.find();

  final RxBool isLoadingCheckout = false.obs;
  final RxString checkoutUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    AppLoggerHelper.info('PaymentWebviewController initialized');
  }

  /// Initiate Stripe checkout and get payment URL
  Future<String?> initiateStripeCheckout(String orderId) async {
    try {
      isLoadingCheckout.value = true;
      EasyLoading.show(status: 'Preparing payment...');

      AppLoggerHelper.info('Initiating Stripe checkout for orderId: $orderId');

      // Get token from storage
      final token = StorageService.token;
      if (token == null || token.isEmpty) {
        AppLoggerHelper.error('No authentication token found');
        EasyLoading.showError('Authentication required. Please login again.');
        return null;
      }

      // Prepare request body
      final body = {'orderId': orderId};

      // Make API call
      final ResponseData response = await NetworkCaller().postRequest(
        ApiConstant.paymentCheckoutStripeUrl,
        token: 'Bearer $token',
        body: body,
      );

      if (response.isSuccess && response.responseData['success'] == true) {
        final String url = response.responseData['url'] ?? '';

        if (url.isNotEmpty) {
          AppLoggerHelper.info('Stripe checkout URL received: $url');
          checkoutUrl.value = url;
          EasyLoading.dismiss();
          return url;
        } else {
          AppLoggerHelper.error('No URL in Stripe checkout response');
          EasyLoading.showError('Payment URL not found. Please try again.');
          return null;
        }
      } else {
        AppLoggerHelper.error(
          'Stripe checkout failed: ${response.errorMessage}',
        );
        EasyLoading.showError(
          response.errorMessage.isEmpty
              ? 'Payment failed. Please try again.'
              : response.errorMessage,
        );
        return null;
      }
    } catch (error) {
      AppLoggerHelper.error('Error initiating Stripe checkout: $error');
      EasyLoading.showError('Payment failed. Please try again.');
      return null;
    } finally {
      isLoadingCheckout.value = false;
      EasyLoading.dismiss();
    }
  }

  /// Check payment status based on URL changes
  void checkPaymentStatus(String url) {
    AppLoggerHelper.info('Checking payment status for URL: $url');

    // Common Stripe success/failure patterns
    if (url.contains('success') ||
        url.contains('payment_intent_client_secret') ||
        url.contains('payment_intent') && url.contains('succeeded')) {
      AppLoggerHelper.info('Payment appears to be successful');
      _handlePaymentSuccess();
    } else if (url.contains('cancel') ||
        url.contains('cancelled') ||
        url.contains('failed') ||
        url.contains('error')) {
      AppLoggerHelper.warning('Payment appears to be cancelled or failed');
      _handlePaymentFailure();
    }
  }

  /// Handle successful payment
  void _handlePaymentSuccess() {
    AppLoggerHelper.info('Payment completed successfully');
    EasyLoading.showSuccess('Payment completed successfully!');

    // Get user role to determine navigation destination
    final role = StorageService.role;

    // Navigate based on user role
    try {
      if (role == 'Seller') {
        // Navigate to seller bottom navbar
        Get.offAllNamed(AppRoute.sellerbottomNavbar);
      } else {
        // Navigate to buyer bottom navbar
        Get.offAll(() => BottomNavbarScreen());
      }
    } catch (e) {
      AppLoggerHelper.error('Navigation after payment failed: $e', e);
      // Fallback: pop back if navigation fails for any reason
      Get.back();
    }
  }

  /// Handle payment failure
  void _handlePaymentFailure() {
    AppLoggerHelper.warning('Payment was cancelled or failed');
    EasyLoading.showError('Payment was cancelled or failed');

    // Navigate back to payment screen
    Get.back();
  }

  @override
  void onClose() {
    AppLoggerHelper.info('PaymentWebviewController disposed');
    super.onClose();
  }
}
