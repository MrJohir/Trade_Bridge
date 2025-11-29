import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/home/models/marketing_promotion_model.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/summer_sale.dart';

import '../../create_promotion/views/screens/create_and_update_promotion_screen.dart';

class PromotionPageController extends GetxController {
  PromotionPageController() : _networkCaller = NetworkCaller();

  final NetworkCaller _networkCaller;

  /// search controller for promotion search functionality
  final TextEditingController searchController = TextEditingController();

  /// promotions list from API
  final RxList<MarketingPromotionModel> promotions =
      <MarketingPromotionModel>[].obs;
  final RxList<MarketingPromotionModel> filteredPromotions =
      <MarketingPromotionModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPromotions();
  }

  /// fetch promotions from API
  Future<void> fetchPromotions() async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      errorMessage.value = 'Missing seller identifier';
      promotions.clear();
      filteredPromotions.clear();
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final token = StorageService.token;
      // final url = ApiConstant.sellerMarketingPromotionsUrl(sellerId);
      final url = ApiConstant.sellerMarketingPromotionsUrl(sellerId);

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final dynamic payload = response.responseData;
        final List<dynamic>? dataList = payload is Map<String, dynamic>
            ? payload['data'] as List<dynamic>?
            : payload is List
            ? payload
            : null;

        if (dataList != null) {
          promotions.assignAll(
            dataList
                .whereType<Map<String, dynamic>>()
                .map(MarketingPromotionModel.fromJson)
                .toList(),
          );
          filteredPromotions.assignAll(promotions);
        } else {
          promotions.clear();
          filteredPromotions.clear();
        }
      } else {
        errorMessage.value = response.errorMessage;
        promotions.clear();
        filteredPromotions.clear();
      }
    } catch (e) {
      errorMessage.value = e.toString();
      promotions.clear();
      filteredPromotions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// handle search functionality
  void searchPromotions(String query) {
    if (query.isEmpty) {
      filteredPromotions.assignAll(promotions);
    } else {
      filteredPromotions.assignAll(
        promotions.where(
          (promotion) => promotion.promotionName.toLowerCase().contains(
            query.toLowerCase(),
          ),
        ),
      );
    }
  }

  /// handle create new promotion
  Future<void> createNewPromotion() async {
    final result = await Get.to(() => const CreatePromotionScreen());
    if (result == true) {
      fetchPromotions();
    }
  }

  /// handle pause promotion
  Future<void> pausePromotion(int index) async {
    if (index < 0 || index >= filteredPromotions.length) {
      EasyLoading.showError('Invalid promotion selection');
      return;
    }

    final promotion = filteredPromotions[index];
    if (promotion.id == null || promotion.id!.isEmpty) {
      EasyLoading.showError('Promotion ID not found');
      return;
    }

    try {
      EasyLoading.show(status: 'Pausing promotion...');
      
      final token = StorageService.token;
      final url = ApiConstant.pausePromotionUrl(promotion.id!);

      final response = await _networkCaller.patchRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        EasyLoading.showSuccess('Promotion paused successfully');
        // Refresh the promotions list to reflect the updated status
        await fetchPromotions();
      } else {
        final errorMessage = response.errorMessage.isNotEmpty 
            ? response.errorMessage 
            : 'Failed to pause promotion';
        EasyLoading.showError(errorMessage);
        AppLoggerHelper.error('PausePromotion API Error: $errorMessage');
      }
    } catch (error) {
      AppLoggerHelper.error('PausePromotion error: $error');
      EasyLoading.showError('Something went wrong while pausing promotion');
    } finally {
      EasyLoading.dismiss();
    }
  }

  /// handle promotion details
  void viewPromotionDetails(int index) {
    final promotion = filteredPromotions[index];
    if (promotion.id != null && promotion.id!.isNotEmpty) {
      Get.to(() => SummerSale(promotionname: promotion.promotionName, promotionId: promotion.id!))?.then((value) {
        if (value == true) {
          fetchPromotions();
        }
      });
    } else {
      Get.snackbar(
        'Error',
        'Promotion ID not found',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}

/// promotion data model
class PromotionModel {
  String title;
  String duration;
  String discount;
  String redemptions;
  String salesGenerated;
  bool isActive;

  PromotionModel({
    required this.title,
    required this.duration,
    required this.discount,
    required this.redemptions,
    required this.salesGenerated,
    required this.isActive,
  });
}
