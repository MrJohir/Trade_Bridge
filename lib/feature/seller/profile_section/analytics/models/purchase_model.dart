// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class PurchaseItem {
  final String id;
  final String category;
  final double value;
  final DateTime date;
  final Color? color;

  PurchaseItem({
    required this.id,
    required this.category,
    required this.value,
    required this.date,
    this.color,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      id: json['id'],
      category: json['category'],
      value: json['value'].toDouble(),
      date: DateTime.parse(json['date']),
      color: json['color'] != null ? Color(json['color']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'value': value,
      'date': date.toIso8601String(),
      'color': color?.value,
    };
  }
}

class PurchaseChartData {
  final List<PurchaseItem> items;
  final List<String> timeLabels;
  final double maxValue;
  final String title;

  PurchaseChartData({
    required this.items,
    required this.timeLabels,
    required this.maxValue,
    required this.title,
  });

  List<PurchaseItem> getItemsByCategory(String category) {
    return items.where((item) => item.category == category).toList();
  }

  List<String> get uniqueCategories {
    return items.map((item) => item.category).toSet().toList();
  }

  double getValueForCategory(String category) {
    final categoryItems = getItemsByCategory(category);
    return categoryItems.fold(0.0, (sum, item) => sum + item.value);
  }
}
