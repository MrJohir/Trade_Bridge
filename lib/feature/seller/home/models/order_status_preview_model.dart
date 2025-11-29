class OrderStatusPreviewModel {
  const OrderStatusPreviewModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.createdAt,
    required this.totalAmount,
    required this.currency,
    required this.primaryImage,
    required this.quantity,
    required this.price,
  });

  final String id;
  final String orderNumber;
  final String status;
  final DateTime? createdAt;
  final double totalAmount;
  final String currency;
  final String primaryImage;
  final int quantity;
  final double price;

  factory OrderStatusPreviewModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic>? items = json['items'] as List<dynamic>?;
    final Map<String, dynamic>? primaryItem =
        items != null && items.isNotEmpty && items.first is Map<String, dynamic>
        ? Map<String, dynamic>.from(items.first as Map)
        : null;

    return OrderStatusPreviewModel(
      id: json['_id']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      totalAmount: _toDouble(json['totalAmount'] ?? json['total']),
      currency: json['currency']?.toString() ?? 'AED',
      primaryImage: (primaryItem?['image'] ?? '').toString(),
      quantity: _toInt(primaryItem?['quantity']),
      price: _toDouble(primaryItem?['price']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
