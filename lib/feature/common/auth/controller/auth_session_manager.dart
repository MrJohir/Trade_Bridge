import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/fcm_service.dart';
import 'package:hamdann71/core/services/local_notification_service.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/bottom_nav_bar/views/screens/bottom_nav_bar_screen.dart';
import 'package:hamdann71/feature/seller/bottom_navbar/view/screen/seller_bottom_navbar.dart';
import 'package:hamdann71/feature/seller/pricing_plan/choose_plan/views/screens/choose_plan_screen.dart';

/// Handles shared post-authentication logic such as storing tokens,
/// navigating to the correct dashboard, and syncing the FCM token.
class AuthSessionManager {
  AuthSessionManager._();

  static final FcmService _fcmService = FcmService.instance;

  /// Processes the backend auth payload and updates local state, navigation,
  /// and FCM registration.
  static Future<void> handleSuccessfulAuth(Map<String, dynamic> data) async {
    final String role = (data['role'] ?? data['user']?['role'] ?? '')
        .toString();
    final String normalizedRole = role;
    final bool isPaidPlan = _parseBool(data['isPaidPlan']);
    final dynamic rawSubscription = data['subscribtionPlan'];
    final String? subscriptionPlan = rawSubscription == null
        ? null
        : rawSubscription.toString().trim().isEmpty
        ? null
        : rawSubscription.toString();
    final String accessToken = data['accessToken']?.toString() ?? '';
    final String refreshToken =
        data['refresh_token']?.toString() ??
        data['refreshToken']?.toString() ??
        '';
    final String userId =
        data['userId']?.toString() ?? data['user']?['userId']?.toString() ?? '';

    await StorageService.saveToken(
      accessToken,
      userId,
      role,
      refreshToken: refreshToken,
      isPaidPlan: normalizedRole == 'Seller' ? isPaidPlan : null,
      subscriptionPlan: subscriptionPlan,
    );

    if (normalizedRole == 'Buyer') {
      Get.offAll(() => BottomNavbarScreen());
    } else if (normalizedRole == 'Seller') {
      if (!isPaidPlan) {
        Get.offAll(() => const ChoosePlanScreen());
      } else {
        Get.offAll(() => SellerBottomNavbar());
      }
    } else {
      Get.snackbar(
        'Login Failed',
        'Unknown role',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }

    AppLoggerHelper.info('Auth session initialized successfully');

    // Initialize notification services after successful login
    await initializeNotificationServices();

    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      AppLoggerHelper.info(
        'Skipping FCM token sync because no access token is stored',
      );
      return;
    }

    final fcmToken = await _fcmService.getFcmToken();
    if (fcmToken == null) {
      AppLoggerHelper.warning('Failed to obtain FCM token after login');
      return;
    }

    AppLoggerHelper.info('Sending FCM token to backend after login');
    final bool success = await _fcmService.sendFcmToken();
    if (success) {
      AppLoggerHelper.info('FCM token synced successfully');
    } else {
      AppLoggerHelper.warning('Failed to sync FCM token');
    }
  }

  /// Initialize notification services after login
  /// This will show the permission popup to the user
  static Future<void> initializeNotificationServices() async {
    try {
      AppLoggerHelper.info('🔔 Initializing notification services after login...');

      // Initialize Local Notification Service
      AppLoggerHelper.debug('Initializing Local Notification Service');
      final bool notificationInitialized = await LocalNotificationService.instance.init();
      
      if (notificationInitialized) {
        AppLoggerHelper.debug('✅ Local Notification Service initialized');

        // Check if notifications are allowed
        final bool notificationsAllowed = await LocalNotificationService.instance
            .areNotificationsEnabled();
        AppLoggerHelper.debug('Notifications allowed: $notificationsAllowed');
      } else {
        AppLoggerHelper.error('❌ Failed to initialize Local Notification Service');
      }

      // Initialize FCM Service
      AppLoggerHelper.debug('Initializing FCM Service');
      await _fcmService.init();
      AppLoggerHelper.debug('✅ FCM Service initialized');

      AppLoggerHelper.info('✅ Notification services initialized successfully');
    } catch (e) {
      AppLoggerHelper.error('❌ Error initializing notification services: $e', e);
    }
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) {
      final String lower = value.toLowerCase();
      if (lower == 'true') return true;
      if (lower == 'false') return false;
      if (lower == '1') return true;
      if (lower == '0') return false;
    }
    if (value is num) return value != 0;
    return false;
  }
}
