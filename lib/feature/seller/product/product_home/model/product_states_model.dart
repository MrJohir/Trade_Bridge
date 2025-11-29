class ProductStatsModel {
  final int totalProducts;
  final int totalVariations;
  final int activeProducts;
  final int outOfStock;

  ProductStatsModel({
    required this.totalProducts,
    required this.totalVariations,
    required this.activeProducts,
    required this.outOfStock,
  });

  factory ProductStatsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return ProductStatsModel(
      totalProducts: data['totalProducts'] ?? 0,
      totalVariations: data['totalVariations'] ?? 0,
      activeProducts: data['activeProducts'] ?? 0,
      outOfStock: data['outOfStock'] ?? 0,
    );
  }
}
