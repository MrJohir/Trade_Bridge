import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/routes/app_routes.dart';
import '../../payment_confirm/views/screens/payment_confirm_screen.dart';
import '../models/pricing_plan_model.dart';

class ChoosePlanController extends GetxController {
  static ChoosePlanController get instance => Get.find();

  /// Observable list of pricing plans from API
  final RxList<PricingPlanModel> pricingPlans = <PricingPlanModel>[].obs;
  
  /// Loading state
  final RxBool isLoading = false.obs;

  /// Selected subscription type (true for yearly, false for monthly)
  final RxBool isYearlySelected = false.obs;

  final NetworkCaller _networkCaller = NetworkCaller();

  @override
  void onInit() {
    super.onInit();
    fetchSubscriptionPlans();
  }

  /// Fetch subscription plans from API
  Future<void> fetchSubscriptionPlans() async {
    try {
      isLoading.value = true;
      
      final response = await _networkCaller.getRequest(
        ApiConstant.subscriptionPlansUrl,
      );

      if (response.isSuccess && response.responseData != null) {
        final data = response.responseData as Map<String, dynamic>;
        
        if (data['success'] == true && data['data'] is List) {
          final plansList = data['data'] as List<dynamic>;
          final plans = plansList
              .map((planJson) => PricingPlanModel.fromJson(planJson))
              .toList();
          
          pricingPlans.assignAll(plans);
          AppLoggerHelper.info('Successfully fetched ${plans.length} subscription plans');
        } else {
          EasyLoading.showError('Failed to load subscription plans');
          AppLoggerHelper.warning('Invalid subscription plans response format');
        }
      } else {
        EasyLoading.showError('Failed to load subscription plans');
        AppLoggerHelper.error('Failed to fetch subscription plans: ${response.errorMessage}');
      }
    } catch (error) {
      EasyLoading.showError('Failed to load subscription plans');
      AppLoggerHelper.error('Error fetching subscription plans: $error', error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle between monthly and yearly subscription
  void toggleSubscriptionType() {
    isYearlySelected.value = !isYearlySelected.value;
  }

  /// Get formatted plan data for UI display
  Map<String, dynamic> getFormattedPlanData(PricingPlanModel plan) {
    return {
      'title': plan.title,
      'description': 'Perfect for growing businesses',
      'price': plan.getFormattedPriceForType(isYearlySelected.value),
      'duration': plan.getDurationForType(isYearlySelected.value),
      'features': plan.getFeaturesForType(isYearlySelected.value),
      'planCode': plan.getPlanCode(isYearlySelected.value),
    };
  }

  /// Handle plan selection
  void selectPlan(int planIndex) {
    if (planIndex >= 0 && planIndex < pricingPlans.length) {
      final selectedPlan = pricingPlans[planIndex];
      debugPrint('Selected plan: ${selectedPlan.title} (${isYearlySelected.value ? 'Yearly' : 'Monthly'})');
      
      // Navigate to payment confirmation with the selected plan and subscription type
      Get.to(() => PaymentConfirmScreen(
        plan: selectedPlan,
        isYearly: isYearlySelected.value,
      ));
    } else {
      EasyLoading.showError('Invalid plan selection');
    }
  }

  /// Skip plan selection
  Future<void> skipPlanSelection() async {
    debugPrint('Skipped plan selection');
    await StorageService.logoutUser();
    Get.toNamed(AppRoute.getLoginScreen());
  }

  /// Refresh subscription plans
  Future<void> refreshPlans() async {
    await fetchSubscriptionPlans();
  }
}
