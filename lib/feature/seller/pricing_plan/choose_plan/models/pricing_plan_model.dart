import 'package:flutter/material.dart';

class PricingPlanModel {
  /// Pricing plan data model from API
  /// Contains plan information and features for monthly/yearly subscriptions

  final String id;
  final String title;
  final int priceMonthly;
  final int priceYearly;
  final dynamic productAddedPowerQuantity; // Can be int or "unlimited"
  final List<String> featuresMonthly;
  final List<String> featuresYearly;
  final String createdAt;
  final String updatedAt;

  const PricingPlanModel({
    required this.id,
    required this.title,
    required this.priceMonthly,
    required this.priceYearly,
    required this.productAddedPowerQuantity,
    required this.featuresMonthly,
    required this.featuresYearly,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create model from JSON
  factory PricingPlanModel.fromJson(Map<String, dynamic> json) {
    return PricingPlanModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      priceMonthly: json['priceMonthly'] ?? 0,
      priceYearly: json['priceYearly'] ?? 0,
      productAddedPowerQuantity: json['productAddedPowerQuantity'],
      featuresMonthly: (json['featuresMonthly'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      featuresYearly: (json['featuresYearly'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'priceMonthly': priceMonthly,
      'priceYearly': priceYearly,
      'productAddedPowerQuantity': productAddedPowerQuantity,
      'featuresMonthly': featuresMonthly,
      'featuresYearly': featuresYearly,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Get formatted price with currency for monthly plan
  String get formattedMonthlyPrice => '$priceMonthly AED';

  /// Get formatted price with currency for yearly plan
  String get formattedYearlyPrice => '$priceYearly AED';

  /// Get plan code for compatibility based on title and subscription type
  String getPlanCode(bool isYearly) {
    final titleLower = title.toLowerCase();
    
    // Map plan titles to backend enum values
    if (titleLower.contains('starter')) {
      return isYearly ? 'starterYearly' : 'starter';
    } else if (titleLower.contains('advance')) {
      return isYearly ? 'advanceYearly' : 'advance';
    }
    
    // Fallback for unknown plans - use title in lowercase without spaces
    final baseCode = title.toLowerCase().replaceAll(' ', '').replaceAll('plan', '');
    return isYearly ? '${baseCode}Yearly' : baseCode;
  }

  /// Debug method to log plan code generation
  void debugPlanCode() {
    debugPrint('🔍 Plan Debug Info:');
    debugPrint('  Title: "$title"');
    debugPrint('  Monthly Code: "${getPlanCode(false)}"');
    debugPrint('  Yearly Code: "${getPlanCode(true)}"');
    debugPrint('  Monthly Price: $priceMonthly AED');
    debugPrint('  Yearly Price: $priceYearly AED');
  }

  /// Get plan code for compatibility (using title in lowercase) - deprecated, use getPlanCode(isYearly) instead
  @Deprecated('Use getPlanCode(isYearly) instead to get correct backend enum values')
  String get planCode => title.toLowerCase().replaceAll(' ', '');

  /// Get features based on subscription type
  List<String> getFeaturesForType(bool isYearly) {
    return isYearly ? featuresYearly : featuresMonthly;
  }

  /// Get price based on subscription type
  int getPriceForType(bool isYearly) {
    return isYearly ? priceYearly : priceMonthly;
  }

  /// Get formatted price with currency based on subscription type
  String getFormattedPriceForType(bool isYearly) {
    return isYearly ? formattedYearlyPrice : formattedMonthlyPrice;
  }

  /// Get duration text based on subscription type
  String getDurationForType(bool isYearly) {
    return isYearly ? '/yearly' : '/monthly';
  }
}
