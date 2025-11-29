import 'package:hamdann71/core/utils/logging/logger.dart';

/// Cart response grouped by sellers
class CartResponseModel {
  final List<SellerCart> sellerCarts;

  CartResponseModel({required this.sellerCarts});

  factory CartResponseModel.fromJson(dynamic json) {
    try {
      // Handle array response directly
      if (json is List) {
        return CartResponseModel(
          sellerCarts: json
              .map((sellerData) => SellerCart.fromJson(sellerData))
              .toList(),
        );
      }
      
      // Handle wrapped response
      final data = json['data'] ?? json;
      if (data is List) {
        return CartResponseModel(
          sellerCarts: data
              .map((sellerData) => SellerCart.fromJson(sellerData))
              .toList(),
        );
      }
      
      return CartResponseModel(sellerCarts: []);
    } catch (e) {
      AppLoggerHelper.error('Error parsing CartResponseModel: $e');
      AppLoggerHelper.error('JSON data: $json');
      return CartResponseModel(sellerCarts: []);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'data': sellerCarts.map((seller) => seller.toJson()).toList(),
    };
  }

  /// Get all items flattened from all sellers
  List<CartItem> get allItems {
    return sellerCarts.expand((seller) => seller.items).toList();
  }
}

/// Cart items grouped by seller
class SellerCart {
  final String sellerId;
  final String sellerName;
  final String shopName;
  final String sellerEmail;
  final List<CartItem> items;

  SellerCart({
    required this.sellerId,
    required this.sellerName,
    required this.shopName,
    required this.sellerEmail,
    required this.items,
  });

  factory SellerCart.fromJson(Map<String, dynamic> json) {
    try {
      return SellerCart(
        sellerId: json['sellerId']?.toString() ?? '',
        sellerName: json['sellerName']?.toString() ?? '',
        shopName: json['shopName']?.toString() ?? 'Unknown Shop',
        sellerEmail: json['sellerEmail']?.toString() ?? '',
        items: (json['items'] as List?)
                ?.map((item) => CartItem.fromJson(item, json['sellerId']?.toString() ?? ''))
                .toList() ??
            [],
      );
    } catch (e) {
      AppLoggerHelper.error('Error parsing SellerCart: $e');
      return SellerCart(
        sellerId: '',
        sellerName: '',
        shopName: 'Unknown Shop',
        sellerEmail: '',
        items: [],
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'shopName': shopName,
      'sellerEmail': sellerEmail,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}


class CartItem {
  final String productId;
  final String name;
  final double price;
  int quantity;
  final String image;
  final String sellerId;
  bool isSelected;
  final String uniqueId; // Add unique identifier for cart item

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
    required this.sellerId,
    this.isSelected = false,
    String? uniqueId,
  }) : uniqueId =
           uniqueId ??
           '${productId}_${sellerId}_${DateTime.now().millisecondsSinceEpoch}';

  factory CartItem.fromJson(Map<String, dynamic> json, String sellerId) {
    try {
      // Safe type conversion for price
      double safePrice = 0.0;
      if (json['price'] != null) {
        if (json['price'] is String) {
          safePrice = double.tryParse(json['price']) ?? 0.0;
        } else {
          safePrice = (json['price'] as num).toDouble();
        }
      }

      // Safe type conversion for quantity
      int safeQuantity = 0;
      if (json['quantity'] != null) {
        if (json['quantity'] is String) {
          safeQuantity = int.tryParse(json['quantity']) ?? 0;
        } else {
          safeQuantity = (json['quantity'] as num).toInt();
        }
      }

      final productId = json['productId']?.toString() ?? '';
      final name = json['name']?.toString() ?? 'Unknown Product';

      return CartItem(
        productId: productId,
        name: name,
        price: safePrice,
        quantity: safeQuantity,
        image: json['image']?.toString() ?? '',
        sellerId: sellerId,
        isSelected: false,
        uniqueId:
            '${productId}_${sellerId}_${safePrice.toString()}_${safeQuantity.toString()}',
      );
    } catch (e) {
      AppLoggerHelper.error('Error parsing CartItem: $e');
      AppLoggerHelper.error('JSON data: $json');
      // Return a default cart item if parsing fails
      return CartItem(
        productId: '',
        name: 'Unknown Product',
        price: 0.0,
        quantity: 0,
        image: '',
        sellerId: sellerId,
        isSelected: false,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'image': image,
    };
  }

  // Round to 2 decimal places to avoid floating-point precision issues
  double get totalPrice => double.parse((price * quantity).toStringAsFixed(2));

  // Helper getters for compatibility with existing UI
  String get id => uniqueId; // Use unique ID instead of product ID
}
