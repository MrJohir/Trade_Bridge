class BestSellingProductModel {
  BestSellingProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.brand,
    required this.gender,
    required this.availableSizes,
    required this.availableColors,
    required this.description,
    required this.quantity,
    required this.price,
    required this.averageRating,
    required this.productImages,
    required this.salesCount,
    required this.isNewArrival,
    required this.isWishlisted,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final String brand;
  final String gender;
  final List<String> availableSizes;
  final List<String> availableColors;
  final String description;
  final int quantity;
  final double price;
  final double averageRating;
  final List<String> productImages;
  final int salesCount;
  final bool isNewArrival;
  final bool isWishlisted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory BestSellingProductModel.fromJson(Map<String, dynamic> json) {
    String string(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    }

    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is double) return value;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    List<String> stringList(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value
            .map(string)
            .where((element) => element.isNotEmpty)
            .toList();
      }
      if (value is String && value.isNotEmpty) {
        // some malformed entries may send comma-separated strings
        return value
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    DateTime? date(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString());
    }

    return BestSellingProductModel(
      id: string(json['_id'] ?? json['id']),
      name: string(json['name']),
      sku: string(json['sku']),
      category: string(json['category']),
      brand: string(json['brand']),
      gender: string(json['gender']),
      availableSizes: stringList(json['availableSizes']),
      availableColors: stringList(json['availableColors']),
      description: string(json['description']),
      quantity: toInt(json['quantity']),
      price: toDouble(json['price']),
      averageRating: toDouble(json['averageRating']),
      productImages: stringList(json['productImages']),
      salesCount: toInt(json['salesCount']),
      isNewArrival: json['isNewArrival'] == true,
      isWishlisted: json['isWishlisted'] == true,
      createdAt: date(json['createdAt']),
      updatedAt: date(json['updatedAt']),
    );
  }

  String get primaryImage =>
      productImages.isNotEmpty ? productImages.first : '';

  String get priceLabel =>
      price % 1 == 0 ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
}
