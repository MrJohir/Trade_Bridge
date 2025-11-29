import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';

class OrderRepository {
  static OrderRepository? _instance;
  static OrderRepository get instance =>
      _instance ??= OrderRepository._internal();

  OrderRepository._internal();

  final NetworkCaller _networkCaller = NetworkCaller();
  // static const String _baseUrl = 'https://hamdann-backend.onrender.com/api/v1';

  /// Get current orders for the logged-in user
  Future<ResponseData> getCurrentOrders() async {
    try {
      final userId = StorageService.userId;

      if (userId == null || userId.isEmpty) {
        AppLoggerHelper.error('User ID not found in storage');
        return ResponseData(
          isSuccess: false,
          statusCode: 401,
          errorMessage: 'User not authenticated',
          responseData: null,
        );
      }

      final url = '${ApiConstant.baseUrl}order/current-orders/$userId';
      AppLoggerHelper.info('Fetching current orders for user: $userId');

      final response = await _networkCaller.getRequest(url);

      if (response.isSuccess) {
        AppLoggerHelper.info('Current orders fetched successfully');
      } else {
        AppLoggerHelper.error(
          'Failed to fetch current orders: ${response.errorMessage}',
        );
      }

      return response;
    } catch (e) {
      AppLoggerHelper.error('Error in getCurrentOrders: $e');
      return ResponseData(
        isSuccess: false,
        statusCode: 500,
        errorMessage: 'Failed to fetch current orders: $e',
        responseData: null,
      );
    }
  }

  /// Get previous orders for the logged-in user
  Future<ResponseData> getPreviousOrders() async {
    try {
      final userId = StorageService.userId;

      if (userId == null || userId.isEmpty) {
        AppLoggerHelper.error('User ID not found in storage');
        return ResponseData(
          isSuccess: false,
          statusCode: 401,
          errorMessage: 'User not authenticated',
          responseData: null,
        );
      }

      final url = '${ApiConstant.baseUrl}order/previous-orders/$userId';
      AppLoggerHelper.info('Fetching previous orders for user: $userId');

      final response = await _networkCaller.getRequest(url);

      if (response.isSuccess) {
        AppLoggerHelper.info('Previous orders fetched successfully');
      } else {
        AppLoggerHelper.error(
          'Failed to fetch previous orders: ${response.errorMessage}',
        );
      }

      return response;
    } catch (e) {
      AppLoggerHelper.error('Error in getPreviousOrders: $e');
      return ResponseData(
        isSuccess: false,
        statusCode: 500,
        errorMessage: 'Failed to fetch previous orders: $e',
        responseData: null,
      );
    }
  }
}
