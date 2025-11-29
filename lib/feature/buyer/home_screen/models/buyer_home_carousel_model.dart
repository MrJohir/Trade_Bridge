// GENERATED MODEL FOR PROMOTION / CAROUSEL ITEM
// Created to map promotion JSON responses for buyer home carousel

class BuyerHomeCarouselModel {
  final String id;
  final String promotionImage;
  final String promotionName;
  final String promotionType;
  final int discountValue;
  final num? minimumPurchase;
  final List<ProductId> allProducts;
  final List<ProductId> specificProducts;
  final List<String> productsCategories;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int v;

  const BuyerHomeCarouselModel({
    required this.id,
    required this.promotionImage,
    required this.promotionName,
    required this.promotionType,
    required this.discountValue,
    this.minimumPurchase,
    this.allProducts = const [],
    this.specificProducts = const [],
    this.productsCategories = const [],
    this.startDate,
    this.endDate,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    required this.v,
  });

  factory BuyerHomeCarouselModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    List<ProductId> parseProductIdList(Object? value) {
      if (value is List) {
        final List<ProductId> items = [];
        for (var e in value) {
          try {
            if (e == null) continue;
            // If element is a map, parse normally
            if (e is Map<String, dynamic>) {
              items.add(ProductId.fromJson(e));
              continue;
            }
            // If element is a String or primitive, use its string value as id
            if (e is String || e is num || e is bool) {
              items.add(ProductId(id: e.toString()));
              continue;
            }
            // If element is a map-like dynamic (e.g., LinkedHashMap), try casting
            if (e is Map) {
              // Ensure keys are String
              final casted = Map<String, dynamic>.from(
                e.map((k, v) => MapEntry(k.toString(), v)),
              );
              items.add(ProductId.fromJson(casted));
              continue;
            }
            // Fallback: use toString()
            items.add(ProductId(id: e.toString()));
          } catch (_) {
            // ignore malformed entries
          }
        }
        return items;
      }
      return [];
    }

    return BuyerHomeCarouselModel(
      id: json['_id']?.toString() ?? '',
      promotionImage: json['promotionImage']?.toString() ?? '',
      promotionName: json['promotionName']?.toString() ?? '',
      promotionType: json['promotionType']?.toString() ?? '',
      discountValue: (json['discountValue'] is int)
          ? json['discountValue'] as int
          : int.tryParse(json['discountValue']?.toString() ?? '0') ?? 0,
      minimumPurchase: json['minimumPurchase'] != null
          ? (json['minimumPurchase'] is num
                ? json['minimumPurchase'] as num
                : num.tryParse(json['minimumPurchase'].toString()))
          : null,
      allProducts: parseProductIdList(json['allProducts']),
      specificProducts: parseProductIdList(json['specificProducts']),
      productsCategories: (json['ProductsCategories'] is List)
          ? List<String>.from(
              json['ProductsCategories'].map((e) => e?.toString() ?? ''),
            )
          : [],
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      isActive: json['isActive'] == true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      v: (json['__v'] is int)
          ? json['__v'] as int
          : int.tryParse(json['__v']?.toString() ?? '0') ?? 0,
    );
  }

  /// Flexible parser that accepts either a Map or primitive (e.g. String) and
  /// returns a valid BuyerHomeCarouselModel with sensible defaults.
  factory BuyerHomeCarouselModel.fromDynamic(Object? data) {
    if (data == null) {
      return BuyerHomeCarouselModel(
        id: '',
        promotionImage: '',
        promotionName: '',
        promotionType: '',
        discountValue: 0,
        minimumPurchase: null,
        allProducts: const [],
        specificProducts: const [],
        productsCategories: const [],
        startDate: null,
        endDate: null,
        isActive: false,
        createdAt: null,
        updatedAt: null,
        v: 0,
      );
    }
    if (data is Map<String, dynamic>) {
      return BuyerHomeCarouselModel.fromJson(data);
    }
    if (data is String) {
      // When the API returns a plain string, treat it as the image URL
      return BuyerHomeCarouselModel(
        id: '',
        promotionImage: data,
        promotionName: '',
        promotionType: '',
        discountValue: 0,
        minimumPurchase: null,
        allProducts: const [],
        specificProducts: const [],
        productsCategories: const [],
        startDate: null,
        endDate: null,
        isActive: false,
        createdAt: null,
        updatedAt: null,
        v: 0,
      );
    }
    // Fallback: try to convert to Map if possible
    try {
      if (data is Map) {
        final casted = Map<String, dynamic>.from(
          data.map((k, v) => MapEntry(k.toString(), v)),
        );
        return BuyerHomeCarouselModel.fromJson(casted);
      }
    } catch (_) {
      // ignore
    }
    // Last resort: create empty model
    return BuyerHomeCarouselModel.fromJson({});
  }

  Map<String, dynamic> toJson() {
    String? dateToStr(DateTime? d) => d?.toIso8601String();

    return {
      '_id': id,
      'promotionImage': promotionImage,
      'promotionName': promotionName,
      'promotionType': promotionType,
      'discountValue': discountValue,
      'minimumPurchase': minimumPurchase,
      'allProducts': allProducts.map((e) => e.toJson()).toList(),
      'specificProducts': specificProducts.map((e) => e.toJson()).toList(),
      'ProductsCategories': productsCategories,
      'startDate': dateToStr(startDate),
      'endDate': dateToStr(endDate),
      'isActive': isActive,
      'createdAt': dateToStr(createdAt),
      'updatedAt': dateToStr(updatedAt),
      '__v': v,
    };
  }

  BuyerHomeCarouselModel copyWith({
    String? id,
    String? promotionImage,
    String? promotionName,
    String? promotionType,
    int? discountValue,
    num? minimumPurchase,
    List<ProductId>? allProducts,
    List<ProductId>? specificProducts,
    List<String>? productsCategories,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
  }) {
    return BuyerHomeCarouselModel(
      id: id ?? this.id,
      promotionImage: promotionImage ?? this.promotionImage,
      promotionName: promotionName ?? this.promotionName,
      promotionType: promotionType ?? this.promotionType,
      discountValue: discountValue ?? this.discountValue,
      minimumPurchase: minimumPurchase ?? this.minimumPurchase,
      allProducts: allProducts ?? this.allProducts,
      specificProducts: specificProducts ?? this.specificProducts,
      productsCategories: productsCategories ?? this.productsCategories,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      v: v ?? this.v,
    );
  }
}

class ProductId {
  final String id;

  const ProductId({required this.id});

  factory ProductId.fromJson(Map<String, dynamic> json) {
    return ProductId(id: json['_id']?.toString() ?? '');
  }

  Map<String, dynamic> toJson() => {'_id': id};
}
