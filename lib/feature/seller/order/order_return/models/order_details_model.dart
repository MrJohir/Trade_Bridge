/// Aggregated order + refund request data for the seller return flow
class OrderDetailsModel {
  final String orderId;
  final String orderNumber;
  final String? productName;
  final String? productImage;
  final double? price;
  final String currency;
  final int? quantity;
  final String status;
  final String? orderDate;
  final String? reasonForRefund;
  final String? description;
  final List<String> refundImages;
  final double? refundAmount;
  final String? preferredResolution;
  final bool? isAccepted;
  final bool? isRejected;
  final String? rejectionReason;
  final String? refundRequestId;
  final DateTime? requestedAt;
  final DateTime? updatedAt;

  const OrderDetailsModel({
    required this.orderId,
    required this.orderNumber,
    required this.currency,
    required this.status,
    this.productName,
    this.productImage,
    this.price,
    this.quantity,
    this.orderDate,
    this.reasonForRefund,
    this.description,
    this.refundImages = const [],
    this.refundAmount,
    this.preferredResolution,
    this.isAccepted,
    this.isRejected,
    this.rejectionReason,
    this.refundRequestId,
    this.requestedAt,
    this.updatedAt,
  });

  OrderDetailsModel copyWith({
    String? reasonForRefund,
    String? description,
    List<String>? refundImages,
    double? refundAmount,
    String? preferredResolution,
    bool? isAccepted,
    bool? isRejected,
    String? rejectionReason,
    String? refundRequestId,
    DateTime? requestedAt,
    DateTime? updatedAt,
  }) {
    return OrderDetailsModel(
      orderId: orderId,
      orderNumber: orderNumber,
      currency: currency,
      status: status,
      productName: productName,
      productImage: productImage,
      price: price,
      quantity: quantity,
      orderDate: orderDate,
      reasonForRefund: reasonForRefund ?? this.reasonForRefund,
      description: description ?? this.description,
      refundImages: refundImages ?? this.refundImages,
      refundAmount: refundAmount ?? this.refundAmount,
      preferredResolution: preferredResolution ?? this.preferredResolution,
      isAccepted: isAccepted ?? this.isAccepted,
      isRejected: isRejected ?? this.isRejected,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      refundRequestId: refundRequestId ?? this.refundRequestId,
      requestedAt: requestedAt ?? this.requestedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
