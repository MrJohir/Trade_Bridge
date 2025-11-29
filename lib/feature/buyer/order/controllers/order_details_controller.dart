import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/order/model/buyer_order_details_model.dart';
import 'package:hamdann71/feature/buyer/request_and_refund/views/screen/request_refund_screen.dart';
import 'package:hamdann71/routes/app_routes.dart';

class OrderDetailsController extends GetxController {
  static OrderDetailsController get instance =>
      Get.find<OrderDetailsController>();

  // Loading state
  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  // Order details data
  final Rxn<BuyerOrderDetailsModel> _orderDetails =
      Rxn<BuyerOrderDetailsModel>();
  BuyerOrderDetailsModel? get orderDetails => _orderDetails.value;

  // Error handling
  final RxString _errorMessage = ''.obs;
  String get errorMessage => _errorMessage.value;

  // Current order ID
  String? _currentOrderId;

  @override
  void onInit() {
    super.onInit();
    AppLoggerHelper.info('OrderDetailsController initialized');
  }

  /// Initialize with order ID and fetch details
  Future<void> initializeWithOrderId(String orderId) async {
    AppLoggerHelper.info(
      'Initializing OrderDetailsController with orderId: $orderId',
    );
    _currentOrderId = orderId;
    await fetchOrderDetails(orderId);
  }

  /// Fetch order details from API
  Future<void> fetchOrderDetails(String orderId) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      // EasyLoading.show(status: 'Loading order details...');

      AppLoggerHelper.info('Fetching order details for orderId: $orderId');

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.buyerOrderDetailsUrl(orderId),
      );

      if (response.isSuccess && response.responseData != null) {
        final orderData = response.responseData['data'];
        if (orderData != null) {
          _orderDetails.value = BuyerOrderDetailsModel.fromJson(orderData);
          AppLoggerHelper.info('Order details loaded successfully');
        } else {
          _errorMessage.value = 'No order data found';
          AppLoggerHelper.error('No order data in response');
          EasyLoading.showError('No order data found');
        }
      } else {
        _errorMessage.value = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch order details: ${response.errorMessage}',
        );
        EasyLoading.showError(_errorMessage.value);
      }
    } catch (error) {
      _errorMessage.value = 'Failed to load order details';
      AppLoggerHelper.error('Error fetching order details: $error');
      EasyLoading.showError('Failed to load order details');
    } finally {
      _isLoading.value = false;
      EasyLoading.dismiss();
    }
  }

  /// Check if cancel order is enabled based on status
  bool get canCancelOrder {
    return orderDetails?.status == 'placed';
  }

  /// Check if request refund is enabled based on status
  bool get canRequestRefund {
    return orderDetails?.status == 'delivered';
  }

  /// Cancel order
  Future<void> cancelOrder() async {
    if (!canCancelOrder) {
      EasyLoading.showError('Order cannot be cancelled at this stage');
      return;
    }

    if (_currentOrderId == null) {
      EasyLoading.showError('Order ID not found');
      return;
    }

    try {
      // EasyLoading.show(status: 'Cancelling order...');
      AppLoggerHelper.info('Cancelling order: $_currentOrderId');

      final ResponseData response = await NetworkCaller().putRequest(
        ApiConstant.cancelOrderUrl(_currentOrderId!),
        body: {'status': 'cancelled'},
      );

      if (response.isSuccess) {
        // EasyLoading.showSuccess('Order cancelled successfully');
        AppLoggerHelper.info('Order $_currentOrderId cancelled successfully');

        // Refresh order details to get updated status
        await fetchOrderDetails(_currentOrderId!);
      } else {
        AppLoggerHelper.error(
          'Failed to cancel order: ${response.errorMessage}',
        );
        EasyLoading.showError(response.errorMessage);
      }
    } catch (error) {
      AppLoggerHelper.error('Error cancelling order: $error');
      EasyLoading.showError('Failed to cancel order');
    }
  }

  /// Navigate to request refund screen
  void navigateToRequestRefund() {
    if (!canRequestRefund) {
      EasyLoading.showError(
        'Refund can only be requested for delivered orders',
      );
      return;
    }

    Get.to(
      () => RequestRefundScreen(
        orderDetails: orderDetails!,
        orderId: _currentOrderId!,
      ),
    );
  }

  /// Navigate to contact support screen
  void navigateToContactSupport() {
    Get.toNamed(AppRoute.getContactSupport());
  }

  /// Get order status display text
  String getStatusDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return 'Order placed';
      case 'payment_processed':
        return 'Payment Processed';
      case 'out_for_delivery':
        return 'Out For Delivery';
      case 'delivered':
        return 'Delivered';
      default:
        return status;
    }
  }

  /// Get order status progress level (0-3)
  int getStatusProgressLevel(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return 0;
      case 'payment_processed':
        return 1;
      case 'out_for_delivery':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 0;
    }
  }

  /// Check if status is active/completed
  bool isStatusActive(String checkStatus, String currentStatus) {
    final checkLevel = getStatusProgressLevel(checkStatus);
    final currentLevel = getStatusProgressLevel(currentStatus);
    return checkLevel <= currentLevel;
  }

  /// Format date string for display
  String formatDate(String dateString) {
    try {
      final DateTime date = DateTime.parse(dateString);
      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return '${date.day} ${months[date.month - 1]}, ${date.year}';
    } catch (e) {
      AppLoggerHelper.error('Error formatting date: $e');
      return dateString;
    }
  }

  /// Get formatted date for a specific status
  String? getFormattedStatusDate(String status) {
    final dateString = orderDetails?.statusDates.getDateForStatus(status);
    if (dateString == null || dateString.isEmpty) return null;
    return formatDate(dateString);
  }

  /// Check if a status has been completed (has a date)
  bool isStatusCompleted(String status) {
    return orderDetails?.statusDates.hasStatusDate(status) ?? false;
  }

  /// Refresh order details
  Future<void> refreshOrderDetails() async {
    if (_currentOrderId != null) {
      await fetchOrderDetails(_currentOrderId!);
    }
  }
}
