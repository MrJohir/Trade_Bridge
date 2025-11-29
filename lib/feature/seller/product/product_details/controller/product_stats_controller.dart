import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/product_stats_model.dart';

class ProductDetailStatsController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  final Rx<ProductStatsModel?> stats = Rx<ProductStatsModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  /// Fetch product statistics
  Future<void> fetchStats(String productId) async {
    try {
      isLoading.value = true;
      error.value = '';

      final token = StorageService.token;
      final url = ApiConstant.productStatsUrl(productId);

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final dynamic payload = response.responseData;
        if (payload is Map<String, dynamic> && payload['data'] != null) {
          final data = payload['data'] as Map<String, dynamic>;
          stats.value = ProductStatsModel.fromJson(data);
        }
      } else {
        error.value = response.errorMessage;
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh statistics
  Future<void> refreshStats(String productId) async {
    await fetchStats(productId);
  }

  /// Clear statistics
  void clearStats() {
    stats.value = null;
    error.value = '';
  }
}
