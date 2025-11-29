import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _idKey = 'userId';
  static const String _roleKey = 'role';
  static const String _isPaidPlanKey = 'is_paid_plan';
  static const String _subscriptionPlanKey = 'subscription_plan';
  static const String _subscriptionPlanLabelKey = 'subscription_plan_label';
  static const String _onboardingKey = 'has_seen_onboarding';
  static const Map<String, String> _planCodeToLabel = {
    'basic': 'Basic Plan',
    'professional': 'Professional Plan',
    'premium': 'Premium Plan',
    'free': 'Free Plan',
  };

  static SharedPreferences? _preferences;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // Save authentication data, including optional refresh token and plan status.
  static Future<void> saveToken(
    String token,
    String id,
    String role, {
    String? refreshToken,
    bool? isPaidPlan,
    String? subscriptionPlan,
  }) async {
    await _preferences?.setString(_tokenKey, token);
    await _preferences?.setString(_idKey, id);
    await _preferences?.setString(_roleKey, role);

    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _preferences?.setString(_refreshTokenKey, refreshToken);
    } else {
      await _preferences?.remove(_refreshTokenKey);
    }

    if (isPaidPlan != null) {
      await _preferences?.setBool(_isPaidPlanKey, isPaidPlan);
    }

    if (subscriptionPlan != null && subscriptionPlan.isNotEmpty) {
      await _preferences?.setString(_subscriptionPlanKey, subscriptionPlan);
      await _preferences?.setString(
        _subscriptionPlanLabelKey,
        _formatPlanLabel(subscriptionPlan, isPaidPlan ?? false),
      );
    } else {
      await _preferences?.remove(_subscriptionPlanKey);
      await _preferences?.remove(_subscriptionPlanLabelKey);
    }

    debugPrint('Token saved: $token');
    debugPrint('User ID saved: $id');
    debugPrint('Role saved: $role');
    if (refreshToken != null) {
      debugPrint('Refresh token saved');
    }
    if (isPaidPlan != null) {
      debugPrint('Is Paid Plan saved: $isPaidPlan');
    }
    if (subscriptionPlan != null) {
      debugPrint('Subscription Plan saved: $subscriptionPlan');
    }
  }

  // Getters
  static String? get token => _preferences?.getString(_tokenKey);
  static String? get refreshToken => _preferences?.getString(_refreshTokenKey);
  static String? get userId => _preferences?.getString(_idKey);
  static String? get role => _preferences?.getString(_roleKey);
  static bool get isPaidPlan => _preferences?.getBool(_isPaidPlanKey) ?? false;
  static String? get subscriptionPlan =>
      _preferences?.getString(_subscriptionPlanKey);
  static String? get subscriptionPlanLabel =>
      _preferences?.getString(_subscriptionPlanLabelKey);
  static bool get hasCompletedOnboarding =>
      _preferences?.getBool(_onboardingKey) ?? false;

  static Future<void> updatePlanStatus({
    required bool isPaidPlan,
    String? subscriptionPlan,
  }) async {
    await _preferences?.setBool(_isPaidPlanKey, isPaidPlan);

    if (subscriptionPlan != null && subscriptionPlan.isNotEmpty) {
      await _preferences?.setString(_subscriptionPlanKey, subscriptionPlan);
      await _preferences?.setString(
        _subscriptionPlanLabelKey,
        _formatPlanLabel(subscriptionPlan, isPaidPlan),
      );
    } else {
      await _preferences?.remove(_subscriptionPlanKey);
      await _preferences?.remove(_subscriptionPlanLabelKey);
    }

    debugPrint('Plan status updated: paid=$isPaidPlan, plan=$subscriptionPlan');
  }

  static String getFormattedPlanLabel() {
    final storedLabel = subscriptionPlanLabel;
    if (storedLabel != null && storedLabel.isNotEmpty) {
      return storedLabel;
    }

    final code = subscriptionPlan;
    if (code == null || code.isEmpty) {
      return isPaidPlan ? 'Paid Plan' : 'Free Plan';
    }

    return _formatPlanLabel(code, isPaidPlan);
  }

  static String formatPlanLabel(String plan, {bool? isPaidPlanOverride}) {
    return _formatPlanLabel(plan, isPaidPlanOverride ?? isPaidPlan);
  }

  // Check if token exists
  static bool hasToken() => _preferences?.getString(_tokenKey) != null;

  // Mark onboarding as completed so it won't be shown again
  static Future<void> completeOnboarding() async {
    await _preferences?.setBool(_onboardingKey, true);
  }

  // Logout
  static Future<void> logoutUser() async {
    await _preferences?.remove(_tokenKey);
    await _preferences?.remove(_refreshTokenKey);
    await _preferences?.remove(_idKey);
    await _preferences?.remove(_roleKey);
    await _preferences?.remove(_isPaidPlanKey);
    await _preferences?.remove(_subscriptionPlanKey);
    await _preferences?.remove(_subscriptionPlanLabelKey);
    debugPrint('User logged out');
  }

  static Future<void> removeAccessToken() async {
    await _preferences?.remove(_tokenKey);
    debugPrint('Access Token removed');
  }

  static String _formatPlanLabel(String plan, bool isPaidFlag) {
    final value = plan.trim().toLowerCase();
    if (value.isEmpty) {
      return isPaidFlag ? 'Paid Plan' : 'Free Plan';
    }

    if (_planCodeToLabel.containsKey(value)) {
      return _planCodeToLabel[value]!;
    }

    final words = value.split(RegExp(r'[_\\s-]+')).where((w) => w.isNotEmpty);
    final title = words
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
    if (title.toLowerCase().contains('plan')) {
      return title;
    }
    return '$title Plan';
  }
}
