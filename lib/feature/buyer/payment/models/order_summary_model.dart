/// Model for order summary items
class OrderSummaryItem {
  final String label;
  final double amount;

  const OrderSummaryItem({required this.label, required this.amount});

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'label': label, 'amount': amount};
  }

  /// Create from JSON
  factory OrderSummaryItem.fromJson(Map<String, dynamic> json) {
    return OrderSummaryItem(
      label: json['label']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
