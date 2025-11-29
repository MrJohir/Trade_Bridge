class ProductInventoryModel {
  final int availableStock;
  final String stockStatus;
  final int lowStockThreshold;
  final String lastRestock;

  ProductInventoryModel({
    required this.availableStock,
    required this.stockStatus,
    required this.lowStockThreshold,
    required this.lastRestock,
  });

  factory ProductInventoryModel.fromJson(Map<String, dynamic> json) {
    return ProductInventoryModel(
      availableStock: json['availableStock'] ?? 0,
      stockStatus: json['stockStatus'] ?? '--',
      lowStockThreshold: json['lowStockThreshold'] ?? 0,
      lastRestock: json['lastRestock'] ?? '--',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availableStock': availableStock,
      'stockStatus': stockStatus,
      'lowStockThreshold': lowStockThreshold,
      'lastRestock': lastRestock,
    };
  }

  double get stockPercentage {
    if (lowStockThreshold == 0) return 1.0;
    return (availableStock / (lowStockThreshold * 2)).clamp(0.0, 1.0);
  }

  bool get isLowStock => availableStock <= lowStockThreshold;
}
