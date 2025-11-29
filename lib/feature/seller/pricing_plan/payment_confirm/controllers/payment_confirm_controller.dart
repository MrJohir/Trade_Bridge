import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/models/pricing_plan_model.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PaymentConfirmController extends GetxController {
  PaymentConfirmController(this.plan, {this.isYearly = false});

  final PricingPlanModel plan;
  final bool isYearly;
  
  static PaymentConfirmController get instance => Get.find();

  final NetworkCaller _networkCaller = NetworkCaller();
  final RxBool isProcessing = false.obs;
  final RxString checkoutUrl = ''.obs;

  /// Initiate Stripe subscription checkout and get payment URL
  Future<String?> initiateStripeSubscription() async {
    final userId = StorageService.userId;
    final token = StorageService.token;

    if (userId == null || userId.isEmpty) {
      AppLoggerHelper.error('No user ID found');
      EasyLoading.showError('Please login again to continue');
      return null;
    }

    if (token == null || token.isEmpty) {
      AppLoggerHelper.error('No authentication token found');
      EasyLoading.showError('Authentication required. Please login again.');
      return null;
    }

    if (isProcessing.value) return null;

    try {
      isProcessing.value = true;
      EasyLoading.show(status: 'Preparing payment...');

      final planCode = plan.getPlanCode(isYearly);
      AppLoggerHelper.info(
        'Initiating Stripe subscription - Plan: ${plan.title}, isYearly: $isYearly, planCode: $planCode',
      );

      // Prepare request body
      final body = {
        'userId': userId,
        'plan': planCode,
      };

      // Make API call
      final ResponseData response = await _networkCaller.postRequest(
        ApiConstant.sellerSubscriptionCreateUrl,
        token: 'Bearer $token',
        body: body,
      );

      if (response.isSuccess && response.responseData['success'] == true) {
        // Extract sessionUrl from nested url object
        final urlData = response.responseData['url'];
        String? sessionUrl;

        if (urlData is Map) {
          sessionUrl = urlData['sessionUrl'] as String?;
        } else if (urlData is String) {
          sessionUrl = urlData;
        }

        if (sessionUrl != null && sessionUrl.isNotEmpty) {
          AppLoggerHelper.info('Stripe subscription URL received: $sessionUrl');
          checkoutUrl.value = sessionUrl;
          EasyLoading.dismiss();
          return sessionUrl;
        } else {
          AppLoggerHelper.error('No sessionUrl in Stripe subscription response');
          EasyLoading.showError('Payment URL not found. Please try again.');
          return null;
        }
      } else {
        AppLoggerHelper.error(
          'Stripe subscription checkout failed: ${response.errorMessage}',
        );
        EasyLoading.showError(
          response.errorMessage.isEmpty
              ? 'Payment failed. Please try again.'
              : response.errorMessage,
        );
        return null;
      }
    } catch (error) {
      AppLoggerHelper.error('Error initiating Stripe subscription: $error');
      EasyLoading.showError('Payment failed. Please try again.');
      return null;
    } finally {
      isProcessing.value = false;
      EasyLoading.dismiss();
    }
  }
}
