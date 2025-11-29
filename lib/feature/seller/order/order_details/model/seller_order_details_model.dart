class SellerOrderDetailsModel {
  final String id;
  final OrderUser? user;
  final ContactInfo? contactInfo;
  final List<SellerOrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double totalAmount;
  final String currency;
  final String paymentMethod;
  final PaymentInfo? paymentInfo;
  final String status;
  final StatusDates? statusDates;
  final ShippingAddress? shippingAddress;
  final String orderNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SellerOrderDetailsModel({
    required this.id,
    this.user,
    this.contactInfo,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.tax,
    required this.totalAmount,
    required this.currency,
    required this.paymentMethod,
    this.paymentInfo,
    required this.status,
    this.statusDates,
    this.shippingAddress,
    required this.orderNumber,
    this.createdAt,
    this.updatedAt,
  });

  factory SellerOrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return SellerOrderDetailsModel(
      id: json['_id']?.toString() ?? '',
      user: json['userId'] is Map<String, dynamic>
          ? OrderUser.fromJson(Map<String, dynamic>.from(json['userId'] as Map))
          : null,
      contactInfo: json['contactInfo'] is Map<String, dynamic>
          ? ContactInfo.fromJson(
              Map<String, dynamic>.from(json['contactInfo'] as Map),
            )
          : null,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) =>
                SellerOrderItem.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      subtotal: _toDouble(json['subtotal']),
      shippingCost: _toDouble(json['shippingCost']),
      tax: _toDouble(json['tax']),
      totalAmount: _toDouble(json['totalAmount']),
      currency: json['currency']?.toString() ?? 'AED',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentInfo: json['paymentInfo'] is Map<String, dynamic>
          ? PaymentInfo.fromJson(
              Map<String, dynamic>.from(json['paymentInfo'] as Map),
            )
          : null,
      status: json['status']?.toString() ?? '',
      statusDates: json['statusDates'] is Map<String, dynamic>
          ? StatusDates.fromJson(
              Map<String, dynamic>.from(json['statusDates'] as Map),
            )
          : null,
      shippingAddress: json['shippingAddress'] is Map<String, dynamic>
          ? ShippingAddress.fromJson(
              Map<String, dynamic>.from(json['shippingAddress'] as Map),
            )
          : null,
      orderNumber: json['orderNumber']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

class OrderUser {
  final String id;
  final String? name;
  final String? email;

  OrderUser({required this.id, this.name, this.email});

  factory OrderUser.fromJson(Map<String, dynamic> json) {
    return OrderUser(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString(),
      email: json['email']?.toString(),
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

class SellerOrderItem {
  final String? productId;
  final String? productName;
  final double price;
  final int quantity;
  final String? image;

  SellerOrderItem({
    this.productId,
    this.productName,
    required this.price,
    required this.quantity,
    this.image,
  });

  factory SellerOrderItem.fromJson(Map<String, dynamic> json) {
    final dynamic productRaw = json['productId'];
    String? productId;
    String? productName;
    String? productImage;
    double price = SellerOrderDetailsModel._toDouble(json['price']);

    if (productRaw is Map<String, dynamic>) {
      productId =
          productRaw['_id']?.toString() ?? productRaw['id']?.toString();
      productName = productRaw['name']?.toString();
      productImage = productRaw['image']?.toString() ??
          productRaw['productImage']?.toString() ??
          productRaw['primaryImage']?.toString();

      if (price == 0) {
        price = SellerOrderDetailsModel._toDouble(productRaw['price']);
      }
    } else if (productRaw != null) {
      productId = productRaw.toString();
    }

    productImage ??= json['image']?.toString();

    return SellerOrderItem(
      productId: productId,
      productName: productName,
      price: price,
      quantity:
          int.tryParse(json['quantity']?.toString() ?? '') ??
          (json['quantity'] is int ? json['quantity'] as int : 0),
      image: (productImage != null && productImage.isNotEmpty)
          ? productImage
          : json['image']?.toString(),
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
      paymentDate: json['paymentDate'] != null
          ? DateTime.tryParse(json['paymentDate'].toString())
          : null,
      transactionId: json['transactionId']?.toString(),
    );
  }
}

class StatusDates {
  final DateTime? placedAt;
  final DateTime? paymentProcessedAt;
  final DateTime? outForDeliveryAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;

  StatusDates({
    this.placedAt,
    this.paymentProcessedAt,
    this.outForDeliveryAt,
    this.deliveredAt,
    this.cancelledAt,
  });

  factory StatusDates.fromJson(Map<String, dynamic> json) {
    DateTime? parse(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return StatusDates(
      placedAt: parse(json['placedAt'] ?? json['placed_at']),
      paymentProcessedAt: parse(
        json['payment_processed'] ?? json['paymentProcessed'],
      ),
      outForDeliveryAt: parse(
        json['out_for_delivery'] ?? json['outForDelivery'],
      ),
      deliveredAt: parse(json['delivered'] ?? json['deliveredAt']),
      cancelledAt: parse(json['cancelled'] ?? json['cancelledAt']),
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
