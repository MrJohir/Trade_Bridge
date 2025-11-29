import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/common/auth/controller/auth_session_manager.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/services/fcm_service.dart';

class LetsGetController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>['email', 'profile'],
  );
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  final RxBool isGoogleLoading = false.obs;

  Future<void> signInWithGoogle({required String role}) async {
    if (isGoogleLoading.value) return;

    isGoogleLoading.value = true;
    String deviceId = '';

    try {
      deviceId = await _getDeviceId();
      AppLoggerHelper.debug('Device ID for Google sign-in: $deviceId');

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        AppLoggerHelper.info('Google sign-in cancelled by user');
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw Exception('Failed to retrieve Firebase user after sign-in');
      }

      final String? idToken = await firebaseUser.getIdToken();

      final String? fcmToken = await FcmService.instance.getFcmToken();

      final Map<String, dynamic> body = {
        'idToken': idToken,
        'email': firebaseUser.email,
        'name': firebaseUser.displayName,
        'fullName': firebaseUser.displayName,
        'photoUrl': firebaseUser.photoURL,
        'role': role == 'No role' ? null : role,
        'deviceToken': deviceId,
        'fcmToken': fcmToken,
        'password': '',
        'confirmPassword': '',
      }..removeWhere((key, value) => value == null);
      final Map<String, dynamic> debugBody =
          Map<String, dynamic>.from(body)..removeWhere(
            (key, _) =>
                key.toLowerCase().contains('token') ||
                key.toLowerCase().contains('password'),
          );
      AppLoggerHelper.debug('Google sign-in payload (sanitized): $debugBody');

      final String url =
          '${ApiConstant.baseUrl}${ApiConstant.googleLoginEndpoint}';

      AppLoggerHelper.info('Sending Google sign-in payload to backend');
      ResponseData response = await _networkCaller.postRequest(url, body: body);
      AppLoggerHelper.debug(
        'Google sign-in response (sanitized): ${_sanitizeForLogging(response.responseData)}',
      );

      if (response.isSuccess && response.responseData != null) {
        final dynamic rawData = response.responseData['data'];
        if (rawData is Map<String, dynamic>) {
          await AuthSessionManager.handleSuccessfulAuth(rawData);
        } else {
          throw Exception(
            'Unexpected response format: ${response.responseData}',
          );
        }
      } else {
        final String message = _extractErrorMessage(response);
        Get.snackbar(
          'Google Sign-In Failed',
          message,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      AppLoggerHelper.error('FirebaseAuthException: $e', e);
      AppLoggerHelper.error('Stack trace: $stackTrace');
      Get.snackbar(
        'Google Sign-In Failed',
        e.message ?? 'Unable to sign in with Google at the moment.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } catch (e, stackTrace) {
      AppLoggerHelper.error('Google sign-in error: $e', e);
      AppLoggerHelper.error('Stack trace: $stackTrace');
      Get.snackbar(
        'Google Sign-In Failed',
        'An unexpected error occurred. Please try again.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isGoogleLoading.value = false;
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
    }
  }

  Future<String> _getDeviceId() async {
    try {
      final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown_ios_device';
      }
    } catch (e) {
      AppLoggerHelper.error(
        'Failed to get device ID for Google sign-in: $e',
        e,
      );
    }

    return 'fallback_device_id';
  }

  String _extractErrorMessage(ResponseData response) {
    if (response.responseData is Map &&
        (response.responseData as Map)['message'] != null) {
      return (response.responseData as Map)['message'].toString();
    }

    if (response.errorMessage.isNotEmpty) {
      return response.errorMessage;
    }

    return 'Unable to sign in with Google.';
  }

  dynamic _sanitizeForLogging(dynamic data) {
    if (data is Map) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(
        data.map(
          (key, value) => MapEntry(
            key.toString(),
            _sanitizeForLogging(value),
          ),
        ),
      );
      map.removeWhere(
        (key, _) =>
            key.toLowerCase().contains('token') ||
            key.toLowerCase().contains('password'),
      );
      return map;
    }

    if (data is List) {
      return data.map(_sanitizeForLogging).toList();
    }

    return data;
  }
}
