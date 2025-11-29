/// promotion model for create promotion functionality
class PromotionModel {
  final String? id;
  final String promotionName;
  final String promotionType;
  final double discountValue;
  final double minimumPurchase;
  final String applicableProducts;
  final List<String> selectedProductIds;
  final DateTime startDate;
  final DateTime endDate;
  final String? termsAndConditions;
  final String? imagePath;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PromotionModel({
    this.id,
    required this.promotionName,
    required this.promotionType,
    required this.discountValue,
    required this.minimumPurchase,
    required this.applicableProducts,
    required this.selectedProductIds,
    required this.startDate,
    required this.endDate,
    this.termsAndConditions,
    this.imagePath,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  /// create promotion model from json
  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id']?.toString(),
      promotionName: json['promotion_name'] ?? '',
      promotionType: json['promotion_type'] ?? '',
      discountValue:
          double.tryParse(json['discount_value']?.toString() ?? '0') ?? 0.0,
      minimumPurchase:
          double.tryParse(json['minimum_purchase']?.toString() ?? '0') ?? 0.0,
      applicableProducts: json['applicable_products'] ?? 'allProducts',
      selectedProductIds: List<String>.from(json['selected_product_ids'] ?? []),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : DateTime.now().add(const Duration(days: 30)),
      termsAndConditions: json['terms_and_conditions'],
      imagePath: json['image_path'],
      status: json['status'] ?? 'draft',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  /// convert promotion model to json
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promotion_name': promotionName,
      'promotion_type': promotionType,
      'discount_value': discountValue,
      'minimum_purchase': minimumPurchase,
      'applicable_products': applicableProducts,
      'selected_product_ids': selectedProductIds,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'terms_and_conditions': termsAndConditions,
      'image_path': imagePath,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// create copy of promotion model with updated values
  PromotionModel copyWith({
    String? id,
    String? promotionName,
    String? promotionType,
    double? discountValue,
    double? minimumPurchase,
    String? applicableProducts,
    List<String>? selectedProductIds,
    DateTime? startDate,
    DateTime? endDate,
    String? termsAndConditions,
    String? imagePath,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PromotionModel(
      id: id ?? this.id,
      promotionName: promotionName ?? this.promotionName,
      promotionType: promotionType ?? this.promotionType,
      discountValue: discountValue ?? this.discountValue,
      minimumPurchase: minimumPurchase ?? this.minimumPurchase,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      selectedProductIds: selectedProductIds ?? this.selectedProductIds,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'PromotionModel(id: $id, promotionName: $promotionName, promotionType: $promotionType, discountValue: $discountValue, minimumPurchase: $minimumPurchase, applicableProducts: $applicableProducts, selectedProductIds: $selectedProductIds, startDate: $startDate, endDate: $endDate, termsAndConditions: $termsAndConditions, imagePath: $imagePath, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PromotionModel &&
        other.id == id &&
        other.promotionName == promotionName &&
        other.promotionType == promotionType &&
        other.discountValue == discountValue &&
        other.minimumPurchase == minimumPurchase &&
        other.applicableProducts == applicableProducts &&
        other.selectedProductIds.toString() == selectedProductIds.toString() &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.termsAndConditions == termsAndConditions &&
        other.imagePath == imagePath &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        promotionName.hashCode ^
        promotionType.hashCode ^
        discountValue.hashCode ^
        minimumPurchase.hashCode ^
        applicableProducts.hashCode ^
        selectedProductIds.hashCode ^
        startDate.hashCode ^
        endDate.hashCode ^
        termsAndConditions.hashCode ^
        imagePath.hashCode ^
        status.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
