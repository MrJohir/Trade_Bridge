import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/model/top_performing_product_model.dart';

/// Model for promotion analytics API response
class PromotionAnalyticsModel {
  final String promotionName;
  final int totalViews;
  final double salesGenerated;
  final String redemptionRate;
  final List<MonthlyStatsModel> monthlyStats;
  final List<TopPerformingProductModel> topPerformingProducts;

  const PromotionAnalyticsModel({
    required this.promotionName,
    required this.totalViews,
    required this.salesGenerated,
    required this.redemptionRate,
    required this.monthlyStats,
    required this.topPerformingProducts,
  });

  factory PromotionAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return PromotionAnalyticsModel(
      promotionName: json['promotionName']?.toString() ?? '',
      totalViews: json['totalViews'] as int? ?? 0,
      salesGenerated: (json['salesGenerated'] as num?)?.toDouble() ?? 0.0,
      redemptionRate: json['redemptionRate']?.toString() ?? '0%',
      monthlyStats: _parseMonthlyStats(json['monthlyStats']),
      topPerformingProducts: _parseTopPerformingProducts(json['topPerformingProduct']),
    );
  }

  static List<MonthlyStatsModel> _parseMonthlyStats(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => MonthlyStatsModel.fromJson(item))
          .toList();
    }
    return [];
  }

  static List<TopPerformingProductModel> _parseTopPerformingProducts(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => TopPerformingProductModel.fromJson(item))
          .toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'promotionName': promotionName,
      'totalViews': totalViews,
      'salesGenerated': salesGenerated,
      'redemptionRate': redemptionRate,
      'monthlyStats': monthlyStats.map((stats) => stats.toJson()).toList(),
      'topPerformingProduct': topPerformingProducts.map((product) => product.toJson()).toList(),
    };
  }

  /// Get formatted total views text
  String get totalViewsText {
    if (totalViews >= 1000) {
      return '${(totalViews / 1000).toStringAsFixed(1)}K';
    }
    return totalViews.toString();
  }

  /// Get formatted sales generated text
  String get salesGeneratedText {
    return '${salesGenerated.toStringAsFixed(2)} AED';
  }

  /// Check if analytics has data
  bool get hasData => monthlyStats.isNotEmpty || topPerformingProducts.isNotEmpty;
}

/// Model for monthly statistics
class MonthlyStatsModel {
  final int id;
  final double totalRevenue;
  final int totalSales;

  const MonthlyStatsModel({
    required this.id,
    required this.totalRevenue,
    required this.totalSales,
  });

  factory MonthlyStatsModel.fromJson(Map<String, dynamic> json) {
    return MonthlyStatsModel(
      id: json['_id'] as int? ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      totalSales: json['totalSales'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'totalRevenue': totalRevenue,
      'totalSales': totalSales,
    };
  }

  /// Get month name from ID (1-12)
  String get monthName {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return id >= 1 && id <= 12 ? months[id] : 'Unknown';
  }

  /// Get formatted revenue text
  String get revenueText {
    if (totalRevenue >= 1000) {
      return '${(totalRevenue / 1000).toStringAsFixed(1)}K';
    }
    return totalRevenue.toStringAsFixed(0);
  }

  /// Get formatted sales text
  String get salesText {
    if (totalSales >= 1000) {
      return '${(totalSales / 1000).toStringAsFixed(1)}K';
    }
    return totalSales.toString();
  }
}