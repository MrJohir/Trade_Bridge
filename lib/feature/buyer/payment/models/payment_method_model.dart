/// Model for payment methods
class PaymentMethodModel {
  final String id;
  final String name;
  final String icon;
  bool isSelected;

  PaymentMethodModel({
    required this.id,
    required this.name,
    required this.icon,
    this.isSelected = false,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'icon': icon, 'isSelected': isSelected};
  }

  /// Create from JSON
  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '',
      isSelected: json['isSelected'] as bool? ?? false,
    );
  }
}
