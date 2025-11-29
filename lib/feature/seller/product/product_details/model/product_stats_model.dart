class ProductStatsModel {
  final int totalSales;
  final double revenue;
  final int totalOrders;
  final int deliveredOrders;
  final double conversionRate;

  ProductStatsModel({
    required this.totalSales,
    required this.revenue,
    required this.totalOrders,
    required this.deliveredOrders,
    required this.conversionRate,
  });

  factory ProductStatsModel.fromJson(Map<String, dynamic> json) {
    return ProductStatsModel(
      totalSales: json['totalSales'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
      totalOrders: json['totalOrders'] ?? 0,
      deliveredOrders: json['deliveredOrders'] ?? 0,
      conversionRate: (json['conversionRate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSales': totalSales,
      'revenue': revenue,
      'totalOrders': totalOrders,
      'deliveredOrders': deliveredOrders,
      'conversionRate': conversionRate,
    };
  }
}
