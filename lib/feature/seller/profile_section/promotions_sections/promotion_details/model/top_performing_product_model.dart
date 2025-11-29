/// Model for top performing product from promotion analytics
class TopPerformingProductModel {
  final String id;
  final String name;
  final String userId;
  final String sku;
  final String category;
  final String brand;
  final String? shopName;
  final String gender;
  final List<String> availableSizes;
  final List<String> availableColors;
  final List<dynamic> variations;
  final String description;
  final int quantity;
  final double price;
  final double averageRating;
  final dynamic shopReviews;
  final List<String> productImages;
  final int salesCount;
  final bool isNewArrival;
  final bool isWishlisted;
  final List<dynamic> reviews;
  final DateTime createdAt;
  final DateTime updatedAt;
  final dynamic weight;
  final String discountType;
  final double discountValue;
  final double newPrice;

  const TopPerformingProductModel({
    required this.id,
    required this.name,
    required this.userId,
    required this.sku,
    required this.category,
    required this.brand,
    this.shopName,
    required this.gender,
    required this.availableSizes,
    required this.availableColors,
    required this.variations,
    required this.description,
    required this.quantity,
    required this.price,
    required this.averageRating,
    this.shopReviews,
    required this.productImages,
    required this.salesCount,
    required this.isNewArrival,
    required this.isWishlisted,
    required this.reviews,
    required this.createdAt,
    required this.updatedAt,
    this.weight,
    required this.discountType,
    required this.discountValue,
    required this.newPrice,
  });

  factory TopPerformingProductModel.fromJson(Map<String, dynamic> json) {
    return TopPerformingProductModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      shopName: json['shopName']?.toString(),
      gender: json['gender']?.toString() ?? '',
      availableSizes: _parseStringList(json['availableSizes']),
      availableColors: _parseStringList(json['availableColors']),
      variations: json['variations'] as List<dynamic>? ?? [],
      description: json['description']?.toString() ?? '',
      quantity: json['quantity'] as int? ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      shopReviews: json['shopReviews'],
      productImages: _parseStringList(json['productImages']),
      salesCount: json['salesCount'] as int? ?? 0,
      isNewArrival: json['isNewArrival'] as bool? ?? false,
      isWishlisted: json['isWishlisted'] as bool? ?? false,
      reviews: json['reviews'] as List<dynamic>? ?? [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      weight: json['weight'],
      discountType: json['discountType']?.toString() ?? '',
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      newPrice: (json['newPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static List<String> _parseStringList(dynamic data) {
    if (data is List) {
      return data.map((item) => item?.toString() ?? '').toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'userId': userId,
      'sku': sku,
      'category': category,
      'brand': brand,
      'shopName': shopName,
      'gender': gender,
      'availableSizes': availableSizes,
      'availableColors': availableColors,
      'variations': variations,
      'description': description,
      'quantity': quantity,
      'price': price,
      'averageRating': averageRating,
      'shopReviews': shopReviews,
      'productImages': productImages,
      'salesCount': salesCount,
      'isNewArrival': isNewArrival,
      'isWishlisted': isWishlisted,
      'reviews': reviews,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'weight': weight,
      'discountType': discountType,
      'discountValue': discountValue,
      'newPrice': newPrice,
    };
  }

  /// Get primary product image
  String get primaryImage {
    return productImages.isNotEmpty ? productImages.first : '';
  }

  /// Get formatted price text
  String get priceText {
    return '${price.toStringAsFixed(0)} AED';
  }

  /// Get formatted new price text
  String get newPriceText {
    return '${newPrice.toStringAsFixed(0)} AED';
  }

  /// Get formatted sales text with generated revenue
  String get salesSummaryText {
    final revenue = salesCount * newPrice;
    final revenueText = revenue >= 1000 
        ? '${(revenue / 1000).toStringAsFixed(1)}K' 
        : revenue.toStringAsFixed(0);
    return '$salesCount Sales • $revenueText AED';
  }

  /// Check if product has discount
  bool get hasDiscount => discountValue > 0;

  /// Get discount percentage text
  String get discountText {
    if (discountType.toLowerCase() == 'percentage') {
      return '${discountValue.toInt()}% OFF';
    }
    return '${discountValue.toStringAsFixed(0)} AED OFF';
  }
}