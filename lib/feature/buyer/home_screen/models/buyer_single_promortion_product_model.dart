/// Model representing a single promotion with product lists (allProducts, specificProducts).
///
/// This file is null-safe and provides `fromJson` / `toJson` helpers.
class BuyerSinglePromortionProductModel {
  final String id;
  final String sellerId;
  final String? promotionImage;
  final String? promotionName;
  final String? promotionType;
  final num? discountValue;
  final num? minimumPurchase;
  final String? applicableType;
  final List<Product> allProducts;
  final List<Product> specificProducts;
  final List<dynamic> productCategories;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final int totalView;
  final int totalClick;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int v;

  BuyerSinglePromortionProductModel({
    required this.id,
    required this.sellerId,
    this.promotionImage,
    this.promotionName,
    this.promotionType,
    this.discountValue,
    this.minimumPurchase,
    this.applicableType,
    List<Product>? allProducts,
    List<Product>? specificProducts,
    List<dynamic>? productCategories,
    this.startDate,
    this.endDate,
    bool? isActive,
    int? totalView,
    int? totalClick,
    this.createdAt,
    this.updatedAt,
    int? v,
  }) : allProducts = allProducts ?? const [],
       specificProducts = specificProducts ?? const [],
       productCategories = productCategories ?? const [],
       isActive = isActive ?? false,
       totalView = totalView ?? 0,
       totalClick = totalClick ?? 0,
       v = v ?? 0;

  /// Parse from JSON map. Handles missing / null values safely.
  factory BuyerSinglePromortionProductModel.fromJson(
    Map<String, dynamic> json,
  ) {
    DateTime? parseDate(Object? value) {
      if (value == null) return null;
      try {
        return DateTime.tryParse(value.toString());
      } catch (_) {
        return null;
      }
    }

    List<Product> parseProducts(Object? list) {
      if (list is List) {
        return list.map((e) {
          if (e is Map<String, dynamic>) return Product.fromJson(e);
          if (e is Map) return Product.fromJson(Map<String, dynamic>.from(e));
          return Product.empty();
        }).toList();
      }
      return const [];
    }

    return BuyerSinglePromortionProductModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      sellerId: json['sellerId']?.toString() ?? '',
      promotionImage: json['promotionImage']?.toString(),
      promotionName: json['promotionName']?.toString(),
      promotionType: json['promotionType']?.toString(),
      discountValue: json['discountValue'] is num
          ? json['discountValue'] as num
          : (num.tryParse(json['discountValue']?.toString() ?? '') ?? 0),
      minimumPurchase: json['minimumPurchase'] is num
          ? json['minimumPurchase'] as num
          : (num.tryParse(json['minimumPurchase']?.toString() ?? '') ?? 0),
      applicableType: json['applicableType']?.toString(),
      allProducts: parseProducts(json['allProducts']),
      specificProducts: parseProducts(json['specificProducts']),
      productCategories: (json['productCategories'] is List)
          ? List<dynamic>.from(json['productCategories'] as List)
          : const [],
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      isActive: json['isActive'] == true,
      totalView: (json['totalView'] is int)
          ? json['totalView'] as int
          : int.tryParse(json['totalView']?.toString() ?? '') ?? 0,
      totalClick: (json['totalClick'] is int)
          ? json['totalClick'] as int
          : int.tryParse(json['totalClick']?.toString() ?? '') ?? 0,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      v: (json['__v'] is int)
          ? json['__v'] as int
          : int.tryParse(json['__v']?.toString() ?? '') ?? 0,
    );
  }

  /// Convert model to JSON map.
  Map<String, dynamic> toJson() {
    String? dateToString(DateTime? dt) => dt?.toIso8601String();

    return {
      '_id': id,
      'sellerId': sellerId,
      'promotionImage': promotionImage,
      'promotionName': promotionName,
      'promotionType': promotionType,
      'discountValue': discountValue,
      'minimumPurchase': minimumPurchase,
      'applicableType': applicableType,
      'allProducts': allProducts.map((e) => e.toJson()).toList(),
      'specificProducts': specificProducts.map((e) => e.toJson()).toList(),
      'productCategories': productCategories,
      'startDate': dateToString(startDate),
      'endDate': dateToString(endDate),
      'isActive': isActive,
      'totalView': totalView,
      'totalClick': totalClick,
      'createdAt': dateToString(createdAt),
      'updatedAt': dateToString(updatedAt),
      '__v': v,
    };
  }
}

/// Minimal product model used inside the promotion payload.
class Product {
  final String id;
  final String? name;
  final String? category;
  final num? price;
  final num? averageRating;
  final List<String> productImages;
  final List<dynamic> reviews;
  final String? discountType;
  final int? discountValue;
  final double? newPrice;

  const Product(
    this.discountType,
    this.discountValue,
    this.newPrice, {
    required this.id,
    this.name,
    this.category,
    this.price,
    this.averageRating,
    List<String>? productImages,
    List<dynamic>? reviews,
  }) : productImages = productImages ?? const [],
       reviews = reviews ?? const [];

  /// Empty product used as a fallback when parsing unexpected data.
  factory Product.empty() => const Product(null, null, null, id: '');

  factory Product.fromJson(Map<String, dynamic> json) {
    final String? discountType = json['discountType']?.toString();
    final int? discountValue = json['discountValue'] is int
        ? json['discountValue'] as int
        : int.tryParse(json['discountValue']?.toString() ?? '');
    final double? newPrice = json['newPrice'] is num
        ? (json['newPrice'] as num).toDouble()
        : double.tryParse(json['newPrice']?.toString() ?? '');

    return Product(
      discountType,
      discountValue,
      newPrice,
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString(),
      category: json['category']?.toString(),
      price: json['price'] is num
          ? json['price'] as num
          : num.tryParse(json['price']?.toString() ?? ''),
      averageRating: json['averageRating'] is num
          ? json['averageRating'] as num
          : num.tryParse(json['averageRating']?.toString() ?? ''),
      productImages: (json['productImages'] is List)
          ? (json['productImages'] as List)
                .map((e) => e?.toString() ?? '')
                .where((s) => s.isNotEmpty)
                .toList()
          : const [],
      reviews: (json['reviews'] is List)
          ? List<dynamic>.from(json['reviews'] as List)
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'category': category,
      'price': price,
      'averageRating': averageRating,
      'productImages': productImages,
      'reviews': reviews,
    };
  }
}
