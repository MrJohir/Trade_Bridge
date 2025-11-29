import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/single_seller_promotion_model.dart';

class SingleSellerPromotionController extends GetxController {
  static SingleSellerPromotionController get instance => Get.find();

  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final RxList<PromotionData> _promotions = <PromotionData>[].obs;
  List<PromotionData> get promotions => _promotions;

  @override
  void onInit() {
    super.onInit();
    fetchSingleSellerPromotion();
  }

  // Fetch promotions from API
  Future<void> fetchSingleSellerPromotion() async {
    try {
      _isLoading.value = true;

      final sellerId = StorageService.userId ?? '';
      AppLoggerHelper.warning('Fetching promotions for sellerId: $sellerId');
      
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.getSingleSellerPromotionUrl(sellerId),
      );

      if (response.isSuccess) {
        final promotionData = SingleSellerPromotionModel.fromJson(
          response.responseData as Map<String, dynamic>
        );
        
        if (promotionData.data != null) {
          _promotions.assignAll(promotionData.data!);
          AppLoggerHelper.info('Successfully fetched ${promotionData.data!.length} promotions');
        }
      } else {
        AppLoggerHelper.error('Failed to fetch promotions: ${response.errorMessage}');
      }
    } catch (error) {
      AppLoggerHelper.error('Error fetching promotions: $error');
    } finally {
      _isLoading.value = false;
    }
  }

  // Helper method to get formatted date range
  String getFormattedDateRange(PromotionData promotion) {
    if (promotion.startDate == null || promotion.endDate == null) {
      return 'No date range';
    }

    final startDate = promotion.startDate!;
    final endDate = promotion.endDate!;

    return '${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}';
  }

  // Helper method to get promotion status
  String getPromotionStatus(PromotionData promotion) {
    if (promotion.isActive == true) {
      return 'Active';
    } else {
      return 'Inactive';
    }
  }

  // Helper method to calculate discount amount or percentage display
  String getDiscountDisplay(PromotionData promotion) {
    if (promotion.promotionType == 'percentage') {
      return '${promotion.discountValue?.toInt() ?? 0}% OFF';
    } else {
      return '\$${promotion.discountValue?.toStringAsFixed(2) ?? '0.00'} OFF';
    }
  }
}
