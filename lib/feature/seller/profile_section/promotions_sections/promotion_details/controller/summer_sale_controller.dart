import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/profile_section/analytics/models/analytics_models.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/controllers/promotion_page_controller.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/model/promotion_analytics_model.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/model/summer_sale_details_model.dart';

class SummerSaleController extends GetxController {
  SummerSaleController({required this.promotionId})
    : _networkCaller = NetworkCaller();

  final String promotionId;
  final NetworkCaller _networkCaller;

  /// Observable variables
  final Rx<SummerSaleDetailsModel?> promotionDetails =
      Rx<SummerSaleDetailsModel?>(null);
  final Rx<PromotionAnalyticsModel?> analyticsData =
      Rx<PromotionAnalyticsModel?>(null);
  final Rx<ChartModel> chartModel = ChartModel(
    title: 'Promotions Analytics',
    series: [],
    xLabels: [],
  ).obs;
  final RxBool isLoading = false.obs;
  final RxBool isAnalyticsLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString analyticsErrorMessage = ''.obs;
  final RxBool isStatusUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPromotionDetails();
    fetchAnalyticsData();
  }

  /// Fetch promotion details from API
  Future<void> fetchPromotionDetails() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final token = StorageService.token;
      final url = ApiConstant.promotionDetailsUrl(promotionId);

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final dynamic payload = response.responseData;

        // Handle both wrapped and direct response
        final Map<String, dynamic>? data = payload is Map<String, dynamic>
            ? (payload['data'] as Map<String, dynamic>? ?? payload)
            : null;

        if (data != null) {
          promotionDetails.value = SummerSaleDetailsModel.fromJson(data);
        } else {
          errorMessage.value = 'Invalid response format';
          promotionDetails.value = null;
        }
      } else {
        errorMessage.value = response.errorMessage;
        promotionDetails.value = null;
      }
    } catch (e) {
      errorMessage.value = e.toString();
      promotionDetails.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch promotion analytics data from API
  Future<void> fetchAnalyticsData() async {
    try {
      isAnalyticsLoading.value = true;
      analyticsErrorMessage.value = '';

      final token = StorageService.token;
      final url = ApiConstant.singlePromotionAnalyticsUrl(promotionId);

      AppLoggerHelper.debug('Fetching analytics from: $url');

      // Add timeout to prevent hanging
      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - Please check your connection');
        },
      );

      if (response.isSuccess) {
        final dynamic payload = response.responseData;
        AppLoggerHelper.debug('Analytics response received');

        // Handle both wrapped and direct response
        final Map<String, dynamic>? data = payload is Map<String, dynamic>
            ? (payload['data'] as Map<String, dynamic>? ?? payload)
            : null;

        if (data != null) {
          analyticsData.value = PromotionAnalyticsModel.fromJson(data);
          _buildChartModel();
          AppLoggerHelper.debug('Analytics data processed successfully');
        } else {
          analyticsErrorMessage.value = 'Invalid analytics response format';
          analyticsData.value = null;
          AppLoggerHelper.warning('Invalid analytics response format');
        }
      } else {
        final errorMsg = response.errorMessage.isNotEmpty 
            ? response.errorMessage 
            : 'Failed to load analytics data';
        analyticsErrorMessage.value = errorMsg;
        analyticsData.value = null;
        AppLoggerHelper.error('Analytics API error: $errorMsg');
      }
    } catch (e) {
      final errorMsg = e.toString().contains('timeout') 
          ? 'Connection timeout - Please try again'
          : 'Failed to load analytics: ${e.toString()}';
      analyticsErrorMessage.value = errorMsg;
      analyticsData.value = null;
      AppLoggerHelper.error('Analytics fetch error: $e');
    } finally {
      isAnalyticsLoading.value = false;
    }
  }

  /// Build chart model from analytics data
  void _buildChartModel() {
    try {
      final analytics = analyticsData.value;
      if (analytics == null || analytics.monthlyStats.isEmpty) {
        chartModel.value = ChartModel(
          title: 'Promotions Analytics',
          series: [],
          xLabels: [],
          error: 'No analytics data available',
        );
        return;
      }

      final monthlyStats = analytics.monthlyStats;

      // Validate monthly stats data
      if (monthlyStats.any((stat) => 
          !stat.totalRevenue.isFinite || 
          !stat.totalSales.isFinite ||
          stat.monthName.isEmpty)) {
        chartModel.value = ChartModel(
          title: 'Promotions Analytics',
          series: [],
          xLabels: [],
          error: 'Invalid analytics data format',
        );
        return;
      }

      // Create revenue series with validation
      final revenueData = monthlyStats.asMap().entries.map((entry) {
        final revenue = entry.value.totalRevenue.isFinite 
            ? entry.value.totalRevenue 
            : 0.0;
        return ChartData(entry.key.toDouble(), revenue);
      }).toList();

      // Create sales series with validation
      final salesData = monthlyStats.asMap().entries.map((entry) {
        final sales = entry.value.totalSales.isFinite 
            ? entry.value.totalSales.toDouble() 
            : 0.0;
        return ChartData(entry.key.toDouble(), sales);
      }).toList();

      // Create x-axis labels
      final xLabels = monthlyStats.map((stat) => 
          stat.monthName.isNotEmpty ? stat.monthName : 'N/A'
      ).toList();

      final revenueSeries = ChartSeries(
        name: 'Revenue',
        color: const Color(0xFF9747FF),
        data: revenueData,
      );

      final salesSeries = ChartSeries(
        name: 'Sold',
        color: const Color(0xFF62B2FD),
        data: salesData,
      );

      chartModel.value = ChartModel(
        title: 'Promotions Analytics',
        series: [revenueSeries, salesSeries],
        xLabels: xLabels,
      );

      AppLoggerHelper.debug('Chart model built successfully with ${monthlyStats.length} data points');
    } catch (e) {
      AppLoggerHelper.error('Error building chart model: $e');
      chartModel.value = ChartModel(
        title: 'Promotions Analytics',
        series: [],
        xLabels: [],
        error: 'Failed to process analytics data: $e',
      );
    }
  }

  /// Refresh promotion details
  Future<void> refreshPromotionDetails() async {
    await fetchPromotionDetails();
    await fetchAnalyticsData();
  }

  Future<void> togglePromotionStatus() async {
    final promotion = promotionDetails.value;
    if (promotion == null) return;

    final token = StorageService.token;
    if (token == null) {
      Get.snackbar('Error', 'Missing authentication token');
      return;
    }

    final Map<String, String> fields = {
      'promotionName': promotion.promotionName,
      'promotionType': promotion.promotionType,
      'discountValue': _formatNumber(promotion.discountValue),
      'minimumPurchase': _formatNumber(promotion.minimumPurchase),
      'startDate': promotion.startDate.toIso8601String(),
      'endDate': promotion.endDate.toIso8601String(),
      'isActive': (!promotion.isActive).toString(),
      'applicableType': promotion.applicableType,
      'allProducts': jsonEncode(promotion.allProducts),
      'specificProducts': jsonEncode(promotion.specificProducts),
      'productCategories': jsonEncode(promotion.productCategories),
    };

    final sellerId = StorageService.userId;
    if (sellerId != null && sellerId.isNotEmpty) {
      fields['sellerId'] = sellerId;
    }

    final Map<String, String> headers = {};
    final refreshToken = StorageService.refreshToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      headers['Cookie'] = 'refreshToken=$refreshToken';
    }

    try {
      isStatusUpdating.value = true;

      final response = await _networkCaller.multipartRequest(
        ApiConstant.updatePromotionUrl(promotion.id),
        method: 'PUT',
        token: 'Bearer $token',
        headers: headers,
        fields: fields,
      );

      if (response.isSuccess) {
        await fetchPromotionDetails();
        final message = promotion.isActive
            ? 'Promotion paused successfully'
            : 'Promotion resumed successfully';
        Get.snackbar('Success', message);

        if (Get.isRegistered<PromotionPageController>()) {
          final promotionsController = Get.find<PromotionPageController>();
          promotionsController.fetchPromotions();
        }
      } else {
        final errorMsg = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update promotion status';
        Get.snackbar('Error', errorMsg);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isStatusUpdating.value = false;
    }
  }

  String _formatNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}
