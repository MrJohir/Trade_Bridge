import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/home/models/best_selling_product_model.dart';
import 'package:hamdann71/feature/seller/home/models/inventory_status_model.dart';
import 'package:hamdann71/feature/seller/home/models/marketing_promotion_model.dart';
import 'package:hamdann71/feature/seller/home/views/screens/seller_all_inventory_screen.dart';
import 'package:hamdann71/feature/seller/home/views/screens/seller_all_promotions_screen.dart';
import 'package:hamdann71/feature/seller/home/views/screens/seller_best_selling_products_screen.dart';
import 'package:hamdann71/feature/seller/home/models/recent_order_model.dart';
import 'package:hamdann71/feature/seller/home/models/order_status_preview_model.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_recent_orders_controller.dart';
import 'package:hamdann71/feature/seller/home/views/screens/seller_recent_orders_screen.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/screen/order_details.dart';
import 'package:hamdann71/feature/seller/order/order_home/controller/order_home_controller.dart';
import 'package:hamdann71/feature/seller/order/order_home/view/screen/seller_order_home.dart';

class SellerHomeController extends GetxController {
  SellerHomeController() : _networkCaller = NetworkCaller();

  final NetworkCaller _networkCaller;

  // observable variables for dashboard data

  // final RxString totalOrders = "154".obs;
  final RxString currentBalance = "4,250".obs;
  final RxString pendingAmount = "4,250".obs;
  final RxString processingAmount = "4,250".obs;

  // order status counts
  final RxInt newOrders = 0.obs;
  final RxInt processingOrders = 0.obs;
  final RxInt completedOrders = 0.obs;
  final RxBool isOrderStatusLoading = false.obs;
  final RxString orderStatusError = ''.obs;
  final RxList<OrderStatusPreviewModel> newOrderPreviews =
      <OrderStatusPreviewModel>[].obs;
  final RxList<OrderStatusPreviewModel> processingOrderPreviews =
      <OrderStatusPreviewModel>[].obs;
  final RxList<OrderStatusPreviewModel> completedOrderPreviews =
      <OrderStatusPreviewModel>[].obs;

  // best selling products list
  final RxList<BestSellingProductModel> bestSellingProducts =
      <BestSellingProductModel>[].obs;
  final RxList<BestSellingProductModel> bestSellingPreviewProducts =
      <BestSellingProductModel>[].obs;
  final RxBool isBestSellingLoading = false.obs;
  final RxBool isBestSellingPreviewLoading = false.obs;
  final RxBool isBestSellingFetchingMore = false.obs;
  final RxString bestSellingError = ''.obs;
  final RxString bestSellingPreviewError = ''.obs;
  final RxInt bestSellingTotal = 0.obs;
  int _bestSellingPage = 1;
  final int _bestSellingLimit = 10;
  bool _bestSellingHasMore = true;

  // marketing promotions list
  final RxList<MarketingPromotionModel> marketingPromotions =
      <MarketingPromotionModel>[].obs;
  final RxBool isPromotionsLoading = false.obs;
  final RxString promotionsError = ''.obs;

  // inventory status list
  final RxList<InventoryStatusModel> inventoryStatusList =
      <InventoryStatusModel>[].obs;
  final RxBool isInventoryLoading = false.obs;
  final RxString inventoryError = ''.obs;

  // recent orders list
  final RxList<RecentOrderModel> recentOrders = <RecentOrderModel>[].obs;
  final RxList<RecentOrderModel> recentOrdersPreview = <RecentOrderModel>[].obs;
  final RxBool isRecentOrdersLoading = false.obs;
  final RxBool isRecentOrdersPreviewLoading = false.obs;
  final RxBool isRecentOrdersFetchingMore = false.obs;
  final RxString recentOrdersError = ''.obs;
  final RxString recentOrdersPreviewError = ''.obs;
  final RxInt recentOrdersTotal = 0.obs;
  bool _recentOrdersHasNext = true;
  int _recentOrdersPage = 1;
  int _recentOrdersLimit = 20;

  bool get hasMoreRecentOrders => _recentOrdersHasNext;

  // inventory status list (deprecated - use inventoryStatusList instead)
  final RxList<Map<String, dynamic>> inventoryItems =
      <Map<String, dynamic>>[].obs;

  // marketing promotion list (deprecated - use marketingPromotions instead)
  final RxList<Map<String, dynamic>> promotions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    // initialize data or call API methods here
    loadDashboardData();
    fetchOrderStatusCounts();
    fetchBestSellingPreview();
    fetchBestSellingProducts(refresh: true);
    fetchMarketingPromotions();
    fetchInventoryStatus();
    fetchRecentOrdersPreview();
  }

  /// method to refresh all dashboard data
  void refreshDashboard() {
    loadDashboardData();
    // add refresh logic or API calls here
    fetchOrderStatusCounts();
    fetchBestSellingPreview();
    fetchBestSellingProducts(refresh: true);
    fetchMarketingPromotions();
    fetchInventoryStatus();
    fetchRecentOrdersPreview();
  }

  Future<void> fetchRecentOrders({
    bool reset = false,
    int? limitPerPage,
  }) async {
    final sellerId = StorageService.userId;
    final token = StorageService.token;

    if (sellerId == null || sellerId.isEmpty) {
      recentOrdersError.value = 'Missing seller identifier';
      recentOrders.clear();
      recentOrdersPreview.clear();
      return;
    }

    final int limit = limitPerPage != null && limitPerPage > 0
        ? limitPerPage
        : _recentOrdersLimit;
    _recentOrdersLimit = limit;

    if (reset) {
      _recentOrdersPage = 1;
      _recentOrdersHasNext = true;
      recentOrders.clear();
      recentOrdersPreview.clear();
      recentOrdersError.value = '';
      recentOrdersPreviewError.value = '';
    } else if (!_recentOrdersHasNext) {
      return;
    }

    final int currentPage = _recentOrdersPage;
    final bool isInitialLoad = currentPage == 1 && recentOrders.isEmpty;

    try {
      if (isInitialLoad) {
        isRecentOrdersLoading.value = true;
      } else {
        isRecentOrdersFetchingMore.value = true;
      }
      recentOrdersError.value = '';

      final response = await _networkCaller.getRequest(
        ApiConstant.sellerRecentOrdersUrl(
          sellerId,
          page: currentPage,
          limit: limit,
        ),
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final orderMaps = _extractRecentOrdersList(response.responseData);
        final List<RecentOrderModel> orders = orderMaps
            .map(RecentOrderModel.fromJson)
            .toList();

        if (currentPage == 1) {
          recentOrders.assignAll(orders);
        } else {
          recentOrders.addAll(orders);
        }

        recentOrdersTotal.value = _extractRecentOrdersTotal(
          response.responseData,
          recentOrders.length,
        );

        if (recentOrders.isEmpty) {
          recentOrdersPreview.clear();
          recentOrdersPreviewError.value = '';
        } else {
          recentOrdersPreview.assignAll(
            recentOrders.length <= 3
                ? recentOrders
                : recentOrders.take(3).toList(),
          );
          recentOrdersPreviewError.value = '';
        }

        recentOrdersError.value = '';

        final pagination = _extractRecentOrdersPagination(
          response.responseData,
        );
        if (pagination != null) {
          final bool hasNext =
              pagination['hasNext'] == true ||
              pagination['hasNextPage'] == true ||
              pagination['nextPage'] != null;

          _recentOrdersHasNext = hasNext;
          if (hasNext) {
            final dynamic nextPage = pagination['nextPage'];
            if (nextPage is num) {
              _recentOrdersPage = nextPage.toInt();
            } else {
              final int current =
                  (pagination['currentPage'] as num?)?.toInt() ?? currentPage;
              _recentOrdersPage = current + 1;
            }
          } else {
            _recentOrdersPage = 1;
          }
        } else {
          _recentOrdersHasNext = orders.length >= limit;
          _recentOrdersPage = _recentOrdersHasNext ? currentPage + 1 : 1;
        }

        if (orders.isEmpty) {
          _recentOrdersHasNext = false;
        }
      } else {
        final String message = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load recent orders';

        if (currentPage == 1) {
          recentOrdersError.value = message;
          recentOrders.clear();
          recentOrdersPreview.clear();
          recentOrdersTotal.value = 0;
        }
      }
    } catch (e) {
      if (currentPage == 1) {
        recentOrdersError.value = e.toString();
        recentOrders.clear();
        recentOrdersPreview.clear();
        recentOrdersTotal.value = 0;
      }
    } finally {
      if (isInitialLoad) {
        isRecentOrdersLoading.value = false;
      } else {
        isRecentOrdersFetchingMore.value = false;
      }
    }
  }

  Future<void> loadMoreRecentOrders() async {
    if (isRecentOrdersFetchingMore.value ||
        isRecentOrdersLoading.value ||
        !_recentOrdersHasNext) {
      return;
    }
    await fetchRecentOrders(limitPerPage: _recentOrdersLimit);
  }

  Future<void> fetchRecentOrdersPreview({int limit = 10}) async {
    final sellerId = StorageService.userId;
    final token = StorageService.token;

    if (sellerId == null || sellerId.isEmpty) {
      recentOrdersPreviewError.value = 'Missing seller identifier';
      recentOrdersPreview.clear();
      return;
    }

    try {
      isRecentOrdersPreviewLoading.value = true;
      recentOrdersPreviewError.value = '';

      final response = await _networkCaller.getRequest(
        ApiConstant.sellerRecentOrdersUrl(sellerId, page: 1, limit: limit),
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final orderMaps = _extractRecentOrdersList(response.responseData);
        final orders = orderMaps.map(RecentOrderModel.fromJson).toList();

        recentOrders.assignAll(orders);
        recentOrdersError.value = '';
        recentOrdersPreview.assignAll(
          orders.length <= 3 ? orders : orders.take(3).toList(),
        );
        recentOrdersPreviewError.value = '';
        recentOrdersTotal.value = _extractRecentOrdersTotal(
          response.responseData,
          orders.length,
        );

        final pagination = _extractRecentOrdersPagination(
          response.responseData,
        );
        if (pagination != null) {
          final bool hasNext =
              pagination['hasNext'] == true ||
              pagination['hasNextPage'] == true ||
              pagination['nextPage'] != null;
          _recentOrdersHasNext = hasNext;
          if (hasNext) {
            final dynamic nextPage = pagination['nextPage'];
            if (nextPage is num) {
              _recentOrdersPage = nextPage.toInt();
            } else {
              final int current =
                  (pagination['currentPage'] as num?)?.toInt() ?? 1;
              _recentOrdersPage = current + 1;
            }
          } else {
            _recentOrdersHasNext = false;
            _recentOrdersPage = 1;
          }
        } else {
          _recentOrdersHasNext = orders.length >= limit;
          _recentOrdersPage = _recentOrdersHasNext ? 2 : 1;
        }

        if (orders.length < limit) {
          _recentOrdersHasNext = false;
        }

        _recentOrdersLimit = limit;
      } else {
        recentOrdersPreviewError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load recent orders';
        recentOrdersPreview.clear();
        recentOrdersTotal.value = 0;
      }
    } catch (e) {
      recentOrdersPreviewError.value = e.toString();
      recentOrdersPreview.clear();
      recentOrdersTotal.value = 0;
    } finally {
      isRecentOrdersPreviewLoading.value = false;
    }
  }

  Map<String, int> statusColorConfig(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
      case 'processing':
        return {'color': 0xff2F7EEF, 'background': 0x1A2F7EEF};
      case 'shipped':
      case 'completed':
      case 'delivered':
        return {'color': 0xff12CC1E, 'background': 0x1A12CC1E};
      case 'cancelled':
      case 'canceled':
        return {'color': 0xffFF4D4F, 'background': 0x1AFF4D4F};
      default:
        return {'color': 0xff2F7EEF, 'background': 0x1A2F7EEF};
    }
  }

  String formatOrderDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final date = DateTime.parse(isoString).toLocal();
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      return isoString;
    }
  }

  String formatOrderAmount(double amount, String currency) {
    final int fractionDigits = amount.truncateToDouble() == amount ? 0 : 2;
    return '$currency ${amount.toStringAsFixed(fractionDigits)}';
  }

  String orderStatusLabel(String status) {
    if (status.isEmpty) return 'N/A';
    
    // Replace underscores with spaces and capitalize each word
    return status
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty 
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }

  /// method to load dashboard data
  void loadDashboardData() {
    // api calls would go here
    // for now using static data
  }

  /// method to handle withdraw action
  void onWithdrawPressed() {
    // handle withdraw functionality
    Get.snackbar('Withdraw', 'Withdraw functionality will be implemented');
  }

  /// method to handle view all actions
  void onViewAllPressed(String section) {
    if (section.toLowerCase() == 'best selling products') {
      if (bestSellingProducts.isEmpty && !isBestSellingLoading.value) {
        fetchBestSellingProducts(refresh: true);
      }
      Get.to(() => const SellerBestSellingProductsScreen());
      return;
    }

    if (section.toLowerCase() == 'marketing & promotion') {
      Get.to(() => const SellerAllPromotionsScreen());
      return;
    }

    if (section.toLowerCase() == 'inventory') {
      Get.to(() => const SellerAllInventoryScreen());
      return;
    }

    if (section.toLowerCase() == 'recent orders') {
      if (!Get.isRegistered<SellerRecentOrdersController>()) {
        Get.lazyPut(() => SellerRecentOrdersController(), fenix: true);
      } else {
        Get.find<SellerRecentOrdersController>().refreshRecentOrders();
      }
      Get.to(() => const SellerRecentOrdersScreen());
      return;
    }
  }

  /// method to handle order details navigation
  void onOrderDetailsPressed(RecentOrderModel order) {
    if (order.id.isEmpty) {
      Get.snackbar(
        'Order Details',
        'Order information is not available right now.',
      );
      return;
    }

    Get.to(() => OrderDetails(orderId: order.id));
  }

  Future<void> fetchBestSellingPreview() async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      bestSellingPreviewError.value = 'Missing seller identifier';
      bestSellingPreviewProducts.clear();
      return;
    }

    try {
      isBestSellingPreviewLoading.value = true;
      bestSellingPreviewError.value = '';

      final token = StorageService.token;
      final url = ApiConstant.sellerBestSellingProductsUrl(
        sellerId,
        page: 1,
        limit: 3,
      );

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final productMaps = _extractProductList(response.responseData);
        final products = productMaps
            .map(BestSellingProductModel.fromJson)
            .take(3)
            .toList();
        bestSellingPreviewProducts.assignAll(products);
        bestSellingTotal.value = _extractTotalCount(
          response.responseData,
          products.length,
        );
      } else {
        bestSellingPreviewError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load best selling products';
        bestSellingPreviewProducts.clear();
      }
    } catch (e) {
      bestSellingPreviewError.value = e.toString();
      bestSellingPreviewProducts.clear();
    } finally {
      isBestSellingPreviewLoading.value = false;
    }
  }

  Future<void> fetchBestSellingProducts({bool refresh = false}) async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      bestSellingError.value = 'Missing seller identifier';
      bestSellingProducts.clear();
      return;
    }

    if (refresh) {
      _bestSellingPage = 1;
      _bestSellingHasMore = true;
    } else if (!_bestSellingHasMore) {
      return;
    }

    final bool isInitialLoad = refresh || bestSellingProducts.isEmpty;

    try {
      if (isInitialLoad) {
        isBestSellingLoading.value = true;
      } else {
        isBestSellingFetchingMore.value = true;
      }
      bestSellingError.value = '';

      final token = StorageService.token;
      final url = ApiConstant.sellerBestSellingProductsUrl(
        sellerId,
        page: _bestSellingPage,
        limit: _bestSellingLimit,
      );

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final productMaps = _extractProductList(response.responseData);
        final products = productMaps
            .map(BestSellingProductModel.fromJson)
            .toList();

        if (refresh) {
          bestSellingProducts.assignAll(products);
        } else {
          bestSellingProducts.addAll(products);
        }

        bestSellingTotal.value = _extractTotalCount(
          response.responseData,
          bestSellingProducts.length,
        );

        final hasMore = _determineHasMore(
          response.responseData,
          products.length,
        );
        _bestSellingHasMore = hasMore;
        if (_bestSellingHasMore) {
          _bestSellingPage += 1;
        } else if (!refresh && products.isEmpty) {
          bestSellingProducts.refresh();
        }
      } else {
        bestSellingError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load best selling products';
        if (refresh) {
          bestSellingProducts.clear();
        }
        _bestSellingHasMore = false;
        bestSellingProducts.refresh();
      }
    } catch (e) {
      bestSellingError.value = e.toString();
      if (refresh) {
        bestSellingProducts.clear();
      }
    } finally {
      isBestSellingLoading.value = false;
      isBestSellingFetchingMore.value = false;
    }
  }

  Future<void> refreshBestSellingProducts() async {
    await fetchBestSellingProducts(refresh: true);
  }

  Future<void> loadMoreBestSellingProducts() async {
    if (isBestSellingFetchingMore.value || isBestSellingLoading.value) {
      return;
    }
    await fetchBestSellingProducts();
  }

  bool get hasMoreBestSellingProducts => _bestSellingHasMore;

  List<Map<String, dynamic>> _extractProductList(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final data = payload['data'];
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
    } else if (payload is List) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  bool _determineHasMore(dynamic payload, int fetchedCount) {
    if (payload is Map<String, dynamic>) {
      final pagination = payload['pagination'];
      if (pagination is Map<String, dynamic>) {
        if (pagination['hasNext'] is bool) {
          return pagination['hasNext'] as bool;
        }
        if (pagination['hasNextPage'] is bool) {
          return pagination['hasNextPage'] as bool;
        }
        if (pagination['nextPage'] != null) {
          return true;
        }
        final current = pagination['currentPage'] ?? pagination['page'];
        final totalPages = pagination['totalPages'];
        if (current is num && totalPages is num) {
          return current.toInt() < totalPages.toInt();
        }
      }
    }
    return fetchedCount >= _bestSellingLimit;
  }

  int _extractTotalCount(dynamic payload, int fallback) {
    if (payload is Map<String, dynamic>) {
      final pagination = payload['pagination'];
      if (pagination is Map<String, dynamic>) {
        final totalCandidate =
            pagination['totalItems'] ??
            pagination['totalProducts'] ??
            pagination['total'] ??
            pagination['totalCount'] ??
            pagination['totalOrders'];
        if (totalCandidate is num) {
          return totalCandidate.toInt();
        }
      }
    }
    return fallback;
  }

  Future<void> fetchMarketingPromotions() async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      promotionsError.value = 'Missing seller identifier';
      marketingPromotions.clear();
      promotions.clear();
      return;
    }

    try {
      isPromotionsLoading.value = true;
      promotionsError.value = '';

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
          marketingPromotions.assignAll(
            dataList
                .whereType<Map<String, dynamic>>()
                .map(MarketingPromotionModel.fromJson)
                .toList(),
          );

          // Update legacy promotions list for backward compatibility
          promotions.assignAll(
            marketingPromotions
                .map(
                  (promo) => {
                    'title': promo.promotionName,
                    'description': promo.discountText,
                    'details': '${promo.endDateText} . 123 Uses',
                    'status': promo.statusText,
                  },
                )
                .toList(),
          );
        } else {
          marketingPromotions.clear();
          promotions.clear();
        }
      } else {
        promotionsError.value = response.errorMessage;
        marketingPromotions.clear();
        promotions.clear();
      }
    } catch (e) {
      promotionsError.value = e.toString();
      marketingPromotions.clear();
      promotions.clear();
    } finally {
      isPromotionsLoading.value = false;
    }
  }

  Future<void> fetchInventoryStatus() async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      inventoryError.value = 'Missing seller identifier';
      inventoryStatusList.clear();
      inventoryItems.clear();
      return;
    }

    try {
      isInventoryLoading.value = true;
      inventoryError.value = '';

      final token = StorageService.token;
      final url = ApiConstant.sellerInventoryStatusUrl(sellerId);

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
          inventoryStatusList.assignAll(
            dataList
                .whereType<Map<String, dynamic>>()
                .map(InventoryStatusModel.fromJson)
                .toList(),
          );

          // Update legacy inventoryItems list for backward compatibility
          // Take only first 3 items for the home screen
          inventoryItems.assignAll(
            inventoryStatusList
                .take(3)
                .map(
                  (item) => {
                    'name': item.name,
                    'remaining': item.quantity,
                    'progress': item.progress,
                  },
                )
                .toList(),
          );
        } else {
          inventoryStatusList.clear();
          inventoryItems.clear();
        }
      } else {
        inventoryError.value = response.errorMessage;
        inventoryStatusList.clear();
        inventoryItems.clear();
      }
    } catch (e) {
      inventoryError.value = e.toString();
      inventoryStatusList.clear();
      inventoryItems.clear();
    } finally {
      isInventoryLoading.value = false;
    }
  }

  /// add or update promotion in local list after create/update operations
  void addOrUpdatePromotion(MarketingPromotionModel promotion) {
    final index = marketingPromotions.indexWhere(
      (element) => element.id == promotion.id,
    );
    final legacyItem = {
      'title': promotion.promotionName,
      'description': promotion.discountText,
      'details': '${promotion.endDateText} . 123 Uses',
      'status': promotion.statusText,
    };

    if (index >= 0) {
      marketingPromotions[index] = promotion;
      marketingPromotions.refresh();
      promotions[index] = legacyItem;
      promotions.refresh();
    } else {
      marketingPromotions.insert(0, promotion);
      promotions.insert(0, legacyItem);
    }
  }

  /// Fetch order status counts from API
  Future<void> fetchOrderStatusCounts() async {
    final sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      orderStatusError.value = 'Missing seller identifier';
      return;
    }

    try {
      isOrderStatusLoading.value = true;
      orderStatusError.value = '';

      final token = StorageService.token;
      final url = ApiConstant.sellerOrderStatusCountsUrl(sellerId);

      final response = await _networkCaller.getRequest(
        url,
        token: token != null ? 'Bearer $token' : null,
      );

      if (response.isSuccess && response.responseData is Map<String, dynamic>) {
        final Map<String, dynamic> payload = Map<String, dynamic>.from(
          response.responseData as Map,
        );
        final Map<String, dynamic>? data =
            payload['data'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(payload['data'] as Map)
            : null;

        if (data != null) {
          final counts = data['counts'] is Map<String, dynamic>
              ? Map<String, dynamic>.from(data['counts'] as Map)
              : <String, dynamic>{};

          newOrders.value =
              int.tryParse(counts['newOrders']?.toString() ?? '') ?? 0;
          processingOrders.value =
              int.tryParse(counts['processing']?.toString() ?? '') ?? 0;
          completedOrders.value =
              int.tryParse(counts['completed']?.toString() ?? '') ?? 0;

          newOrderPreviews.assignAll(_parseStatusOrders(data['newOrders']));
          processingOrderPreviews.assignAll(
            _parseStatusOrders(data['processingOrders']),
          );
          completedOrderPreviews.assignAll(
            _parseStatusOrders(data['completedOrders']),
          );
        } else {
          newOrderPreviews.clear();
          processingOrderPreviews.clear();
          completedOrderPreviews.clear();
        }
      } else {
        orderStatusError.value = response.errorMessage;
        newOrderPreviews.clear();
        processingOrderPreviews.clear();
        completedOrderPreviews.clear();
      }
    } catch (e) {
      orderStatusError.value = e.toString();
      newOrderPreviews.clear();
      processingOrderPreviews.clear();
      completedOrderPreviews.clear();
    } finally {
      isOrderStatusLoading.value = false;
    }
  }

  void refreshOrderStatusCounts() {
    fetchOrderStatusCounts();
  }

  List<OrderStatusPreviewModel> _parseStatusOrders(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map(OrderStatusPreviewModel.fromJson)
          .toList();
    }
    return <OrderStatusPreviewModel>[];
  }

  List<Map<String, dynamic>> _extractRecentOrdersList(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final data = payload['data'];
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
      if (data is Map<String, dynamic>) {
        final orders = data['orders'];
        if (orders is List) {
          return orders.whereType<Map<String, dynamic>>().toList();
        }
      }
    } else if (payload is List) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  int _extractRecentOrdersTotal(dynamic payload, int fallback) {
    if (payload is Map<String, dynamic>) {
      final pagination = payload['pagination'];
      if (pagination is Map<String, dynamic>) {
        final totalCandidate =
            pagination['totalOrders'] ??
            pagination['totalItems'] ??
            pagination['total'] ??
            pagination['totalCount'];
        if (totalCandidate is num) {
          return totalCandidate.toInt();
        }
      }
    }
    return fallback;
  }

  Map<String, dynamic>? _extractRecentOrdersPagination(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final pagination = payload['pagination'];
      if (pagination is Map<String, dynamic>) {
        return Map<String, dynamic>.from(pagination);
      }
    }
    return null;
  }

  void navigateToOrdersByStatus(OrderStatus status) {
    final OrderHomeController orderController =
        Get.isRegistered<OrderHomeController>()
        ? Get.find<OrderHomeController>()
        : Get.put(OrderHomeController());
    orderController.setStatus(status);
    Get.to(() => SellerOrderHome());
  }
}
