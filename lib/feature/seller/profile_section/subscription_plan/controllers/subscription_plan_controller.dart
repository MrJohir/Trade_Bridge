import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/user_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/models/pricing_plan_model.dart';
import 'package:hamdann71/feature/seller/pricing_plan/payment_confirm/views/screens/payment_confirm_screen.dart';

class SubscriptionPlanController extends GetxController {
  static SubscriptionPlanController get instance => Get.find();

  /// current subscription plan
  final RxString currentPlan = ''.obs;

  /// Observable list of pricing plans from API
  final RxList<PricingPlanModel> plans = <PricingPlanModel>[].obs;

  /// Observable list of expanded plan cards (monthly + yearly separate)
  final RxList<Map<String, dynamic>> expandedPlans = <Map<String, dynamic>>[].obs;

  /// loading states
  final RxBool isLoading = false.obs;
  final RxBool isFetchingPlan = false.obs;
  final RxBool isFetchingPlans = false.obs;

  final NetworkCaller _networkCaller = NetworkCaller();

  @override
  void onInit() {
    super.onInit();
    _loadStoredPlan();
    _loadCurrentPlan();
    fetchSubscriptionPlans();
  }

  /// Fetch subscription plans from API
  Future<void> fetchSubscriptionPlans() async {
    try {
      isFetchingPlans.value = true;
      
      final response = await _networkCaller.getRequest(
        ApiConstant.subscriptionPlansUrl,
      );

      if (response.isSuccess && response.responseData != null) {
        final data = response.responseData as Map<String, dynamic>;
        
        if (data['success'] == true && data['data'] is List) {
          final plansList = data['data'] as List<dynamic>;
          final planModels = plansList
              .map((planJson) => PricingPlanModel.fromJson(planJson))
              .toList();
      
          
          plans.assignAll(planModels);
          
          // Create expanded plans with both monthly and yearly versions
          _createExpandedPlans(planModels);
          
          AppLoggerHelper.info('Successfully fetched ${planModels.length} subscription plans, created ${expandedPlans.length} expanded plan cards');
        } else {
          AppLoggerHelper.warning('Invalid subscription plans response format');
        }
      } else {
        AppLoggerHelper.error('Failed to fetch subscription plans: ${response.errorMessage}');
      }
    } catch (error) {
      AppLoggerHelper.error('Error fetching subscription plans: $error', error);
    } finally {
      isFetchingPlans.value = false;
    }
  }

  /// Create expanded plan entries with both monthly and yearly versions
  void _createExpandedPlans(List<PricingPlanModel> planModels) {
    final expanded = <Map<String, dynamic>>[];
    
    for (final plan in planModels) {
      // Add monthly version
      expanded.add({
        'id': '${plan.id}_monthly',
        'originalPlan': plan,
        'title': plan.title, // Clean title without suffix
        'displayTitle': plan.title, // Clean title for matching
        'price': plan.formattedMonthlyPrice,
        'duration': '/monthly',
        'features': plan.featuresMonthly,
        'planCode': plan.getPlanCode(false),
        'isYearly': false,
      });
      
      // Add yearly version
      expanded.add({
        'id': '${plan.id}_yearly',
        'originalPlan': plan,
        'title': plan.title, // Clean title without suffix  
        'displayTitle': plan.title, // Clean title for matching
        'price': plan.formattedYearlyPrice,
        'duration': '/yearly',
        'features': plan.featuresYearly,
        'planCode': plan.getPlanCode(true),
        'isYearly': true,
      });
    }
    
    expandedPlans.assignAll(expanded);
    AppLoggerHelper.info('Created ${expanded.length} expanded plan cards from ${planModels.length} plans');
  }

  /// Toggle between monthly and yearly subscription (deprecated - no longer used)
  void toggleSubscriptionType() {
    // Method kept for compatibility but no longer functional
    AppLoggerHelper.info('🔄 Toggle subscription type called but functionality removed');
  }

  /// check if plan is current plan considering both title and subscription type
  bool isCurrentPlan(String planTitle) {
    if (currentPlan.value.isEmpty) return false;
    
    // Simple title match
    return currentPlan.value.toLowerCase() == planTitle.toLowerCase();
  }

  /// check if expanded plan is current plan considering subscription type
  bool isCurrentExpandedPlan(Map<String, dynamic> expandedPlan) {
    if (currentPlan.value.isEmpty) return false;
    
    final planTitle = expandedPlan['displayTitle'] as String;
    final isYearly = expandedPlan['isYearly'] as bool;
    
    // Check if titles match
    if (currentPlan.value.toLowerCase() != planTitle.toLowerCase()) {
      return false;
    }
    
    // Check if subscription type matches the current stored plan
    final storedPlan = StorageService.subscriptionPlan?.toLowerCase() ?? '';
    
    AppLoggerHelper.debug('🔍 Current Plan Check: '
                        'planTitle="$planTitle", isYearly=$isYearly, '
                        'currentPlan="${currentPlan.value}", storedPlan="$storedPlan"');
    
    if (storedPlan.isNotEmpty) {
      final isCurrentlyYearly = storedPlan.contains('yearly') || 
                                storedPlan.contains('year') ||
                                storedPlan.endsWith('yearly');
      
      final matches = isCurrentlyYearly == isYearly;
      
      AppLoggerHelper.debug('🔍 Subscription Type Match: '
                          'isCurrentlyYearly=$isCurrentlyYearly, '
                          'isYearly=$isYearly, matches=$matches');
      
      // Only show as current if both title and subscription type match
      return matches;
    }
    
    // Fallback: if we can't determine subscription type, assume monthly
    AppLoggerHelper.debug('🔍 Fallback to monthly check: ${!isYearly}');
    return !isYearly;
  }

  /// get button text for expanded plan
  String getButtonTextForExpandedPlan(Map<String, dynamic> expandedPlan) {
    if (isCurrentExpandedPlan(expandedPlan)) {
      return 'Current Plan';
    }

    // Find current plan considering subscription type
    final currentExpandedIndex = expandedPlans.indexWhere((plan) => isCurrentExpandedPlan(plan));
    final planExpandedIndex = expandedPlans.indexWhere((plan) => plan['id'] == expandedPlan['id']);

    if (planExpandedIndex == -1) {
      return 'Select';
    }

    if (currentExpandedIndex == -1) {
      return planExpandedIndex <= 1 ? 'Select' : 'Upgrade'; // First 2 are basic plans
    }

    if (planExpandedIndex < currentExpandedIndex) {
      return 'Downgrade';
    } else {
      return 'Upgrade';
    }
  }

  /// get button text for plan
  String getButtonText(String planTitle) {
    if (isCurrentPlan(planTitle)) {
      return 'Current Plan';
    }

    // Find current plan considering subscription type
    final currentIndex = plans.indexWhere((plan) {
      return plan.title.toLowerCase() == currentPlan.value.toLowerCase();
    });
    
    final planIndex = plans.indexWhere(
      (plan) => plan.title.toLowerCase() == planTitle.toLowerCase(),
    );

    if (planIndex == -1) {
      return 'Select';
    }

    // if (currentIndex == -1) {
    //   return planIndex == 0 ? 'Select' : 'Upgrade';
    // }

    if (planIndex < currentIndex) {
      return 'Downgrade';
    } else {
      return 'Upgrade';
    }
  }

  /// handle expanded plan selection
  void selectExpandedPlan(Map<String, dynamic> expandedPlan) {
    if (isCurrentExpandedPlan(expandedPlan)) {
      // show current plan dialog
      _showCurrentPlanDialog();
      return;
    }

    final originalPlan = expandedPlan['originalPlan'] as PricingPlanModel;
    final isYearly = expandedPlan['isYearly'] as bool;

    // Navigate to payment confirmation screen with subscription type
    Get.to(() => PaymentConfirmScreen(
      plan: originalPlan,
      isYearly: isYearly,
    ));
  }

  /// handle plan selection
  void selectPlan(String planTitle) {
    if (isCurrentPlan(planTitle)) {
      // show current plan dialog
      _showCurrentPlanDialog();
      return;
    }

    final selectedPlan = _findPlan(planTitle);
    if (selectedPlan == null) {
      EasyLoading.showError('Unable to identify the selected plan');
      return;
    }

    // Navigate to payment confirmation screen (default to monthly for now)
    Get.to(() => PaymentConfirmScreen(
      plan: selectedPlan,
      isYearly: false, // Default to monthly since no toggle
    ));
  }

  /// show current plan dialog
  void _showCurrentPlanDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Current Plan'),
        content: Text('You are already subscribed to ${currentPlan.value}'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _loadCurrentPlan() async {
    try {
      isFetchingPlan.value = true;
      final token = StorageService.token;
      if (token == null) {
        return;
      }

      final url = ApiConstant.baseUrl + ApiConstant.myProfile;
      final response = await _networkCaller.getRequest(
        url,
        token: 'Bearer $token',
      );

      if (response.isSuccess &&
          response.responseData is Map &&
          response.responseData['data'] != null) {
        final userJson = response.responseData['data'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userJson);
        currentPlan.value = _normalizePlanName(
          user.subscriptionPlan,
          isPaidPlan: user.isPaidPlan,
        );
        await StorageService.updatePlanStatus(
          isPaidPlan: user.isPaidPlan,
          subscriptionPlan: user.subscriptionPlan,
        );
      }
    } catch (error) {
      debugPrint('Failed to load current plan: $error');
    } finally {
      isFetchingPlan.value = false;
    }
  }

  String _normalizePlanName(String planKey, {bool? isPaidPlan}) {
    final value = planKey.trim();
    if (value.isEmpty) {
      final paidFlag = isPaidPlan ?? StorageService.isPaidPlan;
      return paidFlag ? 'Paid Plan' : 'Free Plan';
    }

    final plan = _findPlan(value);
    if (plan != null) {
      return plan.title;
    }

    if (value.toLowerCase() == 'free') {
      return 'Free Plan';
    }

    return StorageService.formatPlanLabel(
      value,
      isPaidPlanOverride: isPaidPlan,
    );
  }

  PricingPlanModel? _findPlan(String planTitleOrCode) {
    final lower = planTitleOrCode.toLowerCase();
    for (final plan in plans) {
      if (plan.title.toLowerCase() == lower ||
          plan.getPlanCode(false).toLowerCase() == lower ||
          plan.getPlanCode(true).toLowerCase() == lower) {
        return plan;
      }
    }
    return null;
  }

  void _loadStoredPlan() {
    currentPlan.value = StorageService.getFormattedPlanLabel();
  }

  /// Format plan code to readable text
  /// Examples: "starter" -> "Starter Monthly", "starterYearly" -> "Starter Yearly"
  static String formatPlanName(String planCode) {
    if (planCode.isEmpty) return 'Unknown Plan';

    final code = planCode.trim();
    
    // Check if it's a yearly plan
    final isYearly = code.toLowerCase().contains('yearly');
    
    // Remove 'Yearly' suffix if present
    String baseName = code.replaceAll(RegExp(r'Yearly$', caseSensitive: false), '');
    
    // Capitalize first letter
    if (baseName.isNotEmpty) {
      baseName = baseName[0].toUpperCase() + baseName.substring(1);
    }
    
    // Add subscription type
    final suffix = isYearly ? ' Yearly' : ' Monthly';
    
    return '$baseName$suffix';
  }

  /// Refresh both current plan and available plans
  Future<void> refreshData() async {
    await Future.wait([
      _loadCurrentPlan(),
      fetchSubscriptionPlans(),
    ]);
  }
}
