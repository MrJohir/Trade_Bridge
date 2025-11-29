class MarketingPromotionModel {
  final String? id;
  final String promotionName;
  final String promotionType;
  final int discountValue;
  final DateTime endDate;
  final bool isActive;

  MarketingPromotionModel({
    this.id,
    required this.promotionName,
    required this.promotionType,
    required this.discountValue,
    required this.endDate,
    required this.isActive,
  });

  factory MarketingPromotionModel.fromJson(Map<String, dynamic> json) {
    return MarketingPromotionModel(
      id: json['_id'] ?? json['id'],
      promotionName: json['promotionName'] ?? '',
      promotionType: json['promotionType'] ?? '',
      discountValue: json['discountValue'] ?? 0,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : DateTime.now(),
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'promotionName': promotionName,
      'promotionType': promotionType,
      'discountValue': discountValue,
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  /// Get formatted discount text (e.g., "20% off" or "$20 off")
  String get discountText {
    if (promotionType.toLowerCase() == 'percentage') {
      return '$discountValue% off all items';
    } else {
      return '\$$discountValue off all items';
    }
  }

  /// Get remaining days until end date
  int get remainingDays {
    final now = DateTime.now();
    final difference = endDate.difference(now);
    return difference.inDays;
  }

  /// Get formatted end date text (e.g., "Ends in 5 days")
  String get endDateText {
    final days = remainingDays;
    if (days < 0) {
      return 'Expired';
    } else if (days == 0) {
      return 'Ends today';
    } else if (days == 1) {
      return 'Ends in 1 day';
    } else {
      return 'Ends in $days days';
    }
  }

  /// Get status text
  String get statusText {
    return isActive ? 'Active' : 'Inactive';
  }
}
