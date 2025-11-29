class SellerProductModel {
  final String id;
  final String name;
  final String sku;
  final String category;
  final String status;
  final int stock;
  final double price;
  final List<String> images;

  SellerProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.status,
    required this.stock,
    required this.price,
    required this.images,
  });

  factory SellerProductModel.fromJson(Map<String, dynamic> json) {
    String string(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    }

    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    List<String> images(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => string(e)).where((e) => e.isNotEmpty).toList();
      }
      if (value is String && value.isNotEmpty) {
        return [value];
      }
      return [];
    }

    final data = json['product'] is Map<String, dynamic>
        ? json['product']
        : json;

    return SellerProductModel(
      id: string(data['_id'] ?? data['id']),
      name: string(data['name']),
      sku: string(data['sku']),
      category: string(data['category']),
      status: string(data['status']),
      stock: toInt(data['quantity'] ?? data['stock']),
      price: toDouble(data['price']),
      images: images(data['productImages'] ?? data['productImages']),
    );
  }

  String get primaryImage => images.isNotEmpty ? images.first : '';

  String get statusLabel => status.isEmpty ? 'N/A' : status;
}
