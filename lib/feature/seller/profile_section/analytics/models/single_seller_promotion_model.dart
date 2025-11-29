class SingleSellerPromotionModel {
  final bool? success;
  final List<PromotionData>? data;

  SingleSellerPromotionModel({this.success, this.data});

  factory SingleSellerPromotionModel.fromJson(Map<String, dynamic> json) {
    return SingleSellerPromotionModel(
      success: json['success'] as bool?,
      data: (json['data'] as List?)
          ?.map((e) => PromotionData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.map((e) => e.toJson()).toList(),
      };
}

class PromotionData {
  final String? id;
  final String? sellerId;
  final String? promotionImage;
  final String? promotionName;
  final String? promotionType;
  final num? discountValue;
  final num? minimumPurchase;
  final String? applicableType;
  final List<Product>? allProducts;
  final List<Product>? specificProducts;
  final List<String>? productCategories;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isActive;
  final int? totalView;
  final int? totalClick;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  PromotionData({
    this.id,
    this.sellerId,
    this.promotionImage,
    this.promotionName,
    this.promotionType,
    this.discountValue,
    this.minimumPurchase,
    this.applicableType,
    this.allProducts,
    this.specificProducts,
    this.productCategories,
    this.startDate,
    this.endDate,
    this.isActive,
    this.totalView,
    this.totalClick,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory PromotionData.fromJson(Map<String, dynamic> json) {
    return PromotionData(
      id: json['_id'] as String?,
      sellerId: json['sellerId'] as String?,
      promotionImage: json['promotionImage'] as String?,
      promotionName: json['promotionName'] as String?,
      promotionType: json['promotionType'] as String?,
      discountValue: json['discountValue'],
      minimumPurchase: json['minimumPurchase'],
      applicableType: json['applicableType'] as String?,
      allProducts: (json['allProducts'] as List?)
          ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList(),
      specificProducts: (json['specificProducts'] as List?)
          ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList(),
      productCategories:
          (json['productCategories'] as List?)?.map((e) => e.toString()).toList(),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : null,
      endDate:
          json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      isActive: json['isActive'] as bool?,
      totalView: json['totalView'] as int?,
      totalClick: json['totalClick'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      v: json['__v'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'sellerId': sellerId,
        'promotionImage': promotionImage,
        'promotionName': promotionName,
        'promotionType': promotionType,
        'discountValue': discountValue,
        'minimumPurchase': minimumPurchase,
        'applicableType': applicableType,
        'allProducts': allProducts?.map((e) => e.toJson()).toList(),
        'specificProducts': specificProducts?.map((e) => e.toJson()).toList(),
        'productCategories': productCategories,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
        'totalView': totalView,
        'totalClick': totalClick,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        '__v': v,
      };
}

class Product {
  final String? id;
  final String? name;
  final String? category;
  final num? price;
  final num? averageRating;
  final List<String>? productImages;
  final List<dynamic>? reviews;

  Product({
    this.id,
    this.name,
    this.category,
    this.price,
    this.averageRating,
    this.productImages,
    this.reviews,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String?,
      name: json['name'] as String?,
      category: json['category'] as String?,
      price: json['price'],
      averageRating: json['averageRating'],
      productImages:
          (json['productImages'] as List?)?.map((e) => e.toString()).toList(),
      reviews: json['reviews'] as List?,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'category': category,
        'price': price,
        'averageRating': averageRating,
        'productImages': productImages,
        'reviews': reviews,
      };
}
