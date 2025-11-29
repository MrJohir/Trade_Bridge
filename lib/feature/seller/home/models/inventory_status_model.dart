class InventoryStatusModel {
  final String name;
  final int quantity;

  InventoryStatusModel({required this.name, required this.quantity});

  factory InventoryStatusModel.fromJson(Map<String, dynamic> json) {
    return InventoryStatusModel(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'quantity': quantity};
  }

  /// Calculate progress based on quantity (assuming max is 20 for visualization)
  double get progress {
    const maxQuantity = 20;
    return (quantity / maxQuantity).clamp(0.0, 1.0);
  }

  /// Get status color based on quantity
  int get statusColor {
    if (quantity <= 5) {
      return 0xFFFF0000; // Red for low stock
    } else if (quantity <= 10) {
      return 0xFFFFA500; // Orange for medium stock
    } else {
      return 0xFF00A86B; // Green for good stock
    }
  }

  /// Get status text
  String get statusText {
    if (quantity <= 5) {
      return 'Low Stock';
    } else if (quantity <= 10) {
      return 'Medium Stock';
    } else {
      return 'In Stock';
    }
  }
}
