import 'package:flutter/material.dart';

class AnalyticsStats {
  final int total;
  final int pending;
  final int resolved;
  final String averageResponseTime;

  AnalyticsStats({
    required this.total,
    required this.pending,
    required this.resolved,
    required this.averageResponseTime,
  });
}

class MetricItem {
  final String title;
  final String value;
  final String percentage;
  final bool isPositive;

  MetricItem({
    required this.title,
    required this.value,
    required this.percentage,
    required this.isPositive,
  });
}

class ChartData {
  final double x;
  final double y;

  ChartData(this.x, this.y);
}

class ChartSeries {
  final String name;
  final List<ChartData> data;
  final Color color;

  ChartSeries({required this.name, required this.data, required this.color});
}

class ChartModel {
  final String title;
  final List<ChartSeries> series;
  final List<String> xLabels;
  final String? timeRange;
  final String? error;

  ChartModel({
    required this.title,
    required this.series,
    required this.xLabels,
    this.timeRange,
    this.error,
  });

  ChartModel copyWith({
    String? title,
    List<ChartSeries>? series,
    List<String>? xLabels,
    String? timeRange,
    bool? isLoading,
    String? error,
  }) {
    return ChartModel(
      title: title ?? this.title,
      series: series ?? this.series,
      xLabels: xLabels ?? this.xLabels,
      timeRange: timeRange ?? this.timeRange,
      error: error,
    );
  }

  bool get hasData => series.isNotEmpty;
  bool get hasError => error != null;
}

class PurchaseBehaviorItem {
  final String category;
  final double value;
  final double maxValue;

  PurchaseBehaviorItem({
    required this.category,
    required this.value,
    required this.maxValue,
  });
}

class CustomerData {
  final String category;
  final double percentage;

  CustomerData(this.category, this.percentage);
}

class ProductItem {
  final String name;
  final String sku;
  final String category;
  final String price;
  final String image;
  final String revenue;
  final int rating;
  final int quantity;
  final String status;

  ProductItem({
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.image,
    required this.rating,
    required this.quantity,
    required this.status,
    required this.revenue,
  });
}

class SalesItem {
  final String title;
  final String status;
  final String dateRange;
  final String price;

  SalesItem({
    required this.title,
    required this.status,
    required this.dateRange,
    required this.price,
  });
}
