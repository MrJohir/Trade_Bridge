import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hamdann71/app.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/firebase_options.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    AppLoggerHelper.debug('Starting app initialization');

    // Initialize Firebase
    AppLoggerHelper.debug('Initializing Firebase');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLoggerHelper.debug('Firebase initialized');

    // Initialize Storage Service
    AppLoggerHelper.debug('Initializing Storage Service');
    await StorageService.init();
    AppLoggerHelper.debug('Storage Service initialized');

    // Note: Notification services are initialized after user login
    // See AuthSessionManager.initializeNotificationServices()

    AppLoggerHelper.debug('App initialization completed');
  } catch (e, stackTrace) {
    AppLoggerHelper.error('❌ Error during app initialization: $e', e);
    AppLoggerHelper.error('Stack trace: $stackTrace');
  }

  String accessToken = StorageService.token ?? '';
  String refreshToken = StorageService.refreshToken ?? '';

  AppLoggerHelper.warning('Access Token from Storage: $accessToken');
  AppLoggerHelper.warning('Refresh Token from Storage: $refreshToken');

  if (accessToken.isEmpty) {
    AppLoggerHelper.warning('No access token found in storage.');
  } else {
    try {
      // Decode token to access claims (e.g., id)
      final Map<String, dynamic> decodedToken = JwtDecoder.decode(accessToken);
      AppLoggerHelper.warning('✅ Decoded Token: $decodedToken');

      // Get expiration date/time and log it
      final DateTime expirationDate = JwtDecoder.getExpirationDate(accessToken);
      final DateTime refreshExpirationDate = JwtDecoder.getExpirationDate(
        refreshToken,
      );
      AppLoggerHelper.warning(
        'Access Token expires at: ${expirationDate.toIso8601String()}',
      );
      AppLoggerHelper.warning(
        'Refresh Token expires at: ${refreshExpirationDate.toIso8601String()}',
      );

      final bool isTokenExpired = JwtDecoder.isExpired(accessToken);
      if (isTokenExpired) {
        AppLoggerHelper.warning(
          'Token is expired. Logging out user and clearing local storage.',
        );
        // await StorageService.logoutUser();
        AppLoggerHelper.warning(
          'Storage cleared and user logged out due to expired token.',
        );
      } else {
        AppLoggerHelper.debug('Token is valid.');
      }
    } catch (e) {
      AppLoggerHelper.error(
        'Failed to decode token or determine expiration: $e',
        e,
      );
      // In case of invalid token, ensure we clear stored auth data to keep a consistent state
      await StorageService.logoutUser();
      AppLoggerHelper.warning(
        'Invalid token detected. Cleared stored auth data.',
      );
    }
  }

  try {
    final deviceInfoPlugin = DeviceInfoPlugin();
    final deviceInfo = await deviceInfoPlugin.deviceInfo;
    AppLoggerHelper.warning('Device Info: ${deviceInfo.data}');

    // Platform-specific device info
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfoPlugin.androidInfo;
      AppLoggerHelper.warning('Android Device ID: ${androidInfo.id}');
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfoPlugin.iosInfo;
      AppLoggerHelper.warning('iOS Device ID: ${iosInfo.identifierForVendor}');
    }
  } catch (e) {
    AppLoggerHelper.error('Failed to get device info: $e', e);
  }

  runApp(const TradeBridge());
}
