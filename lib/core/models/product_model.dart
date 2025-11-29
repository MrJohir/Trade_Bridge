import 'dart:convert';

class ProductModel {
  final String? id;
  final String? name;
  final String? sku;
  final String? category;
  final String? brand;
  final double? weight;
  final String? gender;
  final List<String>? availableSizes;
  final List<String>? availableColors;
  final List<String>? variations;
  final List<Review>? reviews;
  final String? shopName;
  final double? shopReviews;
  final double? averageRating;
  final String? description;
  final int? quantity;
  final double? price;
  final List<String>? productImages;
  final int? salesCount;
  final double? newPrice;
  final String? discountType;
  final double? discountValue;
  // Flags to indicate whether the original JSON contained the keys
  // This allows widgets to distinguish between a missing key and a key present with null value
  final bool hasPriceKey;
  final bool hasNewPriceKey;
  final bool? isNewArrival;
  final bool? isWishlisted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  ProductModel({
    this.id,
    this.name,
    this.sku,
    this.category,
    this.brand,
    this.weight,
    this.gender,
    this.availableSizes,
    this.availableColors,
    this.variations,
    this.reviews,
    this.shopName,
    this.shopReviews,
    this.hasPriceKey = false,
    this.hasNewPriceKey = false,
    this.newPrice,
    this.discountType,
    this.discountValue,
    this.averageRating,
    this.description,
    this.quantity,
    this.price,
    this.productImages,
    this.salesCount,
    this.isNewArrival,
    this.isWishlisted,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  /// Factory constructor for creating a new instance from JSON
  factory ProductModel.fromJson(Map<String, dynamic> jsonData) {
    return ProductModel(
      id: jsonData['_id'] as String?,
      name: jsonData['name'] as String?,
      sku: jsonData['sku'] as String?,
      category: jsonData['category'] as String?,
      brand: jsonData['brand'] as String?,
      weight: (jsonData['weight'] as num?)?.toDouble(),
      gender: jsonData['gender'] as String?,
      availableSizes: (jsonData['availableSizes'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      availableColors: (jsonData['availableColors'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      variations: (jsonData['variations'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      description: jsonData['description'] as String?,
      quantity: jsonData['quantity'] as int?,
      price: (jsonData['price'] as num?)?.toDouble(),
      productImages: (jsonData['productImages'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      reviews: (jsonData['reviews'] as List?)
          ?.map((e) {
            if (e == null) return null;
            if (e is String) {
              try {
                final decoded = jsonDecode(e);
                if (decoded is Map<String, dynamic>) {
                  return Review.fromJson(decoded);
                }
              } catch (_) {
                return null;
              }
            }
            if (e is Map) {
              return Review.fromJson(Map<String, dynamic>.from(e));
            }
            return null;
          })
          .whereType<Review>()
          .toList(),
      shopName: jsonData['shopName'] as String?,
      shopReviews: (() {
        final v = jsonData['shopReviews'];
        if (v == null) return null;
        if (v is num) return v.toDouble();
        if (v is String) return double.tryParse(v);
        return null;
      })(),
      // presence flags
      hasPriceKey: jsonData.containsKey('price'),
      hasNewPriceKey: jsonData.containsKey('newPrice'),
      newPrice: (() {
        final v = jsonData['newPrice'];
        if (v == null) return null;
        if (v is num) return v.toDouble();
        if (v is String) return double.tryParse(v);
        return null;
      })(),
      discountType: jsonData['discountType'] as String?,
      discountValue: (() {
        final v = jsonData['discountValue'];
        if (v == null) return null;
        if (v is num) return v.toDouble();
        if (v is String) return double.tryParse(v);
        return null;
      })(),
      averageRating: (jsonData['averageRating'] as num?)?.toDouble(),
      salesCount: jsonData['salesCount'] as int?,
      isNewArrival: jsonData['isNewArrival'] as bool?,
      isWishlisted: jsonData['isWishlisted'] as bool?,
      createdAt: jsonData['createdAt'] != null
          ? DateTime.parse(jsonData['createdAt'])
          : null,
      updatedAt: jsonData['updatedAt'] != null
          ? DateTime.parse(jsonData['updatedAt'])
          : null,
      v: jsonData['__v'] as int?,
    );
  }

  /// Converts the model back to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'sku': sku,
      'category': category,
      'brand': brand,
      'weight': weight,
      'gender': gender,
      'availableSizes': availableSizes,
      'availableColors': availableColors,
      'variations': variations,
      'description': description,
      'quantity': quantity,
      'price': price,
      'productImages': productImages,
      'salesCount': salesCount,
      'newPrice': newPrice,
      'discountType': discountType,
      'discountValue': discountValue,
      'isNewArrival': isNewArrival,
      'isWishlisted': isWishlisted,
      'averageRating': averageRating,
      'shopName': shopName,
      'shopReviews': shopReviews,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }

  /// Helper methods for converting to/from raw JSON string
  static ProductModel fromRawJson(String str) =>
      ProductModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());
}

/// Nested Variation model
class Variation {
  final String? image;
  final String? color;
  final String? size;
  final String? id;

  Variation({this.image, this.color, this.size, this.id});

  factory Variation.fromJson(Map<String, dynamic> json) {
    return Variation(
      image: json['image'] as String?,
      color: json['color'] as String?,
      size: json['size'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'image': image, 'color': color, 'size': size, '_id': id};
  }
}

/// Review model for product reviews
class Review {
  final String? userId;
  final double? rating;
  final String? comment;
  final String? id;

  Review({this.userId, this.rating, this.comment, this.id});

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      userId: json['userId']?.toString(),
      rating: (json['rating'] as num?)?.toDouble(),
      comment: json['comment'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'rating': rating, 'comment': comment, '_id': id};
  }
}
