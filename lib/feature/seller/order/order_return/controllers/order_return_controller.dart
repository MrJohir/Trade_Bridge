import 'package:get/get.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/order/order_details/model/seller_order_details_model.dart';

import '../models/order_details_model.dart';
import '../models/refund_request_model.dart';

/// Controller for order return details screen
/// Loads refund request information and handles seller actions
class OrderReturnController extends GetxController {
  OrderReturnController({required this.orderId, required this.orderSummary});

  final String orderId;
  final SellerOrderDetailsModel orderSummary;
  final NetworkCaller _networkCaller = NetworkCaller();

  final Rx<OrderDetailsModel?> orderDetails = Rx<OrderDetailsModel?>(null);
  final Rx<RefundRequestModel?> refundRequest = Rx<RefundRequestModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isProcessingAction = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    orderDetails.value = _buildOrderDetails(orderSummary);
    fetchRefundRequest();
  }

  OrderDetailsModel _buildOrderDetails(SellerOrderDetailsModel order) {
    final SellerOrderItem? firstItem = order.items.isNotEmpty
        ? order.items.first
        : null;
    final currency = order.currency.isNotEmpty ? order.currency : 'AED';

    String? productName = firstItem?.productName;
    if (productName == null || productName.trim().isEmpty) {
      productName = firstItem?.productId != null
          ? 'Product ${firstItem!.productId}'
          : 'Ordered Item';
    }

    final formattedStatus = order.status
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty 
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');

    return OrderDetailsModel(
      orderId: order.id,
      orderNumber: order.orderNumber,
      currency: currency,
      status: formattedStatus.isNotEmpty ? formattedStatus : order.status,
      productName: productName,
      productImage: firstItem?.image,
      price: firstItem?.price,
      quantity: firstItem?.quantity,
      orderDate: _formatDate(order.createdAt),
      refundAmount: order.totalAmount,
    );
  }

  Future<void> fetchRefundRequest() async {
    isLoading.value = true;
    errorMessage.value = '';

    final response = await _networkCaller.getRequest(
      ApiConstant.refundRequestDetailsUrl(orderId),
    );

    if (response.isSuccess && response.responseData is Map) {
      try {
        final Map<String, dynamic> data = Map<String, dynamic>.from(
          response.responseData as Map,
        );
        final dynamic payload = data['data'] ?? data;
        if (payload is Map<String, dynamic>) {
          final RefundRequestModel model = RefundRequestModel.fromJson(payload);
          refundRequest.value = model;
          orderDetails.value = orderDetails.value?.copyWith(
            reasonForRefund: model.refundReason,
            description: model.describeIssue,
            refundImages: model.productImages,
            preferredResolution: model.preferredResolution,
            isAccepted: model.isAccepted,
            isRejected: model.isRejected,
            rejectionReason: model.rejectionReason,
            refundRequestId: model.id,
            requestedAt: model.createdAt,
            updatedAt: model.updatedAt,
          );
        } else {
          errorMessage.value = 'Refund request data not found';
        }
      } catch (error) {
        AppLoggerHelper.error('Failed to parse refund request', error);
        errorMessage.value = 'Failed to parse refund request details';
      }
    } else {
      errorMessage.value = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to load refund request details';
    }

    isLoading.value = false;
  }

  Future<void> acceptRefund() async {
    await _updateRefundStatus(isAcceptAction: true);
  }

  Future<void> declineRefund(String rejectionReason) async {
    await _updateRefundStatus(
      isAcceptAction: false,
      rejectionReason: rejectionReason,
    );
  }

  /// Process Stripe refund after accept confirmation
  Future<bool> processStripeRefund() async {
    if (orderId.isEmpty) {
      errorMessage.value = 'Order ID is missing.';
      return false;
    }

    errorMessage.value = '';

    final response = await _networkCaller.postRequest(
      ApiConstant.stripeRefundUrl,
      body: {
        'orderId': orderId,
      },
    );

    if (response.isSuccess) {
      return true;
    } else {
      errorMessage.value = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to process Stripe refund';
      return false;
    }
  }

  Future<void> _updateRefundStatus({
    required bool isAcceptAction,
    String? rejectionReason,
  }) async {
    if (isProcessingAction.value) return;

    if (orderId.isEmpty) {
      errorMessage.value = 'Order ID is missing.';
      return;
    }

    if (!isAcceptAction && (rejectionReason == null || rejectionReason.trim().isEmpty)) {
      errorMessage.value = 'Please provide a reason for rejecting the refund request.';
      return;
    }

    isProcessingAction.value = true;
    errorMessage.value = '';

    final String url = isAcceptAction
        ? ApiConstant.acceptRefundRequestUrl(orderId)
        : ApiConstant.declineRefundRequestUrl(orderId);

    final response = await _networkCaller.patchRequest(
      url,
      body: isAcceptAction
          ? {
              'orderId': orderId,
            }
          : {
              'rejectionReason': rejectionReason,
            },
    );

    if (response.isSuccess) {
      await fetchRefundRequest();
    } else {
      errorMessage.value = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to update refund request';
    }

    isProcessingAction.value = false;
  }

  String formatAmount(double? amount) {
    if (amount == null) return '--';
    return amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
  }

  String? get resolutionLabel => orderDetails.value?.preferredResolution;

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
