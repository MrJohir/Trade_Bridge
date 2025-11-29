import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/feature/buyer/cart/models/cart_model.dart';

/// Unified model for checkout items that can handle both
/// direct product checkout and cart item checkout
class CheckoutItemModel {
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String image;
  final String? selectedColor;
  final String? selectedSize;

  CheckoutItemModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
    this.selectedColor,
    this.selectedSize,
  });

  /// Create from ProductModel (for direct checkout from product details)
  factory CheckoutItemModel.fromProduct({
    required ProductModel product,
    required int quantity,
    String? selectedColor,
    String? selectedSize,
  }) {
    // Prioritize newPrice when available, fallback to price
    final double finalPrice = product.hasNewPriceKey
        ? (product.newPrice ?? 0.0)
        : (product.hasPriceKey ? (product.price ?? 0.0) : 0.0);

    return CheckoutItemModel(
      productId: product.id ?? '',
      name: product.name ?? '',
      price: finalPrice,
      quantity: quantity,
      image: product.productImages?.isNotEmpty == true
          ? product.productImages!.first
          : '',
      selectedColor: selectedColor,
      selectedSize: selectedSize,
    );
  }

  /// Create from CartItem (for checkout from cart)
  factory CheckoutItemModel.fromCartItem(CartItem cartItem) {
    return CheckoutItemModel(
      productId: cartItem.productId,
      name: cartItem.name,
      price: cartItem.price,
      quantity: cartItem.quantity,
      image: cartItem.image,
    );
  }

  /// Convert to CartItem format for API compatibility
  /// Note: sellerId is required but not stored in CheckoutItemModel
  /// You should get it from the cart context when needed
  CartItem toCartItem({required String sellerId}) {
    return CartItem(
      productId: productId,
      name: name,
      price: price,
      quantity: quantity,
      image: image,
      sellerId: sellerId,
    );
  }

  /// Calculate total price for this item
  double get totalPrice => price * quantity;

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'price': price,
      'quantity': quantity,
      'image': image,
    };
  }

  @override
  String toString() {
    return 'CheckoutItemModel(productId: $productId, name: $name, price: $price, quantity: $quantity)';
  }
}

/// Checkout data wrapper that includes items and checkout type
class CheckoutData {
  final List<CheckoutItemModel> items;
  final CheckoutType type;
  final double totalAmount;
  final String? sellerId; // Required for cart checkouts (items from same seller)
  final String? shopName; // Shop name for display

  CheckoutData({
    required this.items,
    required this.type,
    this.sellerId,
    this.shopName,
  }) : totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Create for direct product checkout
  factory CheckoutData.fromProduct({
    required ProductModel product,
    required int quantity,
    String? selectedColor,
    String? selectedSize,
    String? sellerId,
  }) {
    return CheckoutData(
      items: [
        CheckoutItemModel.fromProduct(
          product: product,
          quantity: quantity,
          selectedColor: selectedColor,
          selectedSize: selectedSize,
        ),
      ],
      type: CheckoutType.directProduct,
      sellerId: sellerId,
    );
  }

  /// Create for cart checkout
  /// All items must be from the same seller due to cart selection rules
  factory CheckoutData.fromCart({
    required List<CartItem> cartItems,
    String? shopName,
  }) {
    // Get sellerId from first item (all items should have same sellerId)
    final sellerId = cartItems.isNotEmpty ? cartItems.first.sellerId : null;
    
    return CheckoutData(
      items: cartItems
          .map((cartItem) => CheckoutItemModel.fromCartItem(cartItem))
          .toList(),
      type: CheckoutType.cart,
      sellerId: sellerId,
      shopName: shopName,
    );
  }

  /// Convert to CartItem list for API compatibility
  List<CartItem> toCartItems() {
    if (sellerId == null) {
      throw Exception('sellerId is required to convert to CartItem');
    }
    return items.map((item) => item.toCartItem(sellerId: sellerId!)).toList();
  }
}

/// Enum to distinguish checkout types
enum CheckoutType {
  directProduct, // Direct checkout from product details
  cart, // Checkout from cart
}
