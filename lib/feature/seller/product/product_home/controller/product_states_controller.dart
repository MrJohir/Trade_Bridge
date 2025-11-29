import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/product/product_home/model/product_states_model.dart';

class ProductStatsController extends GetxController {
  final _networkCaller = NetworkCaller();

  var isLoading = false.obs;
  var stats = Rxn<ProductStatsModel>();
  var errorMessage = ''.obs;
  @override
  onInit() {
    fetchProductStats();
    super.onInit();
  }

  Future<void> fetchProductStats() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final userId = StorageService.userId;
      final token = StorageService.token;

      if (userId == null || token == null) {
        errorMessage.value = 'User not logged in';
        isLoading.value = false;
        return;
      }

      final url = '${ApiConstant.baseUrl}product/stats/$userId';

      final response = await _networkCaller.getRequest(
        url,
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        stats.value = ProductStatsModel.fromJson(response.responseData);
      } else {
        errorMessage.value = response.errorMessage;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
