class BuyerOrderDetailsModel {
  final ContactInfo contactInfo;
  final String id;
  final UserInfo userId;
  final List<OrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double totalAmount;
  final String currency;
  final String paymentMethod;
  final PaymentInfo paymentInfo;
  final String status;
  final StatusDates statusDates;
  final ShippingAddress shippingAddress;
  final String orderNumber;
  final String createdAt;
  final String updatedAt;

  const BuyerOrderDetailsModel({
    required this.contactInfo,
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.tax,
    required this.totalAmount,
    required this.currency,
    required this.paymentMethod,
    required this.paymentInfo,
    required this.status,
    required this.statusDates,
    required this.shippingAddress,
    required this.orderNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BuyerOrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return BuyerOrderDetailsModel(
      contactInfo: ContactInfo.fromJson(json['contactInfo'] ?? {}),
      id: json['_id']?.toString() ?? '',
      userId: UserInfo.fromJson(json['userId'] ?? {}),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      shippingCost: (json['shippingCost'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      currency: json['currency']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentInfo: PaymentInfo.fromJson(json['paymentInfo'] ?? {}),
      status: json['status']?.toString() ?? '',
      statusDates: StatusDates.fromJson(json['statusDates'] ?? {}),
      shippingAddress: ShippingAddress.fromJson(json['shippingAddress'] ?? {}),
      orderNumber: json['orderNumber']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contactInfo': contactInfo.toJson(),
      '_id': id,
      'userId': userId.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'tax': tax,
      'totalAmount': totalAmount,
      'currency': currency,
      'paymentMethod': paymentMethod,
      'paymentInfo': paymentInfo.toJson(),
      'status': status,
      'statusDates': statusDates.toJson(),
      'shippingAddress': shippingAddress.toJson(),
      'orderNumber': orderNumber,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class ContactInfo {
  final String email;
  final String phone;

  const ContactInfo({required this.email, required this.phone});

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'email': email, 'phone': phone};
  }
}

class UserInfo {
  final String id;
  final String name;
  final String email;

  const UserInfo({required this.id, required this.name, required this.email});

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'email': email};
  }
}

class OrderItem {
  final ProductInfo productId;
  final double price;
  final int quantity;
  final String image;

  const OrderItem({
    required this.productId,
    required this.price,
    required this.quantity,
    required this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: ProductInfo.fromJson(json['productId'] ?? {}),
      price: (json['price'] ?? 0).toDouble(),
      quantity: (json['quantity'] ?? 0).toInt(),
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId.toJson(),
      'price': price,
      'quantity': quantity,
      'image': image,
    };
  }
}

class ProductInfo {
  final String id;
  final String name;
  final double price;

  const ProductInfo({
    required this.id,
    required this.name,
    required this.price,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    return ProductInfo(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'price': price};
  }
}

class PaymentInfo {
  final String paymentStatus;

  const PaymentInfo({required this.paymentStatus});

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(paymentStatus: json['paymentStatus']?.toString() ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'paymentStatus': paymentStatus};
  }
}

class StatusDates {
  final String? placed;
  final String? paymentProcessed;
  final String? outForDelivery;
  final String? delivered;

  const StatusDates({
    this.placed,
    this.paymentProcessed,
    this.outForDelivery,
    this.delivered,
  });

  factory StatusDates.fromJson(Map<String, dynamic> json) {
    return StatusDates(
      placed: json['placed']?.toString() ?? json['placedAt']?.toString(),
      paymentProcessed: json['payment_processed']?.toString(),
      outForDelivery: json['out_for_delivery']?.toString(),
      delivered: json['delivered']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};
    if (placed != null) {
      // Provide both keys for compatibility with different backend contracts
      result['placed'] = placed;
      result['placedAt'] = placed;
    }
    if (paymentProcessed != null) {
      result['payment_processed'] = paymentProcessed;
    }
    if (outForDelivery != null) result['out_for_delivery'] = outForDelivery;
    if (delivered != null) result['delivered'] = delivered;
    return result;
  }

  /// Get the date for a specific status
  String? getDateForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return placed;
      case 'payment_processed':
        return paymentProcessed;
      case 'out_for_delivery':
        return outForDelivery;
      case 'delivered':
        return delivered;
      default:
        return null;
    }
  }

  /// Check if a status has a date (meaning it's completed)
  bool hasStatusDate(String status) {
    return getDateForStatus(status) != null;
  }
}

class ShippingAddress {
  final String fullName;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String postalCode;
  final String country;

  const ShippingAddress({
    required this.fullName,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.postalCode,
    required this.country,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      fullName: json['fullName']?.toString() ?? '',
      addressLine1: json['addressLine1']?.toString() ?? '',
      addressLine2: json['addressLine2']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      postalCode: json['postalCode']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'postalCode': postalCode,
      'country': country,
    };
  }
}
