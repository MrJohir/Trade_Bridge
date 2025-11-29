import 'dart:async';
import 'package:get/get.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/routes/app_routes.dart';

class TokenController extends GetxController {
  static TokenController get instance => Get.find();
  
  Timer? _tokenCheckTimer;

  @override
  void onInit() {
    super.onInit();
    _startTokenCheckTimer();
  }

  @override
  void onClose() {
    _tokenCheckTimer?.cancel();
    super.onClose();
  }

  /// Start periodic timer to check token status
  void _startTokenCheckTimer() {
    _tokenCheckTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => checkTokenStatus(),
    );
  }

  /// Decode access token and extract expiration date
  DateTime? decodeAccessToken() {
    final String? accessToken = StorageService.token;
    if (accessToken == null || accessToken.isEmpty) return null;
    
    try {
      final jwt = JWT.decode(accessToken);
      final exp = jwt.payload['exp'];
      if (exp != null) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  /// Decode refresh token and extract expiration date
  DateTime? decodeRefreshToken() {
    final String? refreshToken = StorageService.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return null;
    
    try {
      final jwt = JWT.decode(refreshToken);
      final exp = jwt.payload['exp'];
      if (exp != null) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  /// Check if tokens need refresh or user logout
  Future<void> checkTokenStatus() async {
    final DateTime now = DateTime.now();
    final DateTime? accessExpiry = decodeAccessToken();
    final DateTime? refreshExpiry = decodeRefreshToken();

    // If refresh token expired, logout user
    if (refreshExpiry != null && now.isAfter(refreshExpiry)) {
      await StorageService.logoutUser();
      Get.offAllNamed(AppRoute.getLoginScreen());
      return;
    }

    // If access token expires in 5 minutes or less, refresh it
    if (accessExpiry != null) {
      final Duration timeUntilExpiry = accessExpiry.difference(now);
      if (timeUntilExpiry.inMinutes <= 5) {
        await fetchNewAccessToken();
      }
    }
  }

  /// Simple token refresh API call for testing
  Future<bool> fetchNewAccessToken() async {
    try {
      AppLoggerHelper.info('Starting token refresh API call...');

      final String? refreshToken = StorageService.refreshToken;
      final String? accessToken = StorageService.token;

      if (refreshToken == null || refreshToken.isEmpty) {
        AppLoggerHelper.error(' No refresh token available');
        return false;
      }
      if (accessToken == null || accessToken.isEmpty) {
        AppLoggerHelper.error(' No access token available');
        return false;
      }

      AppLoggerHelper.info('Making refresh token API call...');

      ResponseData response = await NetworkCaller().postRequest(
        token: "Bearer $accessToken",
        ApiConstant.sendRefreshTokenUrl,
        body: {'refreshToken': refreshToken},
      );
      if (response.isSuccess && response.responseData['success'] == true) {

        final accessTokenFromApi = response.responseData['data']['accessToken'];

        AppLoggerHelper.warning('Old access token before refresh: $accessToken');
        AppLoggerHelper.warning('Old refresh token before refresh: $refreshToken');


        StorageService.removeAccessToken();
        StorageService.saveToken(accessTokenFromApi, StorageService.userId ?? '', StorageService.role ?? '', refreshToken: StorageService.refreshToken ?? '');
        
        AppLoggerHelper.warning('Newly obtained access token: $accessTokenFromApi');
        AppLoggerHelper.warning('Refresh token during login: $refreshToken');
        return true;
      }

      return false;
    } catch (e) {
      AppLoggerHelper.error('Exception in refreshAccessToken: $e', e);
      return false;
    }
  }



}

