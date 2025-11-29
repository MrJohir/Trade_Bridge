import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/local_notification_service.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/routes/app_routes.dart';

/// Firebase Cloud Messaging service for handling push notifications
/// Integrates with LocalNotificationService for foreground notifications
class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  static FcmService get instance => _instance;
  
  // Track if FCM has been initialized
  bool _isInitialized = false;

  /// Initialize FCM service with all listeners and permissions
  Future<void> init() async {
    try {
      // Prevent multiple initializations
      if (_isInitialized) {
        AppLoggerHelper.info('⚠️ FCM Service already initialized, skipping...');
        return;
      }

      AppLoggerHelper.info('🚀 Initializing FCM Service...');

      // Request notification permissions with proper iOS settings
      await _requestPermissions();

      // Handle initial message when app is opened from terminated state
      await _handleInitialMessage();

      // Set up message listeners
      _setupMessageListeners();

      // Set up token refresh listener
      _setupTokenRefreshListener();

      _isInitialized = true;
      AppLoggerHelper.info('✅ FCM Service initialized successfully');
    } catch (e) {
      AppLoggerHelper.error('❌ Error initializing FCM Service: $e', e);
    }
  }

  /// Set up FCM message listeners
  void _setupMessageListeners() {
    try {
      // Foreground notifications
      FirebaseMessaging.onMessage.listen(_handleForegroundNotification);

      // When app is in background and user taps notification
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Background message handler
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundNotification);

      AppLoggerHelper.info('🎯 FCM message listeners set up successfully');
    } catch (e) {
      AppLoggerHelper.error('❌ Error setting up FCM message listeners: $e', e);
    }
  }

  /// Set up token refresh listener
  void _setupTokenRefreshListener() {
    try {
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        AppLoggerHelper.info('🔄 FCM token refreshed: $newToken');
        sendFcmToken();
      });

      AppLoggerHelper.info('🔄 FCM token refresh listener set up successfully');
    } catch (e) {
      AppLoggerHelper.error('❌ Error setting up token refresh listener: $e', e);
    }
  }

  /// Handle initial message when app is opened from terminated state
  Future<void> _handleInitialMessage() async {
    try {
      final RemoteMessage? initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();

      if (initialMessage != null) {
        AppLoggerHelper.info(
          '📱 App opened from terminated state by notification: ${initialMessage.messageId}',
        );
        _handleNotificationTap(initialMessage);
      }
    } catch (e) {
      AppLoggerHelper.error('❌ Error handling initial message: $e', e);
    }
  }

  /// Handle notification tap when app is in background or terminated
  void _handleNotificationTap(RemoteMessage message) {
    try {
      AppLoggerHelper.info(
        '👆 Notification tapped - Message ID: ${message.messageId}',
      );
      AppLoggerHelper.info('Notification data: ${message.data}');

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
      AppLoggerHelper.error('❌ Error handling notification tap: $e', e);
    }
  }

  /// Request notification permissions with proper iOS settings
  Future<void> _requestPermissions() async {
    try {
      AppLoggerHelper.info('📱 Requesting FCM notification permissions...');

      final NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      AppLoggerHelper.info(
        '📱 FCM Permission status: ${settings.authorizationStatus}',
      );
      AppLoggerHelper.info('📱 Alert setting: ${settings.alert}');
      AppLoggerHelper.info('📱 Badge setting: ${settings.badge}');
      AppLoggerHelper.info('📱 Sound setting: ${settings.sound}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        AppLoggerHelper.info('✅ User granted FCM notification permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        AppLoggerHelper.warning(
          '⚠️ User granted provisional FCM notification permission',
        );
      } else {
        AppLoggerHelper.warning(
          '❌ User declined or has not accepted FCM notification permission',
        );
      }
    } catch (e) {
      AppLoggerHelper.error('❌ Error requesting FCM permissions: $e', e);
    }
  }

  /// Get FCM token from Firebase
  Future<String?> getFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        AppLoggerHelper.info('🎫 FCM Token obtained successfully');
        AppLoggerHelper.warning('FCM Token: $token');
      } else {
        AppLoggerHelper.warning('⚠️ FCM Token is null');
      }
      return token;
    } catch (e) {
      AppLoggerHelper.error('❌ Failed to get FCM token: $e', e);
      return null;
    }
  }

  /// Send FCM token to server for push notification targeting
  Future<bool> sendFcmToken() async {
    try {
      AppLoggerHelper.info('📤 Sending FCM token to server...');

      final fcmToken = await getFcmToken();
      if (fcmToken == null) {
        AppLoggerHelper.error('❌ FCM token is null, cannot send to server');
        return false;
      }

      final token = StorageService.token;
      if (token == null) {
        AppLoggerHelper.error(
          '❌ User authentication token is null, cannot send FCM token',
        );
        return false;
      }

      final requestBody = {'fcmToken': fcmToken};

      final ResponseData response = await NetworkCaller().putRequest(
        token: token,
        ApiConstant.saveFcmTokenUrl,
        body: requestBody,
      );

      if (response.isSuccess) {
        AppLoggerHelper.info('✅ FCM token sent successfully to server');
        return true;
      } else {
        AppLoggerHelper.error(
          '❌ Failed to send FCM token to server: ${response.errorMessage}',
        );
        return false;
      }
    } catch (e) {
      AppLoggerHelper.error('❌ Error sending FCM token to server: $e', e);
      return false;
    }
  }

  /// Handle foreground notification by showing local notification
  void _handleForegroundNotification(RemoteMessage message) {
    try {
      AppLoggerHelper.info(
        '📱 Foreground notification received - Message ID: ${message.messageId}',
      );

      final String formattedMessage =
          '''
Title: ${message.notification?.title ?? 'No title'}
Body: ${message.notification?.body ?? 'No body'}
Data: ${message.data}''';

      AppLoggerHelper.info('📱 Notification details: $formattedMessage');

      // Show local notification using awesome_notifications
      _showLocalNotificationFromFCM(message);
    } catch (e) {
      AppLoggerHelper.error('❌ Error handling foreground notification: $e', e);
    }
  }

  /// Show local notification from FCM message using awesome_notifications
  Future<void> _showLocalNotificationFromFCM(RemoteMessage message) async {
    try {
      AppLoggerHelper.info('🔔 Showing local notification from FCM message');

      // Use LocalNotificationService to display the notification
      await LocalNotificationService.instance.showNotificationFromFCM(message);

      AppLoggerHelper.info('✅ Local notification displayed successfully');
    } catch (e) {
      AppLoggerHelper.error(
        '❌ Error showing local notification from FCM: $e',
        e,
      );
    }
  }
}

/// Background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> _handleBackgroundNotification(RemoteMessage message) async {
  try {
    AppLoggerHelper.info(
      '📩 Background notification received - Message ID: ${message.messageId}',
    );
    AppLoggerHelper.info('Background notification data: ${message.data}');

    if (message.notification != null) {
      AppLoggerHelper.info(
        'Background notification Title: ${message.notification?.title}',
      );
      AppLoggerHelper.info(
        'Background notification Body: ${message.notification?.body}',
      );
    } else {
      AppLoggerHelper.info('No notification payload in background message');
    }
  } catch (e) {
    AppLoggerHelper.error('❌ Error handling background notification: $e', e);
  }
}
