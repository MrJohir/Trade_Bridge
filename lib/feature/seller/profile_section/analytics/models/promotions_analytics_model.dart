/// Model for Promotions Analytics API Response
class PromotionsAnalyticsModel {
  final List<MonthlyStats> monthlyStats;

  const PromotionsAnalyticsModel({
    required this.monthlyStats,
  });

  factory PromotionsAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final dataList = json['monthlyStats'] as List<dynamic>? ?? [];
    return PromotionsAnalyticsModel(
      monthlyStats: dataList
          .map((item) => MonthlyStats.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monthlyStats': monthlyStats.map((item) => item.toJson()).toList(),
    };
  }
}

/// Model for individual monthly statistics
class MonthlyStats {
  final int month;
  final double totalRevenue;
  final int totalSales;

  const MonthlyStats({
    required this.month,
    required this.totalRevenue,
    required this.totalSales,
  });

  factory MonthlyStats.fromJson(Map<String, dynamic> json) {
    return MonthlyStats(
      month: json['_id'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalSales: json['totalSales'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': month,
      'totalRevenue': totalRevenue,
      'totalSales': totalSales,
    };
  }
}