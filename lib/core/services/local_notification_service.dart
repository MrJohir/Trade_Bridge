// ignore_for_file: constant_pattern_never_matches_value_type

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/routes/app_routes.dart';

/// Local notification service using awesome_notifications plugin
/// Handles foreground notification display and user interactions
class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  static LocalNotificationService get instance => _instance;
  
  // Track if service has been initialized
  bool _isInitialized = false;

  /// Ensure IDs are within 32-bit signed integer range required by Android
  static int _toSafeId(int value) {
    // Keep only the lower 31 bits to ensure positive 32-bit signed integer
    final int safe = value & 0x7fffffff;
    // Avoid zero id which can sometimes be treated as invalid
    return safe == 0 ? 1 : safe;
  }

  /// Initialize the local notification service
  Future<bool> init() async {
    try {
      // Prevent multiple initializations
      if (_isInitialized) {
        AppLoggerHelper.info('⚠️ LocalNotificationService already initialized, skipping...');
        return true;
      }

      AppLoggerHelper.info('🔔 Initializing LocalNotificationService...');

      // Initialize awesome notifications
      final bool isInitialized = await AwesomeNotifications().initialize(
        'resource://drawable/ic_notification', // Use notification icon
        [
          NotificationChannel(
            channelKey: 'high_importance_channel',
            channelName: 'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications',
            defaultColor: const Color(0xFF9D50DD),
            ledColor: Colors.white,
            importance: NotificationImportance.High,
            channelShowBadge: true,
            playSound: true,
            enableVibration: true,
            enableLights: true,
          ),
          NotificationChannel(
            channelKey: 'basic_channel',
            channelName: 'Basic Notifications',
            channelDescription: 'This channel is used for basic notifications',
            defaultColor: const Color(0xFF9D50DD),
            ledColor: Colors.white,
            importance: NotificationImportance.Default,
            channelShowBadge: true,
            playSound: true,
            enableVibration: true,
          ),
        ],
      );

      if (isInitialized) {
        AppLoggerHelper.info('✅ AwesomeNotifications initialized successfully');

        // Set up notification listeners
        await _setupNotificationListeners();

        // Request permissions - This will show the permission popup
        final bool permissionGranted = await requestNotificationPermissions();
        AppLoggerHelper.info(
          '🔔 Notification permissions granted: $permissionGranted',
        );

        // Verify that we can access the service
        final bool serviceAllowed = await AwesomeNotifications()
            .isNotificationAllowed();
        AppLoggerHelper.info('🔔 Service is allowed: $serviceAllowed');

        _isInitialized = true;
        AppLoggerHelper.info('✅ LocalNotificationService fully initialized');
        return true;
      } else {
        AppLoggerHelper.error('❌ AwesomeNotifications failed to initialize');
        return false;
      }
    } catch (e) {
      AppLoggerHelper.error(
        '❌ Error initializing LocalNotificationService: $e',
        e,
      );
      return false;
    }
  }

  /// Set up notification action listeners
  Future<void> _setupNotificationListeners() async {
    try {
      // Listen to notification actions
      AwesomeNotifications().setListeners(
        onActionReceivedMethod: _onActionReceivedMethod,
        onNotificationCreatedMethod: _onNotificationCreatedMethod,
        onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
        onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
      );

      AppLoggerHelper.info('🎯 Notification listeners set up successfully');
    } catch (e) {
      AppLoggerHelper.error('❌ Error setting up notification listeners: $e', e);
    }
  }

  /// Request notification permissions
  Future<bool> requestNotificationPermissions() async {
    try {
      AppLoggerHelper.info('📱 Requesting notification permissions...');

      final bool isAllowed = await AwesomeNotifications()
          .isNotificationAllowed();

      if (!isAllowed) {
        final bool granted = await AwesomeNotifications()
            .requestPermissionToSendNotifications();
        AppLoggerHelper.info(
          granted
              ? '✅ Notification permissions granted'
              : '❌ Notification permissions denied',
        );
        return granted;
      } else {
        AppLoggerHelper.info('✅ Notification permissions already granted');
        return true;
      }
    } catch (e) {
      AppLoggerHelper.error(
        '❌ Error requesting notification permissions: $e',
        e,
      );
      return false;
    }
  }

  /// Show local notification from FCM message
  Future<void> showNotificationFromFCM(RemoteMessage message) async {
    try {
      // Minimal logging
      final String title = message.notification?.title ?? 'New Notification';
      final String body =
          message.notification?.body ?? 'You have a new message';
      final Map<String, String?> payload = message.data.map(
        (key, value) => MapEntry(key, value?.toString()),
      );

      final int rawId = message.hashCode;
      final int id = _toSafeId(rawId);

      AppLoggerHelper.debug('Displaying local notification (id=$id)');

      await showNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
        channelKey: 'high_importance_channel',
      );

      AppLoggerHelper.debug('Local notification created (id=$id)');
    } catch (e) {
      AppLoggerHelper.error('Error showing notification from FCM: $e', e);
      // Try to show a basic notification without extra parameters
      try {
        final int fallbackId = _toSafeId(DateTime.now().millisecondsSinceEpoch);
        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: fallbackId,
            channelKey: 'basic_channel',
            title: message.notification?.title ?? 'New Notification',
            body: message.notification?.body ?? 'You have a new message',
          ),
        );
        AppLoggerHelper.debug('Fallback notification created (id=$fallbackId)');
      } catch (fallbackError) {
        AppLoggerHelper.error(
          'Fallback notification failed: $fallbackError',
          fallbackError,
        );
      }
    }
  }

  /// Show a local notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelKey = 'basic_channel',
    Map<String, String?>? payload,
    String? imageUrl,
    List<NotificationActionButton>? actionButtons,
  }) async {
    try {
      final int safeId = _toSafeId(id);
      AppLoggerHelper.debug('Creating notification (id=$safeId)');

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: safeId,
          channelKey: channelKey,
          title: title,
          body: body,
          payload: payload,
          bigPicture: imageUrl,
          notificationLayout: imageUrl != null
              ? NotificationLayout.BigPicture
              : NotificationLayout.Default,
          wakeUpScreen: true,
          category: NotificationCategory.Message,
          autoDismissible: true,
          showWhen: true,
          displayOnForeground: true,
          displayOnBackground: true,
        ),
        actionButtons: actionButtons,
      );

      AppLoggerHelper.debug('Notification created (id=$safeId)');
    } catch (e) {
      AppLoggerHelper.error('Error creating notification: $e', e);
      // Try a simpler notification without all the extra properties
      try {
        final int simpleId = _toSafeId(id);
        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: simpleId,
            channelKey: channelKey,
            title: title,
            body: body,
          ),
        );
        AppLoggerHelper.debug('Simple notification created (id=$simpleId)');
      } catch (simpleError) {
        AppLoggerHelper.error(
          'Simple notification failed: $simpleError',
          simpleError,
        );
      }
    }
  }

  /// Show a custom notification with actions
  Future<void> showActionNotification({
    required int id,
    required String title,
    required String body,
    Map<String, String?>? payload,
  }) async {
    try {
      await showNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
        channelKey: 'high_importance_channel',
        actionButtons: [
          NotificationActionButton(
            key: 'VIEW',
            label: 'View',
            actionType: ActionType.SilentAction,
            isDangerousOption: false,
          ),
          NotificationActionButton(
            key: 'DISMISS',
            label: 'Dismiss',
            actionType: ActionType.DismissAction,
            isDangerousOption: false,
          ),
        ],
      );
    } catch (e) {
      AppLoggerHelper.error('❌ Error showing action notification: $e', e);
    }
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await AwesomeNotifications().cancel(id);
      AppLoggerHelper.info('🗑️ Cancelled notification with ID: $id');
    } catch (e) {
      AppLoggerHelper.error('❌ Error cancelling notification: $e', e);
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await AwesomeNotifications().cancelAll();
      AppLoggerHelper.info('🗑️ All notifications cancelled');
    } catch (e) {
      AppLoggerHelper.error('❌ Error cancelling all notifications: $e', e);
    }
  }

  /// Callback when notification is created
  @pragma("vm:entry-point")
  static Future<void> _onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    try {
      AppLoggerHelper.info(
        '🔔 Notification created: ${receivedNotification.title}',
      );
    } catch (e) {
      AppLoggerHelper.error('❌ Error in _onNotificationCreatedMethod: $e', e);
    }
  }

  /// Callback when notification is displayed
  @pragma("vm:entry-point")
  static Future<void> _onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    try {
      AppLoggerHelper.info(
        '📱 Notification displayed: ${receivedNotification.title}',
      );
    } catch (e) {
      AppLoggerHelper.error('❌ Error in _onNotificationDisplayedMethod: $e', e);
    }
  }

  /// Callback when notification action is received (user taps notification)
  @pragma("vm:entry-point")
  static Future<void> _onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    try {
      AppLoggerHelper.info(
        '👆 Notification action received: ${receivedAction.buttonKeyPressed}',
      );

      // Handle different actions
      final String actionKey = receivedAction.buttonKeyPressed;
      switch (actionKey) {
        case 'VIEW':
        case '':
        case null:
          // Navigate to notification screen when notification or "View" button is tapped
          _navigateToNotificationScreen();
          break;
        case 'DISMISS':
          // Do nothing, notification will be dismissed automatically
          AppLoggerHelper.info('📱 Notification dismissed by user');
          break;
        default:
          AppLoggerHelper.info('📱 Unknown action: $actionKey');
      }
    } catch (e) {
      AppLoggerHelper.error('❌ Error in _onActionReceivedMethod: $e', e);
    }
  }

  /// Callback when notification is dismissed
  @pragma("vm:entry-point")
  static Future<void> _onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    try {
      AppLoggerHelper.info('🗑️ Notification dismissed: ${receivedAction.id}');
    } catch (e) {
      AppLoggerHelper.error('❌ Error in _onDismissActionReceivedMethod: $e', e);
    }
  }

  /// Navigate to notification screen
  static void _navigateToNotificationScreen() {
    try {
      // Use a delayed execution to ensure navigation context is ready
      Future.delayed(const Duration(milliseconds: 300), () {
        try {
          // Navigate to notification screen
          Get.toNamed(AppRoute.getNotificationScreen());
          AppLoggerHelper.info(
            '✅ Successfully navigated to notification screen',
          );
        } catch (e) {
          AppLoggerHelper.error('❌ Error in delayed navigation: $e', e);
          // Fallback navigation
          try {
            Get.toNamed(AppRoute.getNotificationScreen());
          } catch (fallbackError) {
            AppLoggerHelper.error(
              '❌ Fallback navigation also failed: $fallbackError',
              fallbackError,
            );
          }
        }
      });
    } catch (e) {
      AppLoggerHelper.error('❌ Error navigating to notification screen: $e', e);
    }
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    try {
      return await AwesomeNotifications().isNotificationAllowed();
    } catch (e) {
      AppLoggerHelper.error('❌ Error checking notification permissions: $e', e);
      return false;
    }
  }

  /// Test notification to verify the system is working
  Future<void> showTestNotification() async {
    try {
      final int id = _toSafeId(DateTime.now().millisecondsSinceEpoch);
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: 'basic_channel',
          title: 'Test Notification',
          body: 'This is a test notification to verify the system is working',
        ),
      );
      AppLoggerHelper.debug('Test notification created (id=$id)');
    } catch (e) {
      AppLoggerHelper.error('Error creating test notification: $e', e);
    }
  }

  /// Get app settings for notifications
  Future<void> openNotificationSettings() async {
    try {
      await AwesomeNotifications().showNotificationConfigPage();
    } catch (e) {
      AppLoggerHelper.error('❌ Error opening notification settings: $e', e);
    }
  }
}
