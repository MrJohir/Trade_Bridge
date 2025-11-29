import 'package:get/get.dart';
import 'package:hamdann71/core/services/order_repository.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:intl/intl.dart';

class OrderController extends GetxController {
  static OrderController get instance => Get.find<OrderController>();

  final RxList<Map<String, dynamic>> currentOrders =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> previousOrders =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      await loadCurrentOrders();
      await loadPreviousOrders();
    } catch (error) {
      AppLoggerHelper.error('Error loading orders: $error');
      Get.snackbar('Error', 'Failed to load orders');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCurrentOrders() async {
    try {
      final response = await OrderRepository.instance.getCurrentOrders();

      if (response.isSuccess && response.responseData != null) {
        final Map<String, dynamic> responseMap = response.responseData;

        if (responseMap['success'] == true && responseMap['data'] != null) {
          final List<dynamic> ordersData = responseMap['data'];

          final List<Map<String, dynamic>> transformedOrders = ordersData.map((
            orderData,
          ) {
            return transformApiOrderToDisplayFormat(orderData);
          }).toList();

          currentOrders.assignAll(transformedOrders);
          AppLoggerHelper.info('Loaded ${currentOrders.length} current orders');
        } else {
          currentOrders.clear();
        }
      } else {
        currentOrders.clear();
        if (response.statusCode == 401) {
          Get.snackbar('Authentication Error', 'Please login again');
        } else {
          Get.snackbar('Error', 'Failed to load current orders');
        }
      }
    } catch (error) {
      AppLoggerHelper.error('Error in loadCurrentOrders: $error');
      currentOrders.clear();
    }
  }

  Map<String, dynamic> transformApiOrderToDisplayFormat(
    Map<String, dynamic> apiOrder,
  ) {
    String status = formatOrderStatus(apiOrder['status'] ?? 'placed');
    Map<String, String> statusColors = getStatusColors(status);

    // Get the appropriate date based on status
    String placedDate = getStatusDate(apiOrder);

    List<Map<String, dynamic>> transformedItems = [];
    if (apiOrder['items'] != null) {
      transformedItems = (apiOrder['items'] as List).map((item) {
        // New API returns productId as an object with name. Fallbacks kept for backwards compatibility.
        final product = item['productId'];
        final productName = product is Map
            ? (product['name'] ?? product['_id'] ?? 'Product Item')
            : (item['name'] ?? 'Product Item');

        return {
          'imageUrl': item['image'] ?? '',
          'title': productName,
          'quantity': item['quantity'] ?? 1,
          'price': '${item['price'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
        };
      }).toList();
    }

    final shippingAddress = apiOrder['shippingAddress'];
    String addressString = '';
    if (shippingAddress != null) {
      addressString =
          '${shippingAddress['addressLine1'] ?? ''}'
          '${shippingAddress['addressLine2'] != null ? ', ${shippingAddress['addressLine2']}' : ''}'
          ', ${shippingAddress['city'] ?? ''}'
          ', ${shippingAddress['postalCode'] ?? ''}'
          ', ${shippingAddress['country'] ?? ''}';
    }

    return {
      'id': apiOrder['_id'] ?? '',
      'orderId': apiOrder['orderNumber'] ?? '#Unknown',
      'placedDate': placedDate,
      'status': status,
      'statusColor': statusColors['color'],
      'statusBgColor': statusColors['bgColor'],
      'items': transformedItems,
      'totalAmount':
          '${apiOrder['totalAmount'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'subtotal':
          '${apiOrder['subtotal'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'shipping':
          '${apiOrder['shippingCost'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'tax': '${apiOrder['tax'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'deliveryAddress': {
        'name': shippingAddress?['fullName'] ?? 'Unknown',
        'address': addressString,
      },
      'shippingDetails': {
        'carrier': 'Standard Delivery',
        'trackingNumber':
            '#${apiOrder['orderNumber']?.split('-').last ?? 'Unknown'}',
        'deliveryDate': getEstimatedDeliveryDate(apiOrder),
      },
    };
  }

  /// -- Get status date based on current order status
  String getStatusDate(Map<String, dynamic> order) {
    final statusDates = order['statusDates'];
    final status = order['status']?.toString().toLowerCase();

    if (statusDates != null) {
      switch (status) {
        case 'delivered':
          return formatDate(statusDates['deliveredAt'] ?? order['createdAt']);
        case 'cancelled':
          return formatDate(statusDates['cancelledAt'] ?? order['createdAt']);
        case 'out_for_delivery':
          return formatDate(
            statusDates['outForDeliveryAt'] ?? order['createdAt'],
          );
        case 'shipped':
          return formatDate(statusDates['shippedAt'] ?? order['createdAt']);
        case 'payment_processed':
          return formatDate(
            statusDates['paymentProcessedAt'] ?? order['createdAt'],
          );
        default:
          return formatDate(statusDates['placedAt'] ?? order['createdAt']);
      }
    }

    return formatDate(order['createdAt']);
  }

  String formatOrderStatus(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return 'Order Placed';
      case 'payment_processed':
        return 'Payment Processed';
      case 'shipped':
        return 'Shipped';
      case 'out_for_delivery':
        return 'Out For Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Order Placed';
    }
  }

  Map<String, String> getStatusColors(String status) {
    switch (status) {
      case 'Order Placed':
        return {'color': '#FF9500', 'bgColor': '#FFF8E1'};
      case 'Payment Processed':
        return {'color': '#2196F3', 'bgColor': '#E3F2FD'};
      case 'Shipped':
        return {'color': '#9C27B0', 'bgColor': '#F3E5F5'};
      case 'Out For Delivery':
        return {'color': '#0C4651', 'bgColor': '#E7EDEE'};
      case 'Delivered':
        return {'color': '#6B8E23', 'bgColor': '#FDFFEA'};
      case 'Cancelled':
        return {'color': '#E53340', 'bgColor': '#FFEBEE'};
      default:
        return {'color': '#FF9500', 'bgColor': '#FFF8E1'};
    }
  }

  String formatDate(String? dateString) {
    if (dateString == null) return 'Unknown date';
    try {
      final DateTime date = DateTime.parse(dateString);
      return DateFormat('MMMM dd, yyyy').format(date);
    } catch (e) {
      return 'Unknown date';
    }
  }

  String getEstimatedDeliveryDate(Map<String, dynamic> order) {
    try {
      final placedDate = DateTime.parse(
        order['createdAt'] ?? order['statusDates']?['placedAt'],
      );
      final estimatedDate = placedDate.add(const Duration(days: 6));
      return DateFormat('dd MMM, yyyy').format(estimatedDate);
    } catch (e) {
      return 'Estimated delivery';
    }
  }

  /// -- Load Previous Orders from API
  Future<void> loadPreviousOrders() async {
    try {
      final response = await OrderRepository.instance.getPreviousOrders();

      if (response.isSuccess && response.responseData != null) {
        final Map<String, dynamic> responseMap = response.responseData;

        if (responseMap['success'] == true && responseMap['data'] != null) {
          final List<dynamic> ordersData = responseMap['data'];

          final List<Map<String, dynamic>> transformedOrders = ordersData.map((
            orderData,
          ) {
            return transformApiOrderToPreviousDisplayFormat(orderData);
          }).toList();

          previousOrders.assignAll(transformedOrders);
          AppLoggerHelper.info(
            'Loaded ${previousOrders.length} previous orders',
          );
        } else {
          previousOrders.clear();
        }
      } else {
        previousOrders.clear();
        if (response.statusCode == 401) {
          Get.snackbar('Authentication Error', 'Please login again');
        } else {
          Get.snackbar('Error', 'Failed to load previous orders');
        }
      }
    } catch (error) {
      AppLoggerHelper.error('Error in loadPreviousOrders: $error');
      previousOrders.clear();
    }
  }

  /// -- Transform API response to previous order display format
  Map<String, dynamic> transformApiOrderToPreviousDisplayFormat(
    Map<String, dynamic> apiOrder,
  ) {
    String status = formatOrderStatus(apiOrder['status'] ?? 'delivered');
    Map<String, String> statusColors = getStatusColors(status);

    // Format different dates based on status
    String? deliveredDate;
    String? cancelledDate;
    String placedDate = formatDate(apiOrder['createdAt']);

    if (status == 'Delivered') {
      deliveredDate = formatDate(
        apiOrder['statusDates']?['deliveredAt'] ?? apiOrder['createdAt'],
      );
    } else if (status == 'Cancelled') {
      cancelledDate = formatDate(
        apiOrder['statusDates']?['cancelledAt'] ?? apiOrder['createdAt'],
      );
    }

    // Create item summary
    String itemSummary = '';
    if (apiOrder['items'] != null && (apiOrder['items'] as List).isNotEmpty) {
      final items = apiOrder['items'] as List;
      if (items.length == 1) {
        itemSummary =
            '1 Item: ${items[0]['productId']?['name'] ?? 'Product Item'}';
      } else {
        itemSummary =
            '${items.length} Items: ${items.map((item) => item['productId']?['name'] ?? 'Product Item').join(', ')}';
      }
    } else {
      itemSummary = 'No items';
    }

    // Transform items for detail view
    List<Map<String, dynamic>> transformedItems = [];
    if (apiOrder['items'] != null) {
      transformedItems = (apiOrder['items'] as List).map((item) {
        return {
          'imageUrl': item['image'] ?? 'assets/images/tshirt.png',
          'title': item['productId']['name'] ?? 'Product Item-1',
          'quantity': item['quantity'] ?? 1,
          'price': '${item['price'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
        };
      }).toList();
    }

    // Create shipping address string
    final shippingAddress = apiOrder['shippingAddress'];
    String addressString = '';
    if (shippingAddress != null) {
      addressString =
          '${shippingAddress['addressLine1'] ?? ''}, ${shippingAddress['city'] ?? ''}, ${shippingAddress['country'] ?? ''}';
    }

    return {
      'id': apiOrder['_id'] ?? '',
      'orderId': apiOrder['orderNumber'] ?? '#Unknown',
      'placedDate': placedDate,
      'deliveredDate': deliveredDate,
      'cancelledDate': cancelledDate,
      'status': status,
      'statusColor': statusColors['color'],
      'statusBgColor': statusColors['bgColor'],
      'itemSummary': itemSummary,
      'totalAmount':
          '${apiOrder['totalAmount'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'items': transformedItems,
      'subtotal':
          '${apiOrder['subtotal'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'shipping':
          '${apiOrder['shippingCost'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'tax': '${apiOrder['tax'] ?? 0} ${apiOrder['currency'] ?? 'BDT'}',
      'deliveryAddress': {
        'name': shippingAddress?['fullName'] ?? 'Unknown',
        'address': addressString,
      },
      'shippingDetails': {
        'carrier': 'Standard Delivery',
        'trackingNumber':
            '#${apiOrder['orderNumber']?.split('-').last ?? 'Unknown'}',
        'deliveryDate': deliveredDate ?? placedDate,
      },
      'refundStatus': status == 'Cancelled' ? 'Refund Processing' : null,
      'refundLabel': status == 'Cancelled' ? 'Refunded' : null,
    };
  }

  void showOrderDetails(Map<String, dynamic> order) {
    // Get.snackbar('Order Details', 'Feature coming soon');
  }

  Future<void> reorderItems(String orderId) async {
    // Get.snackbar('Reorder', 'Feature coming soon');
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }
}
