import 'package:flutter/material.dart';

/// Model for sales trends API response
class SalesTrendsModel {
  final int totalSalesOrder;
  final double totalSalesRevenue;

  const SalesTrendsModel({
    required this.totalSalesOrder,
    required this.totalSalesRevenue,
  });

  factory SalesTrendsModel.fromJson(Map<String, dynamic> json) {
    try {
      // Debug logging to see what data we're receiving
      debugPrint('SalesTrendsModel.fromJson input: $json');
      
      final totalSalesOrder = (json['totalSalesOrder'] as num?)?.toInt() ?? 0;
      final totalSalesRevenue = (json['totalSalesRevenue'] as num?)?.toDouble() ?? 0.0;
      
      debugPrint('Parsed values - orders: $totalSalesOrder, revenue: $totalSalesRevenue');
      
      return SalesTrendsModel(
        totalSalesOrder: totalSalesOrder,
        totalSalesRevenue: totalSalesRevenue,
      );
    } catch (e) {
      debugPrint('Error parsing SalesTrendsModel: $e');
      debugPrint('Input data: $json');
      // Return default values if parsing fails
      return const SalesTrendsModel(
        totalSalesOrder: 0,
        totalSalesRevenue: 0.0,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSalesOrder': totalSalesOrder,
      'totalSalesRevenue': totalSalesRevenue,
    };
  }

  /// Get formatted revenue text
  String get revenueText {
    if (totalSalesRevenue >= 1000) {
      return '${(totalSalesRevenue / 1000).toStringAsFixed(1)}K';
    }
    return totalSalesRevenue.toStringAsFixed(0);
  }

  /// Get formatted orders text
  String get ordersText {
    if (totalSalesOrder >= 1000) {
      return '${(totalSalesOrder / 1000).toStringAsFixed(1)}K';
    }
    return totalSalesOrder.toString();
  }

  /// Check if has valid data
  bool get hasData => totalSalesOrder > 0 || totalSalesRevenue > 0;
}