import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';

class SellerProductDetailController extends GetxController {
  SellerProductDetailController(this.productId);

  final String productId;

  final NetworkCaller _networkCaller = NetworkCaller();

  final RxBool isLoading = false.obs;
  final Rxn<SellerProductDetailModel> product = Rxn<SellerProductDetailModel>();
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProductDetails();
  }

  Future<void> fetchProductDetails() async {
    if (productId.isEmpty) {
      errorMessage.value = 'Missing product identifier';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final token = StorageService.token;
      final String url = ApiConstant.productDetailsUrl(productId);

      final ResponseData response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess && response.responseData is Map<String, dynamic>) {
        product.value = SellerProductDetailModel.fromJson(
          response.responseData,
        );
      } else {
        errorMessage.value = response.errorMessage;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void applyProductUpdate(Map<String, dynamic> json) {
    product.value = SellerProductDetailModel.fromJson({'data': json});
  }
}
