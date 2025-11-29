class SellerOrderModel {
  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String orderNumber;
  final String status;
  final DateTime? placedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double totalAmount;
  final String currency;
  final String paymentMethod;
  final PaymentInfo? paymentInfo;
  final ContactInfo? contactInfo;
  final ShippingAddress? shippingAddress;
  final List<SellerOrderItem> items;
  final Map<String, dynamic>? statusDates;

  SellerOrderModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.shippingCost,
    required this.tax,
    required this.totalAmount,
    required this.currency,
    required this.paymentMethod,
    required this.items,
    this.paymentInfo,
    this.contactInfo,
    this.shippingAddress,
    this.placedAt,
    this.createdAt,
    this.updatedAt,
    this.statusDates,
  });

  factory SellerOrderModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? statusDates =
        json['statusDates'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['statusDates'] as Map)
        : null;
    final Map<String, dynamic>? user = json['user'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;

    return SellerOrderModel(
      id: json['_id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      customerName:
          user?['name']?.toString() ?? json['customerName']?.toString() ?? '',
      customerEmail:
          user?['email']?.toString() ?? json['customerEmail']?.toString() ?? '',
      orderNumber:
          json['orderNumber']?.toString() ?? json['orderId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      subtotal: _toDouble(json['subtotal']),
      shippingCost: _toDouble(json['shippingCost']),
      tax: _toDouble(json['tax']),
      totalAmount: _toDouble(
        json['totalAmount'] ?? json['total'] ?? json['totalPrice'],
      ),
      currency: json['currency']?.toString() ?? 'AED',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) => SellerOrderItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      paymentInfo: json['paymentInfo'] is Map
          ? PaymentInfo.fromJson(
              Map<String, dynamic>.from(json['paymentInfo'] as Map),
            )
          : null,
      contactInfo: json['contactInfo'] is Map
          ? ContactInfo.fromJson(
              Map<String, dynamic>.from(json['contactInfo'] as Map),
            )
          : null,
      shippingAddress: json['shippingAddress'] is Map
          ? ShippingAddress.fromJson(
              Map<String, dynamic>.from(json['shippingAddress'] as Map),
            )
          : null,
      placedAt: _parseDate(
        statusDates?['placedAt'] ??
            statusDates?['orderedAt'] ??
            json['placedAt'],
      ),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      statusDates: statusDates,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

class SellerOrderItem {
  final String productId;
  final String productName;
  final String productSku;
  final double price;
  final int quantity;
  final String? imageUrl;
  final double total;

  SellerOrderItem({
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.total,
  });

  factory SellerOrderItem.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? productMap =
        json['productId'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['productId'] as Map)
        : null;
    final String productId =
        productMap?['_id']?.toString() ??
        productMap?['id']?.toString() ??
        json['productId']?.toString() ??
        '';
    final String productName =
        productMap?['name']?.toString() ?? json['name']?.toString() ?? '';
    final String image =
        json['image']?.toString() ??
        productMap?['productImage']?.toString() ??
        productMap?['primaryImage']?.toString() ??
        '';

    return SellerOrderItem(
      productId: productId,
      productName: productName.isNotEmpty ? productName : 'Product',
      productSku:
          productMap?['sku']?.toString() ?? json['sku']?.toString() ?? '',
      price: SellerOrderModel._toDouble(json['price']),
      quantity:
          int.tryParse(json['quantity']?.toString() ?? '') ??
          (json['quantity'] is num ? (json['quantity'] as num).toInt() : 0),
      imageUrl: image.isNotEmpty ? image : null,
      total: SellerOrderModel._toDouble(json['total'] ?? json['lineTotal']),
    );
  }
}

class ContactInfo {
  final String? email;
  final String? phone;

  ContactInfo({this.email, this.phone});

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}

class ShippingAddress {
  final String? fullName;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? postalCode;
  final String? country;

  ShippingAddress({
    this.fullName,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.postalCode,
    this.country,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      fullName: json['fullName']?.toString(),
      addressLine1: json['addressLine1']?.toString(),
      addressLine2: json['addressLine2']?.toString(),
      city: json['city']?.toString(),
      postalCode: json['postalCode']?.toString(),
      country: json['country']?.toString(),
    );
  }
}

class PaymentInfo {
  final String? cardLast4;
  final String? paymentStatus;
  final DateTime? paymentDate;
  final String? transactionId;

  PaymentInfo({
    this.cardLast4,
    this.paymentStatus,
    this.paymentDate,
    this.transactionId,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      cardLast4: json['cardLast4']?.toString(),
      paymentStatus: json['paymentStatus']?.toString(),
      paymentDate: SellerOrderModel._parseDate(json['paymentDate']),
      transactionId: json['transactionId']?.toString(),
    );
  }
}
