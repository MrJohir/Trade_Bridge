import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/product_inventory_model.dart';

class ProductInventoryController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  final Rx<ProductInventoryModel?> inventory = Rx<ProductInventoryModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  /// Fetch product inventory data
  Future<void> fetchInventory(String productId) async {
    try {
      isLoading.value = true;
      error.value = '';

      final token = StorageService.token;
      final url = ApiConstant.productInventoryUrl(productId);

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final dynamic payload = response.responseData;
        if (payload is Map<String, dynamic> && payload['data'] != null) {
          final data = payload['data'] as Map<String, dynamic>;
          inventory.value = ProductInventoryModel.fromJson(data);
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

  /// Refresh inventory data
  Future<void> refreshInventory(String productId) async {
    await fetchInventory(productId);
  }

  /// Clear inventory data
  void clearInventory() {
    inventory.value = null;
    error.value = '';
  }

  /// Update product stock quantity
  Future<bool> updateStock(String productId, int newQuantity) async {
    try {
      final token = StorageService.token;
      final url = ApiConstant.updateProductQuantityUrl(productId);

      final response = await _networkCaller.patchRequest(
        url,
        body: {'quantity': newQuantity},
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        // Refresh inventory data after successful update
        await fetchInventory(productId);
        return true;
      } else {
        error.value = response.errorMessage;
        return false;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }
}
