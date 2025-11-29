class SellerProductDetailModel {
  final String id;
  final String name;
  final String sku;
  final String category;
  final String brand;
  final String gender;
  final List<String> availableSizes;
  final List<String> availableColors;
  final String description;
  final double price;
  final int quantity;
  final List<String> images;
  final String status;
  final int sold;
  final bool isWishlisted;
  final Map<String, dynamic> raw;

  const SellerProductDetailModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.brand,
    required this.gender,
    required this.availableSizes,
    required this.availableColors,
    required this.description,
    required this.price,
    required this.quantity,
    required this.images,
    required this.status,
    required this.sold,
    required this.isWishlisted,
    required this.raw,
  });

  factory SellerProductDetailModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = json['data'] is Map<String, dynamic>
        ? json['data']
        : json;

    // Helper functions
    String parseString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    List<String> parseStringList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => parseString(e)).toList();
      if (value is String && value.isNotEmpty) return [value];
      return [];
    }

    return SellerProductDetailModel(
      id: parseString(data['_id'] ?? data['id']),
      name: parseString(data['name'] ?? data['title']),
      sku: parseString(data['sku']),
      category: parseString(data['category']),
      brand: parseString(data['brand']),
      gender: parseString(data['gender']),
      availableSizes: parseStringList(data['availableSizes']),
      availableColors: parseStringList(data['availableColors']),
      description: parseString(data['description']),
      price: parseDouble(data['price']),
      quantity: parseInt(data['quantity'] ?? data['stock']),
      images: parseStringList(data['productImages']),
      status: parseString(data['status']),
      sold: parseInt(data['salesCount'] ?? data['sold']),
      isWishlisted: data['isWishlisted'] == true,
      raw: data,
    );
  }

  String get priceLabel =>
      price % 1 == 0 ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
}
