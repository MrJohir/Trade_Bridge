import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/product/product_home/model/seller_product_model.dart';

class SellerProductController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  final RxBool isLoading = false.obs;
  final RxList<SellerProductModel> products = <SellerProductModel>[].obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  late final Worker _searchDebounce;

  @override
  void onInit() {
    super.onInit();
    fetchSellerProducts();
    _searchDebounce = debounce<String>(
      searchQuery,
      (_) => fetchSellerProducts(),
      time: const Duration(milliseconds: 400),
    );
  }

  @override
  void onClose() {
    _searchDebounce.dispose();
    super.onClose();
  }

  void updateSearchQuery(String value) {
    searchQuery.value = value;
  }

  Future<void> fetchSellerProducts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final sellerId = StorageService.userId;
      final token = StorageService.token;

      if (sellerId == null || sellerId.isEmpty || token == null) {
        errorMessage.value = 'User not logged in';
        products.clear();
        return;
      }

      final currentQuery = searchQuery.value.trim();
      final url = ApiConstant.sellerProductsUrl(
        sellerId,
        search: currentQuery.isEmpty ? null : currentQuery,
      );

      final ResponseData response = await _networkCaller.getRequest(
        url,
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        final data = response.responseData;
        final List<dynamic>? items = data is Map<String, dynamic>
            ? data['data'] as List<dynamic>? ??
                  data['products'] as List<dynamic>? ??
                  data['items'] as List<dynamic>?
            : null;

        if (items != null) {
          products.assignAll(
            items
                .whereType<Map<String, dynamic>>()
                .map(SellerProductModel.fromJson)
                .toList(),
          );
        } else if (data is List) {
          products.assignAll(
            data
                .whereType<Map<String, dynamic>>()
                .map(SellerProductModel.fromJson)
                .toList(),
          );
        } else {
          products.clear();
        }
      } else {
        errorMessage.value = response.errorMessage;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  SellerProductModel? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  void addOrUpdateProduct(dynamic data) {
    SellerProductModel model;
    if (data is SellerProductModel) {
      model = data;
    } else if (data is Map<String, dynamic>) {
      model = SellerProductModel.fromJson(data);
    } else {
      return;
    }

    final index = products.indexWhere((element) => element.id == model.id);
    if (index >= 0) {
      products[index] = model;
      products.refresh();
    } else {
      products.insert(0, model);
    }
  }
}
