class RecentOrderItem {
  const RecentOrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.total,
    required this.imageUrl,
  });

  final String productId;
  final String name;
  final int quantity;
  final double price;
  final double total;
  final String imageUrl;

  factory RecentOrderItem.fromJson(Map<String, dynamic> json) {
    final productMap = json['productId'];
    final String productId = _parseString(
      productMap is Map<String, dynamic>
          ? (productMap['_id'] ?? productMap['id'])
          : json['productId'],
    );
    final String productName = _parseString(
      productMap is Map<String, dynamic>
          ? (productMap['name'] ?? productMap['title'])
          : json['name'],
    );

    final double price = _parseDouble(json['price']);
    final int quantity = _parseInt(json['quantity']);
    final double total = json.containsKey('total')
        ? _parseDouble(json['total'])
        : price * quantity;

    return RecentOrderItem(
      productId: productId,
      name: productName.isNotEmpty ? productName : 'Product',
      quantity: quantity,
      price: price,
      total: total,
      imageUrl: _parseString(json['image'] ?? json['productImage']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}

class RecentOrderModel {
  const RecentOrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.dateIso,
    required this.totalAmount,
    required this.currency,
    required this.items,
    this.paymentMethod,
    this.paymentStatus,
  });

  final String id;
  final String orderNumber;
  final String status;
  final String dateIso;
  final double totalAmount;
  final String currency;
  final List<RecentOrderItem> items;
  final String? paymentMethod;
  final String? paymentStatus;

  factory RecentOrderModel.fromJson(Map<String, dynamic> json) {
    final List<RecentOrderItem> parsedItems = [];
    final itemsJson = json['items'];
    if (itemsJson is List) {
      for (final entry in itemsJson) {
        if (entry is Map<String, dynamic>) {
          parsedItems.add(RecentOrderItem.fromJson(entry));
        }
      }
    }

    final Map<String, dynamic>? statusDates =
        json['statusDates'] is Map<String, dynamic>
        ? json['statusDates'] as Map<String, dynamic>?
        : null;

    final String createdAt = _parseString(
      json['createdAt'] ??
          statusDates?['placedAt'] ??
          statusDates?['orderedAt'] ??
          json['date'],
    );

    final Map<String, dynamic>? paymentInfo =
        json['paymentInfo'] is Map<String, dynamic>
        ? json['paymentInfo'] as Map<String, dynamic>?
        : null;

    return RecentOrderModel(
      id: _parseString(json['_id'] ?? json['id']),
      orderNumber: _parseString(json['orderNumber'] ?? json['orderId']),
      status: _parseString(json['status']),
      dateIso: createdAt,
      totalAmount: RecentOrderItem._parseDouble(
        json['totalAmount'] ??
            json['total'] ??
            json['subtotal'] ??
            json['totalPrice'],
      ),
      currency: _parseString(json['currency'] ?? 'AED'),
      items: parsedItems,
      paymentMethod: _parseString(json['paymentMethod']),
      paymentStatus: _parseString(
        paymentInfo?['paymentStatus'] ?? json['paymentStatus'],
      ),
    );
  }

  RecentOrderItem? get primaryItem => items.isNotEmpty ? items.first : null;

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}
