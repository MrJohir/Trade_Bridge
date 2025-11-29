import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/order/order_home/model/seller_order_model.dart';

enum OrderStatus { pending, returns, delivered, cancelled }

class OrderHomeController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  // default selected status
  var selectedStatus = OrderStatus.pending.obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  final orders = <SellerOrderModel>[].obs;
  final searchQuery = ''.obs;
  final totalOrders = 0.obs;
  final pendingOrders = 0.obs;
  final totalSales = 0.0.obs;
  final returnedOrders = 0.obs;
  final TextEditingController searchTextController = TextEditingController();

  final List<SellerOrderModel> _allOrders = <SellerOrderModel>[];

  final Map<OrderStatus, List<String>> _statusFilters = {
    OrderStatus.pending: ['placed'],
    OrderStatus.returns: ['return_requested', 'returned', 'return'],
    OrderStatus.delivered: ['delivered', 'completed'],
    OrderStatus.cancelled: ['cancelled'],
  };

  void setStatus(OrderStatus status) {
    selectedStatus.value = status;
    fetchOrders();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    _applySearchFilter();
  }

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  Future<void> fetchInitialData() async {
    await Future.wait([fetchOrderStats(), fetchOrders()]);
  }

  Future<void> fetchOrderStats() async {
    final String? sellerId = StorageService.userId;
    if (sellerId == null || sellerId.isEmpty) {
      totalOrders.value = 0;
      pendingOrders.value = 0;
      totalSales.value = 0;
      returnedOrders.value = 0;
      return;
    }

    final String url = ApiConstant.sellerOrderStatsUrl(sellerId);
    final statsResponse = await _networkCaller.getRequest(url);

    if (statsResponse.isSuccess && statsResponse.responseData is Map) {
      try {
        final Map<String, dynamic> dataMap = Map<String, dynamic>.from(
          statsResponse.responseData as Map,
        );
        final Map<String, dynamic>? data =
            dataMap['data'] as Map<String, dynamic>?;

        totalOrders.value = data?['totalOrders'] is int
            ? data!['totalOrders'] as int
            : int.tryParse(data?['totalOrders']?.toString() ?? '') ?? 0;
        pendingOrders.value = data?['pendingOrders'] is int
            ? data!['pendingOrders'] as int
            : int.tryParse(data?['pendingOrders']?.toString() ?? '') ?? 0;
        returnedOrders.value = data?['returnedOrders'] is int
            ? data!['returnedOrders'] as int
            : int.tryParse(data?['returnedOrders']?.toString() ?? '') ?? 0;
        totalSales.value = data?['totalSales'] is num
            ? (data!['totalSales'] as num).toDouble()
            : double.tryParse(data?['totalSales']?.toString() ?? '') ?? 0;
      } catch (_) {
        totalOrders.value = 0;
        pendingOrders.value = 0;
        returnedOrders.value = 0;
        totalSales.value = 0;
      }
    } else {
      totalOrders.value = 0;
      pendingOrders.value = 0;
      totalSales.value = 0;
      returnedOrders.value = 0;
    }
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    errorMessage.value = '';

    final String? sellerId = StorageService.userId;
    final String? token = StorageService.token;
    if (sellerId == null || sellerId.isEmpty) {
      errorMessage.value = 'Seller information missing. Please log in again.';
      orders.clear();
      isLoading.value = false;
      return;
    }

    final List<String> filters =
        _statusFilters[selectedStatus.value] ?? const ['placed'];
    final Map<String, SellerOrderModel> combined = {};
    String? failureMessage;

    for (final status in filters) {
      try {
        final fetched = await _fetchOrdersForStatus(
          sellerId: sellerId,
          token: token,
          status: status,
        );
        for (final order in fetched) {
          combined[order.id] = order;
        }
      } catch (error) {
        failureMessage ??= error.toString().replaceFirst('Exception: ', '');
      }
    }

    if (combined.isEmpty) {
      orders.clear();
      _allOrders.clear();
      errorMessage.value = failureMessage ?? '';
    } else {
      final sortedOrders = combined.values.toList()
        ..sort(
          (a, b) {
            final DateTime aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final DateTime bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return bDate.compareTo(aDate);
          },
        );
      _allOrders
        ..clear()
        ..addAll(sortedOrders);
      errorMessage.value = '';
      _applySearchFilter();
    }

    isLoading.value = false;
  }

  Future<List<SellerOrderModel>> _fetchOrdersForStatus({
    required String sellerId,
    String? token,
    required String status,
  }) async {
    final String url = ApiConstant.sellerOrdersUrl(sellerId);
    final response = await _networkCaller.getRequest(
      url,
      queryParams: {'status': status, 'limit': '50'},
      token: token != null ? 'Bearer $token' : null,
    );

    if (!response.isSuccess ||
        response.responseData is! Map<String, dynamic>) {
      final message = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to load orders';
      throw Exception(message);
    }

    try {
      final Map<String, dynamic> responseMap = Map<String, dynamic>.from(
        response.responseData as Map,
      );
      final dynamic data = responseMap['data'];
      final List<dynamic>? ordersJson = data is Map<String, dynamic>
          ? data['orders'] as List<dynamic>?
          : null;

      if (ordersJson == null) return const [];

      return ordersJson
          .map(
            (order) => SellerOrderModel.fromJson(
              Map<String, dynamic>.from(order as Map),
            ),
          )
          .toList();
    } catch (_) {
      throw Exception('Failed to parse orders');
    }
  }

  void _applySearchFilter() {
    final query = searchQuery.value.trim().toLowerCase();

    if (_allOrders.isEmpty) {
      orders.clear();
      return;
    }

    if (query.isEmpty) {
      orders.assignAll(_allOrders);
      return;
    }

    final filtered = _allOrders.where((order) {
      final orderNumber = order.orderNumber.toLowerCase();
      final customerName = order.customerName.toLowerCase();
      final customerEmail = order.customerEmail.toLowerCase();
      final status = order.status.toLowerCase();
      final id = order.id.toLowerCase();

      return orderNumber.contains(query) ||
          customerName.contains(query) ||
          customerEmail.contains(query) ||
          status.contains(query) ||
          id.contains(query);
    }).toList();

    orders.assignAll(filtered);
  }
}
