import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/product/add_product/controller/add_product_controller.dart';
import 'package:hamdann71/feature/seller/product/add_product/model/add_product_category_model.dart';

class AddProductCategoryController extends GetxController {
  static AddProductCategoryController get instance => Get.find();
  
  final NetworkCaller _networkCaller = NetworkCaller();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<AddProductCategoryModel> categories =
      <AddProductCategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    final response = await _networkCaller.getRequest(
      ApiConstant.getAllCategoriesUrl,
    );

    if (!response.isSuccess) {
      errorMessage.value = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to load categories';
      categories.clear();
      isLoading.value = false;
      return;
    }

    try {
      final dynamic data = response.responseData;
      final List<dynamic>? rawCategories;

      if (data is Map<String, dynamic>) {
        final dynamic innerData = data['data'];
        if (innerData is List) {
          rawCategories = innerData;
        } else if (innerData is Map<String, dynamic>) {
          final dynamic nested = innerData['categories'];
          rawCategories = nested is List ? nested : const [];
        } else {
          rawCategories = const [];
        }
      } else if (data is List) {
        rawCategories = data;
      } else {
        rawCategories = const [];
      }

      final parsedCategories = rawCategories
          .map((item) => AddProductCategoryModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .where((category) => category.name.isNotEmpty)
          .toList();

      categories.assignAll(parsedCategories);
      _syncWithProductControllers(parsedCategories);
    } catch (error) {
      AppLoggerHelper.error('Failed to parse add product categories', error);
      categories.clear();
      errorMessage.value = 'Failed to parse categories';
    } finally {
      isLoading.value = false;
    }
  }

  void _syncWithProductControllers(List<AddProductCategoryModel> items) {
    if (items.isEmpty) return;
    final List<String> names = items
        .map((category) => category.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    if (names.isEmpty) return;

    if (Get.isRegistered<ProductController>()) {
      final productController = Get.find<ProductController>();
      productController.setAvailableCategories(names);
    }

    // EditProductController extends ProductController,
    // so the above call covers edit flows too.
  }
}
