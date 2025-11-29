/// Model for Seller Statistics API Response
class SellerStatisticsModel {
  final double totalRevenue;
  final int totalOrders;
  final double conversionRate;
  final int productsSold;
  final double averageOrderValue;

  const SellerStatisticsModel({
    required this.totalRevenue,
    required this.totalOrders,
    required this.conversionRate,
    required this.productsSold,
    required this.averageOrderValue,
  });

  factory SellerStatisticsModel.fromJson(Map<String, dynamic> json) {
    return SellerStatisticsModel(
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalOrders: json['totalOrders'] ?? 0,
      conversionRate: (json['conversionRate'] ?? 0).toDouble(),
      productsSold: json['productsSold'] ?? 0,
      averageOrderValue: (json['averageOrderValue'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRevenue': totalRevenue,
      'totalOrders': totalOrders,
      'conversionRate': conversionRate,
      'productsSold': productsSold,
      'averageOrderValue': averageOrderValue,
    };
  }
}