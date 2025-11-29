import 'package:intl/intl.dart';

class SummerSaleDetailsModel {
  final String id;
  final String promotionName;
  final String promotionType;
  final double discountValue;
  final double minimumPurchase;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String promotionImage;
  final String applicableType;
  final List<String> allProducts;
  final List<String> specificProducts;
  final List<String> productCategories;
  final int totalViews;
  final int totalClicks;
  final double clickThroughRate;
  final double conversionRate;
  final int redemptions;
  final double salesGenerated;
  final int targetProducts;

  SummerSaleDetailsModel({
    required this.id,
    required this.promotionName,
    required this.promotionType,
    required this.discountValue,
    required this.minimumPurchase,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.promotionImage,
    required this.applicableType,
    required this.allProducts,
    required this.specificProducts,
    required this.productCategories,
    this.totalViews = 0,
    this.totalClicks = 0,
    this.clickThroughRate = 0.0,
    this.conversionRate = 0.0,
    this.redemptions = 0,
    this.salesGenerated = 0.0,
    this.targetProducts = 0,
  });

  factory SummerSaleDetailsModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value
            .map((element) {
              if (element == null) return '';
              if (element is String) return element;
              if (element is Map) {
                final map = element.cast<dynamic, dynamic>();
                return map['_id']?.toString() ??
                    map['id']?.toString() ??
                    map['productId']?.toString() ??
                    '';
              }
              return element.toString();
            })
            .where((e) => e.isNotEmpty)
            .toList();
      }
      if (value is String && value.isNotEmpty) {
        return [value];
      }
      return [];
    }

    return SummerSaleDetailsModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      promotionName: json['promotionName'] as String? ?? '',
      promotionType: json['promotionType'] as String? ?? 'percentage',
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      minimumPurchase: (json['minimumPurchase'] as num?)?.toDouble() ?? 0.0,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : DateTime.now(),
      isActive: json['isActive'] as bool? ?? false,
      promotionImage: json['promotionImage']?.toString() ?? '',
      applicableType: json['applicableType']?.toString() ?? 'allProducts',
      allProducts: parseList(json['allProducts']),
      specificProducts: parseList(json['specificProducts']),
      productCategories: parseList(
        json['productCategories'] ?? json['ProductsCategories'],
      ),
      totalViews: json['totalViews'] as int? ?? 0,
      totalClicks: json['totalClicks'] as int? ?? 0,
      clickThroughRate: (json['clickThroughRate'] as num?)?.toDouble() ?? 0.0,
      conversionRate: (json['conversionRate'] as num?)?.toDouble() ?? 0.0,
      redemptions: json['redemptions'] as int? ?? 0,
      salesGenerated: (json['salesGenerated'] as num?)?.toDouble() ?? 0.0,
      targetProducts:
          json['targetProducts'] as int? ??
          parseList(json['specificProducts']).length,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'promotionName': promotionName,
      'promotionType': promotionType,
      'discountValue': discountValue,
      'minimumPurchase': minimumPurchase,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'promotionImage': promotionImage,
      'applicableType': applicableType,
      'allProducts': allProducts,
      'specificProducts': specificProducts,
      'productCategories': productCategories,
      'totalViews': totalViews,
      'totalClicks': totalClicks,
      'clickThroughRate': clickThroughRate,
      'conversionRate': conversionRate,
      'redemptions': redemptions,
      'salesGenerated': salesGenerated,
      'targetProducts': targetProducts,
    };
  }

  /// Get formatted discount text
  String get discountText {
    if (promotionType.toLowerCase() == 'percentage') {
      return '${discountValue.toStringAsFixed(0)}% Off';
    } else {
      return '${discountValue.toStringAsFixed(2)} AED Off';
    }
  }

  /// Get formatted end date
  String get endDateText {
    return DateFormat('MMM dd, yyyy').format(endDate);
  }

  /// Get status text
  String get statusText => isActive ? 'Active' : 'Inactive';

  /// Get status color
  int get statusColor => isActive ? 0xFF6B8E23 : 0xFF898A8E;

  /// Get remaining days
  int get remainingDays {
    final now = DateTime.now();
    final difference = endDate.difference(now);
    return difference.inDays > 0 ? difference.inDays : 0;
  }

  /// Get formatted duration (assuming start date is 15 days before end date for now)
  String get durationText {
    final startDate = endDate.subtract(const Duration(days: 30));
    final startFormatted = DateFormat('MMM dd').format(startDate);
    final endFormatted = DateFormat('MMM dd').format(endDate);
    return '$startFormatted-$endFormatted';
  }

  /// Get formatted total views
  String get totalViewsText {
    if (totalViews >= 1000) {
      return '${(totalViews / 1000).toStringAsFixed(1)}K';
    }
    return totalViews.toString();
  }

  /// Get formatted total clicks
  String get totalClicksText {
    if (totalClicks >= 1000) {
      return '${(totalClicks / 1000).toStringAsFixed(1)}K';
    }
    return totalClicks.toString();
  }

  /// Get formatted click through rate
  String get clickThroughRateText {
    return '${clickThroughRate.toStringAsFixed(2)}%';
  }

  /// Get formatted conversion rate
  String get conversionRateText {
    return '${conversionRate.toStringAsFixed(2)}%';
  }

  /// Get formatted redemptions
  String get redemptionsText {
    return '$redemptions times';
  }

  /// Get formatted sales generated
  String get salesGeneratedText {
    return '${salesGenerated.toStringAsFixed(0)} AED';
  }

  /// Get formatted target products
  String get targetProductsText {
    return '$targetProducts Products';
  }

  /// Get discount type text
  String get discountTypeText {
    if (promotionType.toLowerCase() == 'percentage') {
      return 'Percentage Off';
    } else {
      return 'Fixed Amount Off';
    }
  }
}
