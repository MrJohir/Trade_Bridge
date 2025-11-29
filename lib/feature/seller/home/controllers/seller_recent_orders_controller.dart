import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/feature/seller/home/models/recent_order_model.dart';
import 'package:hamdann71/feature/seller/order/order_details/view/screen/order_details.dart';

class SellerRecentOrdersController extends GetxController {
  SellerRecentOrdersController() : _networkCaller = NetworkCaller();

  final NetworkCaller _networkCaller;

  final RxList<RecentOrderModel> recentOrders = <RecentOrderModel>[].obs;
  final RxBool isRecentOrdersLoading = false.obs;
  final RxBool isRecentOrdersFetchingMore = false.obs;
  final RxString recentOrdersError = ''.obs;
  final RxInt recentOrdersTotal = 0.obs;

  bool _hasMore = true;
  int _page = 1;

  bool get hasMoreRecentOrders => _hasMore;

  @override
  void onInit() {
    super.onInit();
    fetchRecentOrders(reset: true);
  }

  Future<void> fetchRecentOrders({bool reset = false}) async {
    final sellerId = StorageService.userId;
    final token = StorageService.token;

    if (sellerId == null || sellerId.isEmpty) {
      recentOrdersError.value = 'Missing seller identifier';
      recentOrders.clear();
      recentOrdersTotal.value = 0;
      _hasMore = false;
      return;
    }

    if (reset) {
      _page = 1;
      _hasMore = true;
      recentOrdersError.value = '';
      recentOrders.clear();
      recentOrdersTotal.value = 0;
    } else if (!_hasMore) {
      return;
    }

    final int currentPage = _page;
    final bool isInitialLoad = currentPage == 1 && recentOrders.isEmpty;

    try {
      if (isInitialLoad) {
        isRecentOrdersLoading.value = true;
      } else {
        isRecentOrdersFetchingMore.value = true;
      }
      recentOrdersError.value = '';

      final response = await _networkCaller.getRequest(
        ApiConstant.sellerRecentOrdersUrl(sellerId, page: currentPage),
        token: token != null && token.isNotEmpty ? 'Bearer $token' : null,
      );

      if (response.isSuccess) {
        final orderMaps = _extractRecentOrdersList(response.responseData);
        final orders = orderMaps.map(RecentOrderModel.fromJson).toList();

        if (currentPage == 1) {
          recentOrders.assignAll(orders);
        } else {
          recentOrders.addAll(orders);
        }

        recentOrdersTotal.value = _extractRecentOrdersTotal(
          response.responseData,
          recentOrders.length,
        );

        final pagination = _extractRecentOrdersPagination(
          response.responseData,
        );
        if (pagination != null) {
          final int current =
              (pagination['currentPage'] as num?)?.toInt() ?? currentPage;
          final int totalPages =
              (pagination['totalPages'] as num?)?.toInt() ?? current;
          final bool hasNext =
              pagination['hasNext'] == true ||
              pagination['hasNextPage'] == true ||
              (pagination['nextPage'] != null) ||
              current < totalPages;

          _hasMore = hasNext;
          _page = hasNext ? current + 1 : current;
        } else {
          _hasMore = orders.isNotEmpty;
          _page = _hasMore ? currentPage + 1 : currentPage;
        }

        if (orders.isEmpty) {
          _hasMore = false;
        }
      } else {
        final String message = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load recent orders';

        if (currentPage == 1) {
          recentOrdersError.value = message;
          recentOrders.clear();
          recentOrdersTotal.value = 0;
        }
        _hasMore = false;
      }
    } catch (e) {
      if (currentPage == 1) {
        recentOrdersError.value = e.toString();
        recentOrders.clear();
        recentOrdersTotal.value = 0;
      }
      _hasMore = false;
    } finally {
      if (isInitialLoad) {
        isRecentOrdersLoading.value = false;
      } else {
        isRecentOrdersFetchingMore.value = false;
      }
    }
  }

  Future<void> refreshRecentOrders() async {
    await fetchRecentOrders(reset: true);
  }

  Future<void> loadMoreRecentOrders() async {
    if (isRecentOrdersFetchingMore.value ||
        isRecentOrdersLoading.value ||
        !_hasMore) {
      return;
    }
    await fetchRecentOrders();
  }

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
}
